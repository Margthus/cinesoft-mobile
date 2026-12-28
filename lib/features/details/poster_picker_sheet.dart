import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/network/tmdb_client.dart';
import '../../core/theme/app_theme.dart';
import '../scanner/scan_controller.dart';
import '../settings/settings_provider.dart';

class PosterPickerSheet extends ConsumerStatefulWidget {
  const PosterPickerSheet({
    super.key,
    required this.mediaId,
    required this.tmdbId,
    required this.type,
  });

  final int mediaId;
  final int tmdbId;
  final String type;

  @override
  ConsumerState<PosterPickerSheet> createState() => _PosterPickerSheetState();
}

class _PosterPickerSheetState extends ConsumerState<PosterPickerSheet> {
  List<TmdbPosterOption> _posters = [];
  bool _loading = true;
  bool _applying = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPosters();
  }

  Future<void> _loadPosters() async {
    try {
      final lang = ref.read(settingsProvider).language;
      final list = await ref.read(tmdbClientProvider).getAvailablePosters(
            tmdbId: widget.tmdbId,
            type: widget.type,
            lang: lang,
          );
      if (!mounted) return;
      setState(() {
        _posters = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      final s = AppStrings.of(ref.read(settingsProvider).language);
      setState(() {
        _error = s.postersLoadFailed(e);
        _loading = false;
      });
    }
  }

  Future<void> _selectPoster(TmdbPosterOption option) async {
    setState(() => _applying = true);
    final ok = await ref.read(metadataSyncServiceProvider).updateCustomPoster(
          mediaId: widget.mediaId,
          tmdbPosterPath: option.filePath,
        );
    if (!mounted) return;
    setState(() => _applying = false);
    Navigator.pop(context, ok);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(ref.watch(settingsProvider).language);
    return DraggableScrollableSheet(
      initialChildSize: 0.82,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.image_outlined, color: AppTheme.accent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      s.pickPosterTitle,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (_posters.isNotEmpty)
                    Text(
                      s.postersCount(_posters.length),
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (_applying)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 12),
                        Text(s.downloadingPoster),
                      ],
                    ),
                  ),
                )
              else if (_loading)
                const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_error != null)
                Expanded(child: Center(child: Text(_error!)))
              else if (_posters.isEmpty)
                Expanded(
                  child: Center(
                    child: Text(
                      s.noPostersFound,
                      style: const TextStyle(color: AppTheme.textSecondary),
                    ),
                  ),
                )
              else
                Expanded(
                  child: GridView.builder(
                    controller: scrollController,
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 150,
                      childAspectRatio: 0.67,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: _posters.length,
                    itemBuilder: (ctx, idx) {
                      final p = _posters[idx];
                      final thumbUrl =
                          '${AppConstants.tmdbImageBaseUrl}/w342${p.filePath}';
                      final badge = (p.langCode == null || p.langCode!.isEmpty)
                          ? s.textlessPoster
                          : p.langCode!.toUpperCase();

                      return InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => _selectPoster(p),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.network(
                                thumbUrl,
                                fit: BoxFit.cover,
                                loadingBuilder: (_, child, progress) {
                                  if (progress == null) return child;
                                  return Container(
                                    color: AppTheme.surfaceElevated,
                                    child: const Center(
                                      child: SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                                errorBuilder: (_, _, _) => Container(
                                  color: AppTheme.surfaceElevated,
                                  child: const Icon(Icons.broken_image),
                                ),
                              ),
                              Positioned(
                                top: 6,
                                left: 6,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.72),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: Text(
                                    badge,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
