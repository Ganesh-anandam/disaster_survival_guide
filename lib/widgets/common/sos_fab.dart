import 'package:flutter/material.dart';
import '../../features/emergency/emergency_hub_screen.dart';

/// Emergency shortcut: opens the confirmation and action screen.
/// It never sends a message or dials a number from a long press.
class SosFab extends StatelessWidget {
  const SosFab({super.key});
  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Open emergency help options',
      child: FloatingActionButton(
        heroTag: null,
        backgroundColor: const Color(0xFFB81E37),
        foregroundColor: Colors.white,
        tooltip: 'Emergency help',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const EmergencyHubScreen()),
        ),
        child: const Text('SOS', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}
