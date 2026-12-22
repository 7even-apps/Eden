import 'package:eden/core/auth/auth_session.dart';
import 'package:eden/l10n/app_localizations.dart';
import 'package:eden/theme/eden_theme.dart';
import 'package:eden/widgets/eden_logo.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({required this.auth, super.key});

  final AuthSession auth;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.homeTitle),
        actions: [
          PopupMenuButton<void>(
            key: const Key('home-menu'),
            tooltip: l10n.homeMenu,
            itemBuilder: (context) => [
              PopupMenuItem<void>(
                key: const Key('home-sign-out'),
                onTap: auth.signOut,
                child: Text(l10n.signOut),
              ),
            ],
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const EdenSprout(size: 96),
              const SizedBox(height: 24),
              Text(
                l10n.homeEmptyTitle,
                textAlign: TextAlign.center,
                style: EdenTheme.display(24).copyWith(color: p.foreground),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.homeEmptyBody,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.4,
                  color: p.mutedForeground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
