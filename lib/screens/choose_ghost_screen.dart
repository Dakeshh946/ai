import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../models/run_model.dart';
import 'race_replay_screen.dart';

class ChooseGhostScreen extends StatefulWidget {
  final int currentRunMs;
  const ChooseGhostScreen({super.key, required this.currentRunMs});

  @override
  State<ChooseGhostScreen> createState() => _ChooseGhostScreenState();
}

class _ChooseGhostScreenState extends State<ChooseGhostScreen> {
  String? _selectedGhost;
  List<RunModel> _previousRuns = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadRuns();
  }

  Future<void> _loadRuns() async {
    final auth = context.read<AuthService>();
    final uid = auth.currentUser?.uid;
    if (uid == null) {
      setState(() => _loading = false);
      return;
    }
    final runs = await context.read<DatabaseService>().userRuns(uid).first;
    setState(() {
      _previousRuns = runs;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose your ghost')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'Race against:',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
                ListTile(
                  leading: Radio<String>(
                    value: 'target',
                    groupValue: _selectedGhost,
                    onChanged: (v) => setState(() => _selectedGhost = v),
                  ),
                  title: const Text('Target time'),
                  subtitle: const Text('Set your own target (e.g. 11.00 s)'),
                ),
                ...(_previousRuns.isNotEmpty
                    ? _previousRuns
                        .map((run) => ListTile(
                              leading: Radio<String>(
                                value: run.id,
                                groupValue: _selectedGhost,
                                onChanged: (v) =>
                                    setState(() => _selectedGhost = v),
                              ),
                              title:
                                  Text('Personal best — ${_format(run.totalTimeMs)}'),
                              subtitle: Text(
                                  '${run.event} • ${_formatDate(run.recordedAt)}'),
                            ))
                        .toList()
                    : [
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          'No previous best yet. Use a target time instead.',
                          style: TextStyle(
                              color: Colors.grey, fontStyle: FontStyle.italic),
                        ),
                      ),
                    ]),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _selectedGhost == null ? null : () => _go(),
                    child: const Text('Replay race'),
                  ),
                ),
              ],
            ),
          );
  }

  void _go() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RaceReplayScreen(
          ghostId: _selectedGhost,
          currentRunMs: widget.currentRunMs,
        ),
      ),
    );
  }

  String _format(int ms) {
    final s = ms / 1000;
    return s.toStringAsFixed(2);
  }

  String _formatDate(DateTime d) => '${d.day}/${d.month}/${d.year}';
}
