import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FamilyPlanScreen extends StatefulWidget {
  const FamilyPlanScreen({super.key});
  @override
  State<FamilyPlanScreen> createState() => _FamilyPlanScreenState();
}

class _FamilyPlanScreenState extends State<FamilyPlanScreen> {
  final contactName = TextEditingController();
  final contactPhone = TextEditingController();
  final meetingPlace = TextEditingController();
  final notes = TextEditingController();
  bool loading = true;
  bool saving = false;
  static const fields = ['plan_contact_name', 'plan_contact_phone', 'plan_meeting_place', 'plan_notes'];

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      contactName.text = prefs.getString(fields[0]) ?? '';
      contactPhone.text = prefs.getString(fields[1]) ?? '';
      meetingPlace.text = prefs.getString(fields[2]) ?? '';
      notes.text = prefs.getString(fields[3]) ?? '';
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not load saved plan.')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _save() async {
    if (saving) return;
    setState(() => saving = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final values = [contactName.text.trim(), contactPhone.text.trim(), meetingPlace.text.trim(), notes.text.trim()];
      for (var index = 0; index < fields.length; index++) {
        final ok = await prefs.setString(fields[index], values[index]);
        if (!ok) throw StateError('Saving failed');
      }
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Plan saved on this device.')));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not save. Please try again.')));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  void dispose() {
    contactName.dispose(); contactPhone.dispose(); meetingPlace.dispose(); notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Family emergency plan')),
      body: loading ? const Center(child: CircularProgressIndicator()) : Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(padding: const EdgeInsets.all(20), children: [
            const Text('Agree on your plan before an emergency.',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text('Stored on this device only. Anyone with access to this device may see it. '
                'Write a paper backup and share the meeting place with your family.',
                style: TextStyle(height: 1.5)),
            const SizedBox(height: 24),
            TextField(controller: contactName, textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Emergency contact name', border: OutlineInputBorder())),
            const SizedBox(height: 16),
            TextField(controller: contactPhone, keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Emergency contact phone', border: OutlineInputBorder())),
            const SizedBox(height: 16),
            TextField(controller: meetingPlace, textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Agreed meeting place', hintText: 'Only a known, verified location', border: OutlineInputBorder())),
            const SizedBox(height: 16),
            TextField(controller: notes, maxLines: 4,
                decoration: const InputDecoration(labelText: 'Other important instructions', border: OutlineInputBorder())),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: saving ? null : _save, icon: const Icon(Icons.save_outlined),
              label: Text(saving ? 'Saving...' : 'Save plan offline'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(55)),
            ),
            const SizedBox(height: 20),
            const Text('CHECK TOGETHER\n• Two ways to contact each other\n• An evacuation destination confirmed by local authorities\n• Medication, water, identification and essential supplies\n• A plan for children, older adults, pets and accessibility needs',
                style: TextStyle(height: 1.8)),
          ]),
        ),
      ),
    );
  }
}
