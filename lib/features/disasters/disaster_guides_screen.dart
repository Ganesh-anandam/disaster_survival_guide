import 'package:flutter/material.dart';

class DisasterGuidesScreen extends StatelessWidget {
  const DisasterGuidesScreen({super.key});

  static const _guides = <({String title, IconData icon, List<String> before, List<String> during, List<String> after})>[
    (
      title: 'Earthquake', icon: Icons.vibration,
      before: ['Secure heavy furniture and store emergency supplies.', 'Identify safe spots away from windows.'],
      during: ['DROP to your hands and knees, COVER your head and neck under sturdy furniture, and HOLD ON.', 'Stay indoors until shaking stops if you are inside. Do not use elevators.', 'Outside: move away from buildings, trees and power lines.'],
      after: ['Expect aftershocks. Check for injuries and hazards.', 'Follow official instructions; avoid damaged buildings.'],
    ),
    (
      title: 'Flood', icon: Icons.water,
      before: ['Know higher ground and official evacuation routes.', 'Keep drinking water, medication and documents ready.'],
      during: ['Move to higher ground if safe. Follow evacuation orders immediately.', 'Never walk, swim or drive through floodwater.', 'Avoid electrical equipment in wet areas.'],
      after: ['Return only when authorities say it is safe.', 'Treat floodwater as contaminated. Do not use unsafe drinking water.'],
    ),
    (
      title: 'Fire', icon: Icons.local_fire_department_outlined,
      before: ['Plan two exits from each room and an outdoor meeting place.', 'Check smoke alarms and practise your escape route.'],
      during: ['Leave immediately; use stairs, not elevators.', 'Stay low under smoke. Close doors behind you if safe.', 'Do not re-enter a burning building. Call emergency services from outside.'],
      after: ['Do not enter until firefighters confirm it is safe.', 'Seek medical help after smoke inhalation or burns.'],
    ),
    (
      title: 'Cyclone / severe storm', icon: Icons.cyclone,
      before: ['Monitor official forecasts, warnings and evacuation instructions.', 'Charge devices and secure loose outdoor items.'],
      during: ['Shelter in a small interior room away from windows.', 'Avoid floodwaters and downed electrical wires.', 'Evacuate promptly when authorities direct you.'],
      after: ['Watch for damaged structures, flooding and live wires.', 'Use generators outdoors only, away from doors and windows.'],
    ),
    (
      title: 'Extreme heat', icon: Icons.wb_sunny_outlined,
      before: ['Identify shaded or cooled locations and store safe drinking water.', 'Arrange to check on older adults and vulnerable neighbours.'],
      during: ['Move to a cool place and drink water if able.', 'Avoid strenuous outdoor activity during peak heat.', 'Confusion, fainting or very high body temperature may indicate heatstroke: call emergency services and cool the person rapidly.'],
      after: ['Continue rehydrating and monitoring symptoms.', 'Check on people who may need help.'],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Disaster guidance')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Card(child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Saved with the app: these short checklists do not need mobile data. '
                    'They are general guidance, not live warnings. Follow instructions from local emergency authorities.',
                    style: TextStyle(height: 1.5)),
              )),
              const SizedBox(height: 12),
              for (final guide in _guides)
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ExpansionTile(
                    leading: Icon(guide.icon, size: 28),
                    title: Text(guide.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    childrenPadding: const EdgeInsets.fromLTRB(18, 2, 18, 20),
                    children: [
                      _steps('BEFORE', guide.before),
                      _steps('DURING', guide.during),
                      _steps('AFTER', guide.after),
                    ],
                  ),
                ),
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text('Content should be reviewed periodically against authoritative local guidance. '
                    'For injury care, open First Aid from the home screen.',
                    style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _steps(String heading, List<String> items) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 12),
      Text(heading, style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.3)),
      for (final step in items)
        Padding(
          padding: const EdgeInsets.only(top: 9),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.check_circle_outline, size: 19),
            const SizedBox(width: 8),
            Expanded(child: Text(step, style: const TextStyle(fontSize: 15, height: 1.45))),
          ]),
        ),
    ]);
  }
}
