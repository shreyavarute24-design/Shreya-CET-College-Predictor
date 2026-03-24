import 'package:flutter/material.dart';
import '../services/api_service.dart';

/// Drop this widget anywhere in your widget tree (e.g. inside Scaffold body
/// at the top of a screen) to show a non-intrusive banner when the Render.com
/// backend is waking up from its free-tier sleep.
///
/// Usage:
///   Column(children: [
///     const ServerWakeBanner(),
///     Expanded(child: yourContent),
///   ])
class ServerWakeBanner extends StatelessWidget {
  const ServerWakeBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ServerStatusNotifier(),
      builder: (context, _) {
        final notifier = ServerStatusNotifier();
        if (!notifier.isWakingUp) return const SizedBox.shrink();

        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1C2648), Color(0xFF1A1530)],
            ),
          ),
          child: Row(
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Color(0xFF4F7EFF),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '🔄 Server is waking up... (attempt ${notifier.attempt}/${notifier.maxAttempts}). '
                  'This usually takes 30–60 seconds on first load.',
                  style: const TextStyle(
                    color: Color(0xFFB0C4FF),
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}