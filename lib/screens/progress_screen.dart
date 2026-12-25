import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../models/run_model.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthService>();
    final uid = auth.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: uid == null
          ? const Center(child: Text('Not signed in'))
          : StreamBuilder<List<RunModel>>(
              stream: context.read<DatabaseService>().userRuns(uid),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final runs = snap.data ?? [];
                if (runs.isEmpty) {
                  return const Center(child: Text('No runs yet'));
                }
                return ListView.builder(
                  itemCount: runs.length,
                  itemBuilder: (_, i) {
                    final run = runs[i];
                    return ListTile(
                      title: Text('${run.event} — ${_format(run.totalTimeMs)}'),
                      subtitle: Text('${_formatDate(run.recordedAt)} ${run.isOfficial ? '' : '(unofficial)'}'),
                      trailing: run.split30mMs != null
                          ? Text('30m: ${_format(run.split30mMs!)}')
                          : null,
                    );
                  },
                );
              },
            ),
    );
  }

  String _format(int ms) {
    final s = ms / 1000;
    return s.toStringAsFixed(2);
  }

  String _formatDate(DateTime d) => '${d.day}/${d.month}/${d.year}';
}
