import 'package:material_ui/material_ui.dart';

import '../utils/app_theme.dart';

/// A network image with a fade-in, placeholder and error fallback.
class ProductImage extends StatelessWidget {
  const ProductImage({super.key, required this.url, this.padding = 8});

  final String url;
  final double padding;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.imageBackground,
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: Image.network(
          url,
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.contain,
          frameBuilder: (context, child, frame, loadedSynchronously) {
            if (loadedSynchronously) return child;
            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: frame == null
                  ? const _Placeholder(Icons.image_outlined)
                  : SizedBox.expand(key: const ValueKey('image'), child: child),
            );
          },
          errorBuilder: (context, error, stackTrace) =>
              const _Placeholder(Icons.broken_image_outlined),
        ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Icon(icon, color: AppColors.textSecondary.withValues(alpha: 0.4)),
    );
  }
}
