import 'package:flutter/material.dart';

class RaceReplayScreen extends StatelessWidget {
  final String? ghostId;
  final int currentRunMs;
  const RaceReplayScreen({super.key, this.ghostId, required this.currentRunMs});

  String _format(int ms) {
    final s = ms / 1000;
    return s.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Race Replay')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text('Runner vs Ghost',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Expanded(
              child: Container(
                width: double.infinity,
                color: Colors.black.withOpacity(0.05),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.sports_run, size: 64, color: Color(0xFF0E6E4E)),
                    const SizedBox(height: 12),
                    const Text('You', style: TextStyle(fontSize: 18)),
                    const SizedBox(height: 32),
                    const VerticalDivider(thickness: 2),
                    const SizedBox(height: 32),
                    const Icon(Icons.accessibility_new, size: 64, color: Colors.grey),
                    const SizedBox(height: 12),
                    const Text('Ghost', style: TextStyle(fontSize: 18, color: Colors.grey)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Your time: ${_format(currentRunMs)}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              ghostId == null ? 'No previous best to race against.' : 'Ghost: ${_format(ghostId == null ? 0 : currentRunMs)}',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            const Text('Gap at each split: shown during replay.',
                style: TextStyle(fontSize: 14, color: Colors.grey)),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
