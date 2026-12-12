part of '../login.dart';

class _Headline extends StatelessWidget {
  const _Headline();

  @override
  Widget build(BuildContext context) {
    App.init(context);
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: AppText.heroStat.copyWith(
          fontSize: 32,
          color: AppTheme.c.text,
          height: 1.15,
        ),
        children: [
          const TextSpan(text: 'Detox your scroll.\n'),
          TextSpan(
            text: 'Lock in.',
            style: TextStyle(color: AppTheme.c.accent),
          ),
        ],
      ),
    );
  }
}
