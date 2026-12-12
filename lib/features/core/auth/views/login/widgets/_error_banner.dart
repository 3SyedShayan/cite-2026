part of '../login.dart';

class _ErrorBanner extends StatelessWidget {
  final String message;

  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    App.init(context);
    return Container(
      padding: Space.sym(16, 10),
      decoration: BoxDecoration(
        color: AppTheme.c.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        message,
        style: AppText.b2.cl(AppTheme.c.error),
        textAlign: TextAlign.center,
      ),
    );
  }
}
