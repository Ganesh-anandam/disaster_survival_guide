import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

/// Emergency actions never claim a call or SMS has been delivered.
class EmergencyHubScreen extends StatefulWidget {
  const EmergencyHubScreen({super.key});
  @override
  State<EmergencyHubScreen> createState() => _EmergencyHubScreenState();
}

class _EmergencyHubScreenState extends State<EmergencyHubScreen> {
  final emergencyNumber = TextEditingController();
  final contactNumber = TextEditingController();
  Position? position;
  bool locationBusy = false;
  bool saving = false;
  static const _emergencyKey = 'emergency_call_number';
  static const _contactKey = 'emergency_sms_contact';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      emergencyNumber.text = prefs.getString(_emergencyKey) ?? '';
      contactNumber.text = prefs.getString(_contactKey) ?? '';
    } catch (_) {
      _notify('Saved numbers could not be loaded.');
    }
  }

  void _notify(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  bool _validNumber(String value) => RegExp(r'^\+?[0-9]{2,15}$').hasMatch(value);

  Future<void> _save() async {
    if (saving) return;
    final call = emergencyNumber.text.trim().replaceAll(RegExp(r'[ -]'), '');
    final contact = contactNumber.text.trim().replaceAll(RegExp(r'[ -]'), '');
    if ((call.isNotEmpty && !_validNumber(call)) ||
        (contact.isNotEmpty && !_validNumber(contact))) {
      _notify('Use a valid phone number with digits and an optional + prefix.');
      return;
    }
    setState(() => saving = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final a = await prefs.setString(_emergencyKey, call);
      final b = await prefs.setString(_contactKey, contact);
      if (!a || !b) throw StateError('Write failed');
      _notify('Numbers saved on this device.');
    } catch (_) {
      _notify('Could not save numbers.');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> _locate() async {
    if (locationBusy) return;
    setState(() => locationBusy = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        _notify('Location services are off. Turn them on to get coordinates.');
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _notify('Location permission is unavailable. You can still call for help.');
        return;
      }
      final result = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );
      if (mounted) setState(() => position = result);
    } catch (_) {
      _notify('Could not get a current fix. No coordinates will be guessed.');
    } finally {
      if (mounted) setState(() => locationBusy = false);
    }
  }

  String get coordinates => position == null
      ? 'Location not available'
      : '${position!.latitude.toStringAsFixed(6)}, ${position!.longitude.toStringAsFixed(6)}';

  String get positionDetails {
    if (position == null) return 'No confirmed location yet.';
    final localTime = position!.timestamp.toLocal();
    return 'Accuracy ±${position!.accuracy.toStringAsFixed(0)} m · '
        'Measured ${localTime.toIso8601String()}';
  }

  String _message() {
    final lines = <String>['SOS: I need help. Please contact me as soon as possible.'];
    if (position != null) {
      lines.add('GPS coordinates: $coordinates');
      lines.add('Accuracy: ±${position!.accuracy.toStringAsFixed(0)} metres');
      lines.add('Fix timestamp: ${position!.timestamp.toUtc().toIso8601String()} UTC');
    } else {
      lines.add('No confirmed GPS coordinates available.');
    }
    lines.add('Prepared: ${DateTime.now().toUtc().toIso8601String()} UTC');
    return lines.join('\n');
  }

  Future<void> _call() async {
    final value = emergencyNumber.text.trim().replaceAll(RegExp(r'[ -]'), '');
    if (!_validNumber(value)) {
      _notify('First enter the verified emergency number for your region.');
      return;
    }
    final uri = Uri(scheme: 'tel', path: value);
    try {
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        _notify('Could not open the phone dialer. Call from your phone app.');
      }
    } catch (_) {
      _notify('Phone dialer is not available on this device.');
    }
  }

  Future<void> _sms() async {
    final value = contactNumber.text.trim().replaceAll(RegExp(r'[ -]'), '');
    if (!_validNumber(value)) {
      _notify('First enter the number of a trusted contact.');
      return;
    }
    final uri = Uri(scheme: 'sms', path: value, queryParameters: {'body': _message()});
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        _notify('SMS composer opened. Review and press Send yourself; delivery is not confirmed.');
      } else {
        _notify('SMS unavailable. Copy the message and try another method.');
      }
    } catch (_) {
      _notify('SMS app unavailable. Copy the message and try another method.');
    }
  }

  @override
  void dispose() {
    emergencyNumber.dispose();
    contactNumber.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Emergency help')),
      body: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: ListView(padding: const EdgeInsets.all(20), children: [
          const Text('Emergency actions', style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          const Text('Use the official emergency number for your current country. '
              'For India, the national emergency response number is 112. '
              'Never assume that this number works in every country.',
              style: TextStyle(height: 1.5)),
          const SizedBox(height: 18),
          TextField(
            controller: emergencyNumber, keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Verified local emergency number',
              hintText: 'e.g. 112 in India',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _call, icon: const Icon(Icons.call),
            label: const Text('Open phone dialer'),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
          ),
          const SizedBox(height: 28),
          const Text('Share your location', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(coordinates, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text(positionDetails, style: const TextStyle(fontSize: 12, height: 1.5)),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: locationBusy ? null : _locate,
            icon: const Icon(Icons.my_location_outlined),
            label: Text(locationBusy ? 'Getting GPS fix...' : 'Get current GPS location'),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          ),
          OutlinedButton.icon(
            onPressed: position == null ? null : () async {
              await Clipboard.setData(ClipboardData(text: coordinates));
              _notify('Coordinates copied.');
            },
            icon: const Icon(Icons.copy_outlined),
            label: const Text('Copy coordinates'),
          ),
          const SizedBox(height: 24),
          const Text('Prepare an SOS message', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('SMS needs cellular service. The app opens your messaging app; '
              'you must check the recipient and send the message yourself.',
              style: TextStyle(height: 1.5)),
          const SizedBox(height: 12),
          TextField(
            controller: contactNumber, keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Trusted contact phone number', border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _sms, icon: const Icon(Icons.sms_outlined),
            label: const Text('Open SMS composer'),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
          ),
          OutlinedButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: _message()));
              _notify('SOS message copied. No message was sent.');
            },
            icon: const Icon(Icons.content_copy_outlined),
            label: const Text('Copy SOS message'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: saving ? null : _save,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Save contact numbers on device'),
          ),
          const SizedBox(height: 20),
          const Text('Privacy: contact numbers stay in local app preferences. '
              'Someone with access to this phone may read them. '
              'GPS permission is optional; never rely on an unverified or stale fix.',
              style: TextStyle(fontSize: 12, height: 1.5)),
        ]),
      )),
    );
  }
}
