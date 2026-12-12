part of '../settings.dart';

class _ThemeModeSection extends StatelessWidget {
  final String themeMode;
  final ValueChanged<String> onChanged;

  const _ThemeModeSection({
    required this.themeMode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'APPEARANCE',
          style: AppText.l1b
              .cl(AppTheme.c.inkFaint)
              .copyWith(letterSpacing: 1.2),
        ),
        Space.y.t12,
        Container(
          decoration: BoxDecoration(
            color: AppTheme.c.specBackground,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.c.border, width: 1),
          ),
          child: _ThemeModeTile(
            themeMode: themeMode,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

class _ThemeModeTile extends StatelessWidget {
  final String themeMode;
  final ValueChanged<String> onChanged;

  const _ThemeModeTile({
    required this.themeMode,
    required this.onChanged,
  });

  static const _options = [
    (key: 'system', label: 'System'),
    (key: 'light', label: 'Light'),
    (key: 'dark', label: 'Dark'),
  ];

  @override
  Widget build(BuildContext context) {
    App.init(context);

    final (icon, subtitle) = switch (themeMode) {
      'light' => (Icons.light_mode_rounded, 'Warm cream light'),
      'dark' => (Icons.dark_mode_rounded, 'Warm charcoal dark'),
      _ => (Icons.brightness_auto_rounded, 'Follows device appearance'),
    };

    return Padding(
      padding: Space.sym(16, 12),
      child: Row(
        children: [
          Icon(icon, size: 22, color: AppTheme.c.accent),
          Space.x.t16,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Theme', style: AppText.b1b.cl(AppTheme.c.text)),
                Space.y.t04,
                Text(subtitle, style: AppText.b2.cl(AppTheme.c.subText)),
              ],
            ),
          ),
          Space.x.t12,
          Container(
            padding: Space.sym(3, 3),
            decoration: BoxDecoration(
              color: AppTheme.c.subBackground,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppTheme.c.border, width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final option in _options)
                  GestureDetector(
                    onTap: () => onChanged(option.key),
                    behavior: HitTestBehavior.opaque,
                    child: AnimatedContainer(
                      duration: AppProps.fast,
                      curve: Curves.easeOutCubic,
                      padding: Space.sym(9, 5),
                      decoration: BoxDecoration(
                        color: themeMode == option.key
                            ? AppTheme.c.specBackground
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Text(
                        option.label,
                        style: AppText.l1b.cl(
                          themeMode == option.key
                              ? AppTheme.c.accent
                              : AppTheme.c.subText,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
