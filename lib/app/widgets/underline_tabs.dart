import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Pestañas con la elegida subrayada en verde.
class UnderlineTabs extends StatelessWidget {
  const UnderlineTabs({
    super.key,
    required this.labels,
    required this.selected,
    this.onTab,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int>? onTab;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = Theme.of(context).brightness == Brightness.light
        ? AppColors.greenStrong
        : AppColors.green;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (var i = 0; i < labels.length; i++)
              Semantics(
                selected: i == selected,
                child: InkWell(
                  onTap: () => onTab?.call(i),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 48),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          width: 3,
                          color: i == selected ? accent : Colors.transparent,
                        ),
                      ),
                    ),
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        labels[i],
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: i == selected
                              ? accent
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
