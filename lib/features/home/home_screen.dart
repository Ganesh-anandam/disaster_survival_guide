import 'package:flutter/material.dart';
import '../first_aid/first_aid_screen.dart';
import '../kit_builder/kit_builder_screen.dart';
import '../compass/compass_screen.dart';
import '../emergency/emergency_hub_screen.dart';
import '../disasters/disaster_guides_screen.dart';
import '../prepare/family_plan_screen.dart';

/// Mobile-first, accessible actions for people under stress.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  static const bg = Color(0xFF0E1926);
  static const panel = Color(0xFF192B3F);
  static const ink = Color(0xFFF6F9FC);
  static const secondary = Color(0xFFCBD6E3);
  static const mint = Color(0xFF82E9CB);
  static const coral = Color(0xFFFFA39B);

  void open(BuildContext context, Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final actions = <({IconData icon, String title, String description, Widget screen, Color color})>[
      (icon: Icons.medical_services_outlined, title: 'First aid', description: 'Help someone who is hurt', screen: const FirstAidScreen(), color: coral),
      (icon: Icons.warning_amber_rounded, title: 'Disaster guidance', description: 'What to do before, during and after', screen: const DisasterGuidesScreen(), color: const Color(0xFFFFD18D)),
      (icon: Icons.people_outline, title: 'Family emergency plan', description: 'Save contacts and a meeting place', screen: const FamilyPlanScreen(), color: mint),
      (icon: Icons.backpack_outlined, title: 'Supply checklist', description: 'Track supplies stored on this device', screen: const KitBuilderScreen(), color: const Color(0xFFC2C3FF)),
      (icon: Icons.explore_outlined, title: 'Places and compass', description: 'Nearby places require internet', screen: const CompassScreen(), color: const Color(0xFF94D5FF)),
    ];
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(child: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1080),
        child: CustomScrollView(slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
            sliver: SliverToBoxAdapter(child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(children: [
                  const Icon(Icons.health_and_safety_outlined, color: mint, size: 32),
                  const SizedBox(width: 10),
                  const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('READY / RESPONSE', style: TextStyle(color: ink, fontSize: 20, fontWeight: FontWeight.bold)),
                    Text('Disaster survival companion', style: TextStyle(color: secondary, fontSize: 13)),
                  ])),
                  const Tooltip(message: 'Guides are stored locally', child: Icon(Icons.offline_pin, color: mint)),
                ]),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(color: const Color(0xFF39272D), borderRadius: BorderRadius.circular(22), border: Border.all(color: coral)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    const Text('EMERGENCY', style: TextStyle(color: coral, fontWeight: FontWeight.bold, letterSpacing: 2)),
                    const SizedBox(height: 8),
                    const Text('Need help right now?', style: TextStyle(color: ink, fontSize: 27, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text('Find your coordinates, call emergency services, or prepare a message. No message is sent automatically.',
                        style: TextStyle(color: secondary, height: 1.5)),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: coral, foregroundColor: const Color(0xFF292025), minimumSize: const Size(double.infinity, 56)),
                      onPressed: () => open(context, const EmergencyHubScreen()),
                      icon: const Icon(Icons.emergency_outlined),
                      label: const Text('OPEN EMERGENCY HELP', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ]),
                ),
                const SizedBox(height: 24),
                const Text('What do you need?', style: TextStyle(color: ink, fontWeight: FontWeight.bold, fontSize: 23)),
                const SizedBox(height: 6),
                const Text('Simple actions. Readable instructions. Offline guidance.', style: TextStyle(color: secondary)),
              ],
            )),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            sliver: SliverLayoutBuilder(builder: (context, constraints) {
              final crossAxisCount = constraints.crossAxisExtent >= 780 ? 3 : constraints.crossAxisExtent >= 520 ? 2 : 1;
              return SliverGrid.builder(
                itemCount: actions.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount, crossAxisSpacing: 12, mainAxisSpacing: 12,
                  mainAxisExtent: 166,
                ),
                itemBuilder: (context, index) {
                  final item = actions[index];
                  return Material(
                    color: panel,
                    borderRadius: BorderRadius.circular(18),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => open(context, item.screen),
                      child: Padding(padding: const EdgeInsets.all(18), child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(item.icon, color: item.color, size: 30),
                          const Spacer(),
                          Text(item.title, style: const TextStyle(color: ink, fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 5),
                          Text(item.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: secondary, height: 1.3)),
                          const SizedBox(height: 4),
                        ],
                      )),
                    ),
                  );
                },
              );
            }),
          ),
          const SliverPadding(padding: EdgeInsets.fromLTRB(20, 12, 20, 40), sliver: SliverToBoxAdapter(
            child: Text('OFFLINE: bundled instructions, saved checklist and family plan. ONLINE: place searches and live information. Calls and SMS need a working cellular network. Follow official alerts and evacuation orders.',
              style: TextStyle(color: secondary, height: 1.5, fontSize: 13)),
          )),
        ]),
      ))),
    );
  }
}
