import 'package:material_ui/material_ui.dart';

import 'empty_state.dart';

/// Shown when products cannot be loaded.
class AppErrorWidget extends StatelessWidget {
  const AppErrorWidget({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.wifi_off_rounded,
      title: 'Unable to load products',
      message: message,
      actionLabel: 'Try again',
      onAction: onRetry,
    );
  }
}
