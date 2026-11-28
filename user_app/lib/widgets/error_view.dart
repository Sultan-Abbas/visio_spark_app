import 'package:flutter/material.dart';

import '../data/campus_store.dart';
import '../theme.dart';

/// The kinds of problems the apps show a full error screen for.
enum ErrorKind {
  /// The data couldn't be loaded, for example no internet or server down.
  connection(
    icon: Icons.cloud_off_rounded,
    title: "Can't reach campus data",
    message: 'Check your internet connection and try again.',
    tint: AppColors.dangerTint,
    color: AppColors.danger,
  ),

  /// A link or address that doesn't match any screen.
  notFound(
    icon: Icons.explore_off_rounded,
    title: 'Page not found',
    message: "This page doesn't exist. Let's get you back on track.",
    tint: AppColors.highlight,
    color: Color(0xFFB7860B),
  ),

  /// A section or location that was deleted or never existed.
  gone(
    icon: Icons.wrong_location_rounded,
    title: 'No longer available',
    message: 'This place may have been removed by the campus admin.',
    tint: AppColors.mintTint,
    color: AppColors.primary,
  ),

  /// Anything unexpected.
  unknown(
    icon: Icons.error_outline_rounded,
    title: 'Something went wrong',
    message: 'Please try again in a moment.',
    tint: AppColors.dangerTint,
    color: AppColors.danger,
  );

  const ErrorKind({
    required this.icon,
    required this.title,
    required this.message,
    required this.tint,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String message;
  final Color tint;
  final Color color;
}

/// A centred error message with an icon and up to two actions.
class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    required this.kind,
    this.message,
    this.actionLabel,
    this.onAction,
    this.secondaryLabel,
    this.onSecondary,
  });

  final ErrorKind kind;

  /// Replaces the default message for [kind].
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: kind.tint,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Icon(kind.icon, size: 44, color: kind.color),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                kind.title,
                textAlign: TextAlign.center,
                style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                message ?? kind.message,
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(color: AppColors.muted),
              ),
              if (onAction != null) ...[
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: onAction,
                  child: Text(actionLabel ?? 'Try again'),
                ),
              ],
              if (onSecondary != null) ...[
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: onSecondary,
                  child: Text(secondaryLabel ?? 'Go back'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// [ErrorView] as a full page, with a back button when one makes sense.
class ErrorScreen extends StatelessWidget {
  const ErrorScreen({
    super.key,
    required this.kind,
    this.message,
    this.actionLabel,
    this.onAction,
    this.secondaryLabel,
    this.onSecondary,
  });

  final ErrorKind kind;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: SafeArea(
      child: ErrorView(
        kind: kind,
        message: message,
        actionLabel: actionLabel,
        onAction: onAction,
        secondaryLabel: secondaryLabel,
        onSecondary: onSecondary,
      ),
    ),
  );
}

/// A loading or connection-error page while campus data isn't ready, or
/// null once it is. Pages opened straight from a link use this first.
Widget? dataNotReady(CampusStore store) {
  if (store.loading) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
  if (store.loadError != null) {
    return ErrorScreen(kind: ErrorKind.connection, onAction: store.load);
  }
  return null;
}
