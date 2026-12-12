import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/features/core/auth/viewmodel/cubit.dart';
import 'package:detox/features/core/favourites/viewmodel/cubit.dart';
import 'package:detox/features/core/focus/viewmodel/cubit.dart';
import 'package:detox/features/core/rewards/viewmodel/cubit.dart';
import 'package:detox/features/support/settings/viewmodel/cubit.dart';
import 'package:detox/router/routes.dart';
import 'package:detox/shared/widgets/core/buttons/button.dart';
import 'package:detox/shared/widgets/core/screen/screen.dart';

part 'listeners/_login_listener.dart';
part 'widgets/_error_banner.dart';
part 'widgets/_headline.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    App.init(context);
    return const _Body();
  }
}

class _Body extends StatelessWidget {
  const _Body();

  @override
  Widget build(BuildContext context) {
    App.init(context);

    return Screen(
      belowBuilders: const [_LoginListener()],
      child: Container(
        decoration: BoxDecoration(
          gradient: AppTheme.c.screenGradient,
        ),
        child: SafeArea(
          child: BlocBuilder<AuthCubit, AuthState>(
            builder: (context, state) {
              final isSigningIn = state.login.isLoading;
              final errorMessage =
                  state.login.isFailed ? state.login.errorMessage : null;

              return Center(
                child: SingleChildScrollView(
                  padding: Space.h.t24,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const _BrandBadge(),
                      Space.y.t24,
                      const _Headline(),
                      Space.y.t16,
                      Text(
                        'Sign in with Google to track your focus sessions, daily study goals, and consistency streaks across sessions. Detox keeps working offline too.',
                        style: AppText.b1.cl(AppTheme.c.subText),
                        textAlign: TextAlign.center,
                      ),
                      if (errorMessage != null) ...[
                        Space.y.t16,
                        _ErrorBanner(message: errorMessage),
                      ],
                      Space.y.t32,
                      AppButton(
                        label: isSigningIn
                            ? 'Signing in with Google…'
                            : 'Continue with Google',
                        style: .primary,
                        size: .large,
                        mainAxisSize: MainAxisSize.max,
                        state: isSigningIn ? .disabled : .def,
                        onTap: isSigningIn
                            ? null
                            : () => AuthCubit.c(context).signInWithGoogle(),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _BrandBadge extends StatelessWidget {
  const _BrandBadge();

  @override
  Widget build(BuildContext context) {
    App.init(context);
    return Container(
      width: 84,
      height: 84,
      decoration: BoxDecoration(
        color: AppTheme.c.primary.withValues(alpha: 0.14),
        shape: BoxShape.circle,
        border: Border.all(
          color: AppTheme.c.primary.withValues(alpha: 0.35),
          width: 1.5,
        ),
      ),
      child: Center(
        child: Icon(
          Icons.bolt_rounded,
          size: 42,
          color: AppTheme.c.primary,
        ),
      ),
    );
  }
}
