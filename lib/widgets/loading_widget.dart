import 'package:material_ui/material_ui.dart';

import '../utils/app_theme.dart';
import '../utils/responsive.dart';

/// A pulsing placeholder grid shown while products load.
class LoadingWidget extends StatefulWidget {
  const LoadingWidget({super.key});

  @override
  State<LoadingWidget> createState() => _LoadingWidgetState();
}

class _LoadingWidgetState extends State<LoadingWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    lowerBound: 0.45,
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading products',
      child: FadeTransition(
        opacity: _controller,
        child: GridView.builder(
          padding: EdgeInsets.all(Responsive.sidePadding(context)),
          gridDelegate: Responsive.productGridDelegate(context),
          itemCount: 8,
          itemBuilder: (context, index) => const _SkeletonCard(),
        ),
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Expanded(child: _Bar(width: double.infinity)),
          const SizedBox(height: 12),
          const _Bar(width: 120, height: 14),
          const SizedBox(height: 8),
          const _Bar(width: 70, height: 14),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.width, this.height});

  final double width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.border,
        borderRadius: BorderRadius.circular(AppRadius.small),
      ),
    );
  }
}
