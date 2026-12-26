import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../services/app_state.dart';
import '../models/user_model.dart' show UserModel, ConsentStatus, UserRole;

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _phone = TextEditingController();
  final _dob = TextEditingController();
  final _event = TextEditingController();
  final _district = TextEditingController();
  final _state = TextEditingController();
  DateTime? _selectedDob;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _phone.dispose();
    _dob.dispose();
    _event.dispose();
    _district.dispose();
    _state.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    if (_selectedDob == null) {
      setState(() => _error = 'Please select your date of birth');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final auth = context.read<AuthService>();
      final db = context.read<DatabaseService>();
      final cred = await auth.signUpWithEmail(
        email: _email.text.trim(),
        password: _password.text.trim(),
      );
      await db.createUser(UserModel(
        uid: cred.user!.uid,
        name: _name.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim().isEmpty ? null : _phone.text.trim(),
        dateOfBirth: _selectedDob,
        ageGroup: UserModel.ageGroupFromDob(_selectedDob!),
        event: _event.text.trim(),
        district: _district.text.trim(),
        state: _state.text.trim(),
        role: UserRole.athlete,
        consentStatus: UserModel.ageGroupFromDob(_selectedDob!) == 'Open'
            ? ConsentStatus.verified
            : ConsentStatus.waiting,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));
      final profile = await db.getUser(cred.user!.uid);
      if (profile != null) {
        context.read<AppState>().setUser(profile);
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
      appBar: AppBar(title: const Text('Sign Up')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const Text('Create account',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              TextField(controller: _name, decoration: const InputDecoration(labelText: 'Full name')),
              const SizedBox(height: 12),
              TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email'), keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 12),
              TextField(controller: _password, decoration: const InputDecoration(labelText: 'Password'), obscureText: true),
              const SizedBox(height: 12),
              TextField(controller: _phone, decoration: const InputDecoration(labelText: 'Phone (optional, +91...)'), keyboardType: TextInputType.phone),
              const SizedBox(height: 12),
              TextField(
                controller: _dob,
                decoration: const InputDecoration(labelText: 'Date of birth'),
                readOnly: true,
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) setState(() => _selectedDob = picked);
                  _dob.text = DateFormat('dd/MM/yyyy').format(_selectedDob ?? DateTime.now());
                },
              ),
              const SizedBox(height: 12),
              TextField(controller: _event, decoration: const InputDecoration(labelText: 'Event (e.g. 100 m)')),
              const SizedBox(height: 12),
              TextField(controller: _district, decoration: const InputDecoration(labelText: 'District')),
              const SizedBox(height: 12),
              TextField(controller: _state, decoration: const InputDecoration(labelText: 'State')),
              const SizedBox(height: 8),
              Text(
                'Age group is calculated from your date of birth.',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Spacer(),
                  ElevatedButton(
                    onPressed: _loading ? null : _signUp,
                    child: _loading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Sign up'),
                  ),
                ],
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: Colors.red)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
