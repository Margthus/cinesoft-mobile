import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;

import 'bridge_models.dart';

class BridgeService {
  BridgeService(this._dio);

  final Dio _dio;
  static const int discoveryPort = 48291;

  /// Listens for UDP LAN beacons from Windows Cinesoft for [duration].
  Future<List<DiscoveredPc>> discoverPcs({
    Duration duration = const Duration(seconds: 3),
  }) async {
    final found = <String, DiscoveredPc>{};
    RawDatagramSocket? socket;
    try {
      socket = await RawDatagramSocket.bind(
        InternetAddress.anyIPv4,
        discoveryPort,
        reuseAddress: true,
      );
      socket.broadcastEnabled = true;

      // Proactively poke LAN so Windows responds immediately
      try {
        socket.send(
          utf8.encode('CINESOFT_DISCOVER'),
          InternetAddress('255.255.255.255'),
          discoveryPort,
        );
      } catch (_) {}

      final sub = socket.listen((event) {
        if (event != RawSocketEvent.read) return;
        final dg = socket?.receive();
        if (dg == null) return;
        try {
          final text = utf8.decode(dg.data);
          final map = jsonDecode(text);
          if (map is! Map || map['app'] != 'cinesoft-bridge') return;
          final ip = (map['ip'] ?? dg.address.address).toString();
          final port =
              (map['port'] is num) ? (map['port'] as num).toInt() : 48290;
          final pcName = (map['pc_name'] ?? 'Cinesoft PC').toString();
          found['$ip:$port'] = DiscoveredPc(pcName: pcName, ip: ip, port: port);
        } catch (_) {}
      });

      await Future<void>.delayed(duration);
      await sub.cancel();
    } catch (_) {
      // Fallback: bind on ephemeral port and only send CINESOFT_DISCOVER
      try {
        final eph = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
        eph.broadcastEnabled = true;
        eph.send(
          utf8.encode('CINESOFT_DISCOVER'),
          InternetAddress('255.255.255.255'),
          discoveryPort,
        );
        final sub = eph.listen((event) {
          if (event != RawSocketEvent.read) return;
          final dg = eph.receive();
          if (dg == null) return;
          try {
            final map = jsonDecode(utf8.decode(dg.data));
            if (map is! Map || map['app'] != 'cinesoft-bridge') return;
            final ip = (map['ip'] ?? dg.address.address).toString();
            final port =
                (map['port'] is num) ? (map['port'] as num).toInt() : 48290;
            final pcName = (map['pc_name'] ?? 'Cinesoft PC').toString();
            found['$ip:$port'] =
                DiscoveredPc(pcName: pcName, ip: ip, port: port);
          } catch (_) {}
        });
        await Future<void>.delayed(duration);
        await sub.cancel();
        eph.close();
      } catch (_) {}
    } finally {
      socket?.close();
    }
    return found.values.toList();
  }

  Future<PairedPcConfig> pair({
    required String ip,
    required int port,
    required String pin,
    String deviceName = 'Cinesoft Mobile',
  }) async {
    final resp = await _dio.post<dynamic>(
      'http://$ip:$port/bridge/pair',
      data: {'pin': pin.trim(), 'device_name': deviceName},
      options: Options(
        sendTimeout: const Duration(seconds: 6),
        receiveTimeout: const Duration(seconds: 6),
        validateStatus: (s) => s != null && s < 500,
      ),
    );
    if (resp.statusCode == 401) {
      throw Exception('PIN hatalı.');
    }
    if (resp.statusCode != 200 || resp.data is! Map) {
      throw Exception('Eşleştirme başarısız (${resp.statusCode}).');
    }
    final map = Map<String, dynamic>.from(resp.data as Map);
    return PairedPcConfig(
      pcName: (map['pc_name'] ?? 'Cinesoft PC').toString(),
      ip: ip,
      port: (map['port'] is num) ? (map['port'] as num).toInt() : port,
      token: (map['token'] ?? '').toString(),
    );
  }

  Future<void> unpair(PairedPcConfig pc) async {
    try {
      await _dio.post<dynamic>(
        '${pc.baseUrl}/bridge/unpair',
        options: Options(
          headers: {'X-Bridge-Token': pc.token},
          sendTimeout: const Duration(seconds: 3),
          receiveTimeout: const Duration(seconds: 3),
        ),
      );
    } catch (_) {}
  }

  Future<List<BridgeLibraryItem>> fetchLibrary(PairedPcConfig pc) async {
    final resp = await _dio.get<dynamic>(
      '${pc.baseUrl}/bridge/library',
      options: Options(
        headers: {'X-Bridge-Token': pc.token},
        sendTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 20),
      ),
    );
    if (resp.statusCode != 200 || resp.data is! Map) {
      throw Exception('PC kütüphanesi alınamadı (${resp.statusCode}).');
    }
    final raw = (resp.data as Map)['items'];
    if (raw is! List) return [];
    return raw
        .whereType<Map>()
        .map((m) => BridgeLibraryItem.fromJson(Map<String, dynamic>.from(m)))
        .toList();
  }

  Future<List<BridgePushJob>> fetchPushQueue(PairedPcConfig pc) async {
    final resp = await _dio.get<dynamic>(
      '${pc.baseUrl}/bridge/queue',
      options: Options(
        headers: {'X-Bridge-Token': pc.token},
        sendTimeout: const Duration(seconds: 4),
        receiveTimeout: const Duration(seconds: 5),
      ),
    );
    if (resp.statusCode != 200 || resp.data is! Map) return [];
    final raw = (resp.data as Map)['jobs'];
    if (raw is! List) return [];
    return raw
        .whereType<Map>()
        .map((m) => BridgePushJob.fromJson(Map<String, dynamic>.from(m)))
        .toList();
  }

  Future<void> ackPushJob(PairedPcConfig pc, String pushId) async {
    try {
      await _dio.post<dynamic>(
        '${pc.baseUrl}/bridge/queue/$pushId/ack',
        options: Options(
          headers: {'X-Bridge-Token': pc.token},
          sendTimeout: const Duration(seconds: 4),
          receiveTimeout: const Duration(seconds: 4),
        ),
      );
    } catch (_) {}
  }

  /// Downloads a single file from Windows Bridge into [destPath] via `.part` temp file,
  /// supporting HTTP Range resume and cancellation via [cancelToken].
  Future<void> downloadFile({
    required PairedPcConfig pc,
    required String fileId,
    required String destPath,
    required void Function(int received, int total, double bytesPerSec)
        onProgress,
    CancelToken? cancelToken,
  }) async {
    final dir = Directory(p.dirname(destPath));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    final tmpPath = '$destPath.part';
    final tmpFile = File(tmpPath);
    var existingBytes = 0;
    if (await tmpFile.exists()) {
      existingBytes = await tmpFile.length();
    }

    final headers = <String, dynamic>{'X-Bridge-Token': pc.token};
    if (existingBytes > 0) {
      headers['Range'] = 'bytes=$existingBytes-';
    }

    final response = await _dio.get<ResponseBody>(
      '${pc.baseUrl}/bridge/file/$fileId',
      cancelToken: cancelToken,
      options: Options(
        headers: headers,
        responseType: ResponseType.stream,
        receiveTimeout: const Duration(hours: 6),
        validateStatus: (s) => s != null && (s == 200 || s == 206 || s == 416),
      ),
    );

    if (response.statusCode == 416) {
      // Already fully downloaded
      final destFile = File(destPath);
      if (await destFile.exists()) await destFile.delete();
      await tmpFile.rename(destPath);
      onProgress(existingBytes, existingBytes, 0);
      return;
    }

    final isResume = response.statusCode == 206 && existingBytes > 0;
    final startOffset = isResume ? existingBytes : 0;
    final contentLength = int.tryParse(
          response.headers.value(Headers.contentLengthHeader) ?? '',
        ) ??
        0;
    final totalBytes = startOffset + contentLength;

    final sink = tmpFile.openWrite(
      mode: isResume ? FileMode.append : FileMode.write,
    );

    final sw = Stopwatch()..start();
    var received = startOffset;
    var lastBytes = startOffset;
    var lastMs = 0;
    var smoothedSpeed = 0.0;

    try {
      final stream = response.data!.stream;
      await for (final chunk in stream) {
        if (cancelToken?.isCancelled == true) {
          throw DioException(
            requestOptions: response.requestOptions,
            type: DioExceptionType.cancel,
            error: cancelToken?.cancelError?.error,
          );
        }
        sink.add(chunk);
        received += chunk.length;

        final nowMs = sw.elapsedMilliseconds;
        if (nowMs - lastMs >= 250) {
          final dt = (nowMs - lastMs) / 1000.0;
          final instSpeed = (received - lastBytes) / dt;
          smoothedSpeed = smoothedSpeed == 0
              ? instSpeed
              : (smoothedSpeed * 0.65 + instSpeed * 0.35);
          lastBytes = received;
          lastMs = nowMs;
          onProgress(received, totalBytes, smoothedSpeed);
        }
      }
      await sink.flush();
      await sink.close();
    } catch (e) {
      await sink.close();
      rethrow;
    }

    final destFile = File(destPath);
    if (await destFile.exists()) {
      await destFile.delete();
    }
    await tmpFile.rename(destPath);
    onProgress(received, totalBytes > 0 ? totalBytes : received, smoothedSpeed);
  }
}
