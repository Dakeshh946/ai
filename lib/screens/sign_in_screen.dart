import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/app_state.dart';
import '../services/database_service.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _phone = TextEditingController();
  bool _usePhone = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final auth = context.read<AuthService>();
      final db = context.read<DatabaseService>();
      if (_usePhone) {
        // Phone flow triggers OTP; simplified here.
        await auth.signInWithPhone(
          _phone.text,
          (verificationId) {},
          (cred) async {
            final profile = await db.getUser(FirebaseAuth.instance.currentUser!.uid);
            if (profile != null) {
              context.read<AppState>().setUser(profile);
            }
          },
          (e) => setState(() => _error = firebaseAuthErrorWithConfig(e)),
        );
      } else {
        await auth.signInWithEmail(_email.text.trim(), _password.text.trim());
        final profile = await db.getUser(auth.currentUser!.uid);
        if (profile != null) {
          context.read<AppState>().setUser(profile);
        }
      }
    } on FirebaseAuthException catch (e) {
      setState(() => _error = firebaseAuthErrorWithConfig(e));
    } on TimeoutException {
      if (mounted) {
        setState(() => _error = 'The request timed out. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign In')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text('Ghost Race',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Sign in with email or phone'),
            const SizedBox(height: 24),
            if (!_usePhone) ...[
              TextField(
                controller: _email,
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _password,
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {},
                  child: const Text('Forgot password?'),
                ),
              ),
            ] else ...[
              TextField(
                controller: _phone,
                decoration: const InputDecoration(labelText: 'Phone (+91...)'),
                keyboardType: TextInputType.phone,
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                TextButton(
                  onPressed: () => setState(() => _usePhone = !_usePhone),
                  child: Text(_usePhone ? 'Use email' : 'Use phone'),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: _loading ? null : _signIn,
                  child: _loading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Sign in'),
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Don't have an account? "),
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/signup'),
                  child: const Text('Sign up'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
