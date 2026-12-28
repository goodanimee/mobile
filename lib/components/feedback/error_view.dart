import 'package:material_ui/material_ui.dart';

import '../../services/diagnostics/diagnostics.dart';
import '../../theme/theme.dart';

/// A standardized error view for consistent error displays.
class AppErrorView extends StatefulWidget {
  /// The error message to display.
  final String message;

  /// The top padding for the error view.
  final double topPadding;

  /// Optional callback to retry the failed operation.
  final VoidCallback? onRetry;

  /// Creates an error view.
  const AppErrorView({
    super.key,
    required this.message,
    this.topPadding = 40,
    this.onRetry,
  });

  /// Creates the mutable state for [AppErrorView].
  @override
  State<AppErrorView> createState() => _AppErrorViewState();
}

class _AppErrorViewState extends State<AppErrorView> {
  @override
  void initState() {
    super.initState();
    _logError();
  }

  @override
  void didUpdateWidget(covariant AppErrorView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.message != oldWidget.message) {
      _logError();
    }
  }

  void _logError() {
    LogService.log(
      level: LogLevel.error,
      category: LogCategory.error,
      event: 'ui_error_view',
      error: widget.message,
    );
  }

  /// Builds the error view widget.
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.only(top: widget.topPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: dangerColor),
            ),
            if (widget.onRetry != null) ...[
              const SizedBox(height: 16),
              TextButton(
                onPressed: widget.onRetry,
                child: const Text(
                  'Retry',
                  style: TextStyle(color: textSecondary),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
