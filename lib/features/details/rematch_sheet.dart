import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/network/tmdb_client.dart';
import '../../core/theme/app_theme.dart';
import '../scanner/scan_controller.dart';
import '../settings/settings_provider.dart';

/// Modal sheet allowing the user to manually search TMDB and fix a mismatched item.
class RematchSheet extends ConsumerStatefulWidget {
  const RematchSheet({
    super.key,
    required this.mediaId,
    required this.initialQuery,
    required this.initialType,
  });

  final int mediaId;
  final String initialQuery;
  final String initialType; // 'movie' | 'series'

  @override
  ConsumerState<RematchSheet> createState() => _RematchSheetState();
}

class _RematchSheetState extends ConsumerState<RematchSheet> {
  late TextEditingController _searchController;
  late String _selectedType;
  List<TmdbSearchResult> _results = [];
  bool _loading = false;
  bool _applying = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialQuery);
    _selectedType = widget.initialType;
    _performSearch();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _performSearch() async {
    final q = _searchController.text.trim();
    if (q.isEmpty) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final lang = ref.read(settingsProvider).language;
      final res = await ref.read(tmdbClientProvider).search(
            query: q,
            lang: lang,
            type: _selectedType == 'all' ? null : _selectedType,
          );
      if (!mounted) return;
      setState(() {
        _results = res;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      final s = AppStrings.of(ref.read(settingsProvider).language);
      setState(() {
        _error = s.searchFailed(e);
        _loading = false;
      });
    }
  }

  Future<void> _applyMatch(TmdbSearchResult choice) async {
    setState(() => _applying = true);
    final ok = await ref.read(metadataSyncServiceProvider).rematchMediaItem(
          mediaId: widget.mediaId,
          tmdbId: choice.tmdbId,
          type: choice.type,
        );
    if (!mounted) return;
    setState(() => _applying = false);
    Navigator.pop(context, ok);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(ref.watch(settingsProvider).language);
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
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
              Text(
                s.rematchTitle,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _performSearch(),
                      decoration: InputDecoration(
                        hintText: s.rematchSearchHint,
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.send),
                          onPressed: _performSearch,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (final entry in [
                    ('movie', s.movie),
                    ('series', s.series),
                    ('all', s.all),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(entry.$2),
                        selected: _selectedType == entry.$1,
                        onSelected: (_) {
                          setState(() => _selectedType = entry.$1);
                          _performSearch();
                        },
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              if (_applying)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 12),
                        Text(s.downloadingNewMetadata),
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
              else if (_results.isEmpty)
                Expanded(
                  child: Center(
                    child: Text(
                      s.noResults,
                      style: const TextStyle(color: AppTheme.textSecondary),
                    ),
                  ),
                )
              else
                Expanded(
                  child: ListView.separated(
                    controller: scrollController,
                    itemCount: _results.length,
                    separatorBuilder: (_, _) =>
                        const Divider(height: 1, color: AppTheme.divider),
                    itemBuilder: (context, index) {
                      final r = _results[index];
                      final posterUrl = r.posterPath != null
                          ? '${AppConstants.tmdbImageBaseUrl}/w185${r.posterPath}'
                          : null;

                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(vertical: 6),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: posterUrl != null
                              ? Image.network(
                                  posterUrl,
                                  width: 44,
                                  height: 66,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) =>
                                      _placeholderThumb(),
                                )
                              : _placeholderThumb(),
                        ),
                        title: Text(
                          r.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${r.type == 'series' ? s.series : s.movie}'
                              '${r.year != null ? ' • ${r.year}' : ''}'
                              '${r.voteAverage != null ? ' • ★ ${r.voteAverage!.toStringAsFixed(1)}' : ''}',
                              style: const TextStyle(
                                color: AppTheme.accent,
                                fontSize: 12,
                              ),
                            ),
                            if (r.overview.isNotEmpty)
                              Text(
                                r.overview,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                          ],
                        ),
                        onTap: () => _applyMatch(r),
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

  Widget _placeholderThumb() {
    return Container(
      width: 44,
      height: 66,
      color: AppTheme.surfaceElevated,
      child: const Icon(Icons.movie, size: 20, color: AppTheme.textSecondary),
    );
  }
}
