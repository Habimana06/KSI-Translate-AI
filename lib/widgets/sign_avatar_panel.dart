import 'package:flutter/material.dart';

/// Visual panel for the signing output. When Unity is embedded, replace the
/// placeholder body with [UnityWidget] (see `docs/FLUTTER_UNITY.md`).
class SignAvatarPanel extends StatelessWidget {
  const SignAvatarPanel({
    super.key,
    required this.currentSign,
    required this.queue,
    this.height = 220,
  });

  final String? currentSign;
  final List<String> queue;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '3D avatar (Unity)',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: LinearGradient(
                      colors: [
                        theme.colorScheme.primaryContainer.withValues(alpha: 0.35),
                        theme.colorScheme.secondaryContainer.withValues(alpha: 0.35),
                      ],
                    ),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.accessibility_new_rounded,
                          size: 56,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          currentSign == null || currentSign!.isEmpty
                              ? 'Ready'
                              : 'Signing: $currentSign',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium,
                        ),
                        if (queue.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Next: ${queue.take(4).join(' → ')}${queue.length > 4 ? '…' : ''}',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
