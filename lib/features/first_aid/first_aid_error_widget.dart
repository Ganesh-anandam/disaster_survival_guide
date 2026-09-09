import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/providers/first_aid_provider.dart';

class FirstAidErrorWidget extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const FirstAidErrorWidget({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('⚠️', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onRetry ??
                  () => context.read<FirstAidProvider>().loadCategories(),
              icon: const Icon(Icons.refresh),
              label: const Text('RETRY'),
            ),
          ],
        ),
      ),
    );
  }
}
