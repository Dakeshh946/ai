import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/database_service.dart';
import '../services/app_state.dart';
import '../models/user_model.dart' show ConsentStatus;

class ParentalConsentScreen extends StatefulWidget {
  const ParentalConsentScreen({super.key});

  @override
  State<ParentalConsentScreen> createState() => _ParentalConsentScreenState();
}

class _ParentalConsentScreenState extends State<ParentalConsentScreen> {
  final _contact = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _contact.dispose();
    super.dispose();
  }

  Future<void> _request() async {
    final user = context.read<AppState>().user;
    if (user == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await context.read<DatabaseService>().requestParentalConsent(user.uid, _contact.text.trim());
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resend() async {
    final user = context.read<AppState>().user;
    if (user == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await context.read<DatabaseService>().resendConsentRequest(user.uid, _contact.text.trim());
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppState>().user;

    return Scaffold(
      appBar: AppBar(title: const Text('Parental Consent')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Parental Consent Required',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const Text(
              'You are under 18. A parent or guardian must verify your account '
              'before you can use Ghost Race.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            if (user != null && user.consentStatus == ConsentStatus.waiting) ...[
              const Icon(Icons.hourglass_empty, size: 48, color: Colors.amber),
              const SizedBox(height: 12),
              const Text(
                'Waiting for verification',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'We sent a verification request to your parent/guardian. '
                'Once they verify, your account will unlock.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              if (user.consentResendCount >= 3)
                const Text(
                  'Resend limit reached. Please contact support.',
                  style: TextStyle(color: Colors.red),
                )
              else ...[
                TextField(
                  controller: _contact,
                  decoration: const InputDecoration(labelText: "Parent's phone or email"),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _loading ? null : _resend,
                  child: const Text('Resend request'),
                ),
              ],
            ] else if (user != null && user.consentStatus == ConsentStatus.rejected) ...[
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 12),
              const Text(
                'Consent rejected',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Your parent/guardian did not give consent. You can ask them '
                'to send a new request.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              if (user.consentResendCount >= 3)
                const Text(
                  'Resend limit reached. Please contact support.',
                  style: TextStyle(color: Colors.red),
                )
              else ...[
                TextField(
                  controller: _contact,
                  decoration: const InputDecoration(labelText: "Parent's phone or email"),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _loading ? null : _resend,
                  child: const Text('Resend request'),
                ),
              ],
            ] else ...[
              TextField(
                controller: _contact,
                decoration: const InputDecoration(labelText: "Parent's phone or email"),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loading ? null : _request,
                child: const Text('Send verification request'),
              ),
            ],
            const SizedBox(height: 20),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
        ),
      ),
    );
  }
}
