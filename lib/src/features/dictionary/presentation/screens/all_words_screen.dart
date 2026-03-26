import 'package:adicty/src/core/theme/app_colors.dart';
import 'package:adicty/src/core/theme/app_spacing.dart';
import 'package:adicty/src/core/widgets/app_backdrop.dart';
import 'package:adicty/src/core/widgets/section_heading.dart';
import 'package:flutter/material.dart';

import '../../domain/dictionary_entry.dart';
import '../controllers/dictionary_home_controller.dart';
import '../widgets/dictionary_entry_card.dart';
import '../widgets/empty_dictionary_state.dart';

enum EntrySortOption { name, createdAt }

class AllWordsScreen extends StatefulWidget {
  const AllWordsScreen({
    super.key,
    required this.controller,
    required this.onOpenStudyMode,
    required this.onOpenEntry,
    this.showBackButton = true,
    this.bottomInset = 0,
  });

  final DictionaryHomeController controller;
  final Future<void> Function() onOpenStudyMode;
  final Future<void> Function(DictionaryEntry entry) onOpenEntry;
  final bool showBackButton;
  final double bottomInset;

  @override
  State<AllWordsScreen> createState() => _AllWordsScreenState();
}

class _AllWordsScreenState extends State<AllWordsScreen> {
  EntrySortOption _sortOption = EntrySortOption.createdAt;
  bool _favoritesOnly = false;

  List<DictionaryEntry> _sortedEntries(List<DictionaryEntry> entries) {
    final sorted = entries
        .where((entry) => !_favoritesOnly || entry.isFavorite)
        .toList(growable: false);
    switch (_sortOption) {
      case EntrySortOption.name:
        sorted.sort(
          (left, right) =>
              left.word.toLowerCase().compareTo(right.word.toLowerCase()),
        );
      case EntrySortOption.createdAt:
        sorted.sort((left, right) => right.createdAt.compareTo(left.createdAt));
    }
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final entries = _sortedEntries(widget.controller.entries);

        return Scaffold(
          body: AppBackdrop(
            child: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.sm,
                      AppSpacing.md,
                      AppSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (widget.showBackButton) ...[
                              IconButton.filledTonal(
                                onPressed: () => Navigator.of(context).pop(),
                                icon: const Icon(Icons.arrow_back_rounded),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                            ],
                            Expanded(
                              child: SectionHeading(
                                title: 'All Words',
                                subtitle: entries.isEmpty
                                    ? 'Your full dictionary will appear here.'
                                    : '${entries.length} saved words',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: [
                            FilterChip(
                              selected: _favoritesOnly,
                              label: const Text('Favorites only'),
                              avatar: const Icon(Icons.star_rounded, size: 18),
                              onSelected: (selected) {
                                setState(() {
                                  _favoritesOnly = selected;
                                });
                              },
                            ),
                            PopupMenuButton<EntrySortOption>(
                              initialValue: _sortOption,
                              tooltip: 'Sort words',
                              onSelected: (value) {
                                setState(() {
                                  _sortOption = value;
                                });
                              },
                              itemBuilder: (context) => const [
                                PopupMenuItem(
                                  value: EntrySortOption.createdAt,
                                  child: Text('Sort by added date'),
                                ),
                                PopupMenuItem(
                                  value: EntrySortOption.name,
                                  child: Text('Sort by name'),
                                ),
                              ],
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.82),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.sort_rounded, size: 18),
                                    SizedBox(width: 8),
                                    Text('Sort'),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: entries.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                            ),
                            child: EmptyDictionaryState(),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.md,
                              0,
                              AppSpacing.md,
                              AppSpacing.xl,
                            ),
                            physics: const BouncingScrollPhysics(),
                            itemBuilder: (context, index) {
                              final entry = entries[index];
                              return DictionaryEntryCard(
                                entry: entry,
                                onTap: () => widget.onOpenEntry(entry),
                              );
                            },
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppSpacing.md),
                            itemCount: entries.length,
                          ),
                  ),
                  SizedBox(height: widget.bottomInset),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
