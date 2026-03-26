import 'package:adicty/src/core/theme/app_colors.dart';
import 'package:adicty/src/core/theme/app_spacing.dart';
import 'package:adicty/src/core/utils/date_label.dart';
import 'package:adicty/src/core/widgets/app_backdrop.dart';
import 'package:adicty/src/core/widgets/surface_card.dart';
import 'package:adicty/src/platform/url_opener.dart';
import 'package:flutter/material.dart';

import '../../domain/dictionary_entry.dart';
import '../widgets/definition_section.dart';

class DictionaryDetailScreen extends StatefulWidget {
  const DictionaryDetailScreen({
    super.key,
    required this.entry,
    required this.onDelete,
    required this.onSetFavorite,
    required this.urlOpener,
  });

  final DictionaryEntry entry;
  final Future<void> Function(DictionaryEntry entry) onDelete;
  final Future<DictionaryEntry?> Function(
    DictionaryEntry entry,
    bool isFavorite,
  )
  onSetFavorite;
  final UrlOpener urlOpener;

  @override
  State<DictionaryDetailScreen> createState() => _DictionaryDetailScreenState();
}

class _DictionaryDetailScreenState extends State<DictionaryDetailScreen> {
  late DictionaryEntry _entry = widget.entry;
  bool _isUpdatingFavorite = false;

  Future<void> _confirmAndDelete(BuildContext context) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Remove saved word?'),
          content: Text(
            '"${_entry.word}" will be removed from your local dictionary.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.negative,
              ),
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true || !context.mounted) {
      return;
    }

    await widget.onDelete(_entry);
    if (!context.mounted) {
      return;
    }

    Navigator.of(context).pop();
  }

  Future<void> _openSource(BuildContext context) async {
    final opened = await widget.urlOpener.openExternal(_entry.source);
    if (opened || !context.mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not open the source link.')),
    );
  }

  Future<void> _toggleFavorite() async {
    if (_isUpdatingFavorite) {
      return;
    }

    setState(() {
      _isUpdatingFavorite = true;
    });

    final updatedEntry = await widget.onSetFavorite(_entry, !_entry.isFavorite);
    if (!mounted) {
      return;
    }

    setState(() {
      if (updatedEntry != null) {
        _entry = updatedEntry;
      }
      _isUpdatingFavorite = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;

    return Scaffold(
      body: AppBackdrop(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.xl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton.filledTonal(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    const Spacer(),
                    IconButton.filled(
                      tooltip: _entry.isFavorite
                          ? 'Remove from favorites'
                          : 'Add to favorites',
                      onPressed: _isUpdatingFavorite ? null : _toggleFavorite,
                      icon: Icon(
                        _entry.isFavorite
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(_entry.word, style: theme.displaySmall),
                if (_entry.phonetic case final phonetic?)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Chip(label: Text(phonetic)),
                  ),
                const SizedBox(height: AppSpacing.lg),
                DefinitionSection(title: 'Meaning', content: _entry.definition),
                if (_entry.example case final example?)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.md),
                    child: DefinitionSection(
                      title: 'Example',
                      content: example,
                      accentColor: AppColors.ocean,
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
                SurfaceCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Saved in your archive', style: theme.titleMedium),
                      const SizedBox(height: 8),
                      Text(
                        'Updated ${formatEntryDate(context, _entry.updatedAt)}',
                        style: theme.bodyMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _entry.source,
                        style: theme.bodyMedium?.copyWith(
                          color: AppColors.terracottaDeep,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: () => _openSource(context),
                          icon: const Icon(Icons.open_in_new_rounded),
                          label: const Text('Open source'),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => _confirmAndDelete(context),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.negative,
                            side: const BorderSide(color: AppColors.negative),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(22),
                            ),
                          ),
                          icon: const Icon(Icons.delete_outline_rounded),
                          label: const Text('Remove saved word'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
