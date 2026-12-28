import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Computes a fast partial fingerprint (file size + first 64KB + last 64KB)
/// so moved/renamed videos can be recognized without hashing gigabytes.
Future<String?> computePartialFileHash(String filePath) async {
  try {
    final file = File(filePath);
    if (!await file.exists()) return null;
    final length = await file.length();
    const chunkSize = 65536; // 64 KB

    final raf = await file.open();
    try {
      final bytesBuilder = BytesBuilder(copy: false);
      final lenBytes = ByteData(8)..setInt64(0, length);
      bytesBuilder.add(lenBytes.buffer.asUint8List());

      if (length <= chunkSize * 2) {
        bytesBuilder.add(await raf.read(length));
      } else {
        bytesBuilder.add(await raf.read(chunkSize));
        await raf.setPosition(length - chunkSize);
        bytesBuilder.add(await raf.read(chunkSize));
      }

      return sha256.convert(bytesBuilder.toBytes()).toString().substring(0, 24);
    } finally {
      await raf.close();
    }
  } catch (_) {
    return null;
  }
}
