import 'package:flutter/material.dart';
import 'package:beat_scroll/configs/configs.dart';
import 'package:beat_scroll/shared/widgets/core/buttons/button.dart';
import 'package:beat_scroll/shared/widgets/core/header/app_page_header.dart';
import 'package:beat_scroll/shared/widgets/core/screen/screen.dart';
import 'package:beat_scroll/shared/widgets/feedback/app_snackbars.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    App.init(context);

    return Screen(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AppPageHeader.tab(
              title: 'Beat Scroll',
              subtitle: 'Starter workspace ready',
            ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: Space.h.t24,
                  child: const _StarterCard(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StarterCard extends StatelessWidget {
  const _StarterCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: Space.a.t24,
      decoration: BoxDecoration(
        color: AppTheme.c.specBackground,
        borderRadius: 16.radius(),
        border: Border.all(color: AppTheme.c.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.layers_outlined,
            size: 40,
            color: AppTheme.c.primary,
          ),
          Space.y.t16,
          Text(
            'Welcome to Beat Scroll',
            textAlign: TextAlign.center,
            style: AppText.h2b.cl(AppTheme.c.text),
          ),
          Space.y.t08,
          Text(
            'Core architecture, design tokens, services, and shared UI kit are wired and ready for domain features.',
            textAlign: TextAlign.center,
            style: AppText.b2.cl(AppTheme.c.subText),
          ),
          Space.y.t20,
          AppButton(
            label: 'Test Snackbar',
            mainAxisSize: MainAxisSize.max,
            onTap: () => AppSnackbars.success(
              'Snackbar service is active and themed.',
            ),
          ),
        ],
      ),
    );
  }
}
