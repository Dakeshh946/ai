import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../services/app_state.dart';
import '../models/user_model.dart' show ConsentStatus;

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _deleting = false;

  Future<void> _deleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete account'),
        content: const Text(
          'This will permanently delete your profile, all runs, and your videos. '
          'This cannot be undone.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _deleting = true);
    try {
      final auth = context.read<AuthService>();
      final db = context.read<DatabaseService>();
      final user = auth.currentUser;
      if (user == null) throw Exception('Not signed in');

      // Re-authentication required before deletion (email/password only in Stage 1)
      // In production, prompt for password here.
      await db.deleteAccountData(user.uid);
      await auth.deleteAuthAccount();
      await auth.signOut();

      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/signin', (_) => false);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Deletion failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppState>().user;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user?.name ?? '—', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(user?.email ?? '—', style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 24),
            if (user != null) ...[
              _infoRow('Event', user.event),
              _infoRow('District', user.district),
              _infoRow('State', user.state),
              _infoRow('Age group', user.ageGroup),
              _infoRow('Role', 'Athlete'),
              _infoRow(
                'Consent',
                user.consentStatus.toString().split('.').last.toUpperCase(),
                color: user.consentStatus == ConsentStatus.verified
                    ? Colors.green
                    : Colors.orange,
              ),
            ],
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _deleting ? null : _deleteAccount,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: _deleting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Delete my account'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}

