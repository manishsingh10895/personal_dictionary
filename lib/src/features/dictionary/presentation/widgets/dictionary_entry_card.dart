import 'package:adicty/src/core/theme/app_colors.dart';
import 'package:adicty/src/core/widgets/surface_card.dart';
import 'package:flutter/material.dart';
import '../../domain/dictionary_entry.dart';

class DictionaryEntryCard extends StatelessWidget {
  const DictionaryEntryCard({
    super.key,
    required this.entry,
    required this.onTap,
    this.trailing,
  });

  final DictionaryEntry entry;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(entry.word, style: theme.titleLarge)),
                if (entry.isFavorite)
                  const Padding(
                    padding: EdgeInsets.only(right: 10),
                    child: Icon(Icons.star_rounded, color: Colors.amber),
                  ),
                trailing ??
                    const Icon(
                      Icons.arrow_outward_rounded,
                      color: AppColors.ink,
                    ),
              ],
            ),
            if (entry.phonetic case final phonetic?)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  phonetic,
                  style: theme.bodyMedium?.copyWith(
                    color: AppColors.terracottaDeep,
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Text(
              entry.definition,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: theme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}
