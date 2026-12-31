import 'package:material_ui/material_ui.dart';

class MealMatrixBrand extends StatelessWidget {
  const MealMatrixBrand({
    super.key,
    this.iconSize = 72,
    this.titleSize = 34,
    this.showTagline = true,
  });

  final double iconSize;
  final double titleSize;
  final bool showTagline;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/mealmatrix_logo.png',
          width: iconSize * 2,
          height: iconSize * 2,
          fit: BoxFit.contain,
          key: const Key('mealmatrix-logo'),
        ),
        if (showTagline) ...[
          const SizedBox(height: 14),
          Text(
            'Plan together. Eat better. Waste less.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ],
    );
  }
}
