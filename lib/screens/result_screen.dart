import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../models/run_model.dart';
import 'choose_ghost_screen.dart';

class ResultScreen extends StatefulWidget {
  final XFile videoFile;
  final int totalTimeMs;
  final int? split30mMs;
  final int? split60mMs;
  final TimingMethod timingMethod;

  const ResultScreen({
    super.key,
    required this.videoFile,
    required this.totalTimeMs,
    this.split30mMs,
    this.split60mMs,
    required this.timingMethod,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _saving = false;

  String _format(int ms) {
    final s = ms / 1000;
    return s.toStringAsFixed(2);
  }

  Future<void> _saveAndContinue() async {
    setState(() => _saving = true);
    try {
      final auth = context.read<AuthService>();
      final db = context.read<DatabaseService>();
      final user = auth.currentUser;
      if (user == null) throw Exception('Not signed in');

      final documentsDirectory = await getApplicationDocumentsDirectory();
      final videoDirectory =
          Directory(p.join(documentsDirectory.path, 'race_videos', user.uid));
      await videoDirectory.create(recursive: true);
      final extension = p.extension(widget.videoFile.path);
      final videoFileName =
          '${DateTime.now().microsecondsSinceEpoch}${extension.isEmpty ? '.mp4' : extension}';
      final savedVideo = await File(widget.videoFile.path)
          .copy(p.join(videoDirectory.path, videoFileName));

      final run = RunModel(
        id: '',
        uid: user.uid,
        event: '100m',
        totalTimeMs: widget.totalTimeMs,
        split30mMs: widget.split30mMs,
        split60mMs: widget.split60mMs,
        timingMethod: widget.timingMethod,
        isOfficial: false,
        videoPath: savedVideo.path,
        recordedAt: DateTime.now(),
        deviceId: 'device',
      );
      await db.createRun(run);

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ChooseGhostScreen(
              currentRunMs: widget.totalTimeMs,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Result')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.timer, size: 80, color: Color(0xFF0E6E4E)),
            const SizedBox(height: 16),
            Text(
              _format(widget.totalTimeMs),
              style: const TextStyle(fontSize: 56, fontWeight: FontWeight.bold),
            ),
            const Text('Total time', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 24),
            _splitRow('30 m split', widget.split30mMs),
            _splitRow('60 m split', widget.split60mMs),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.amber.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info, color: Colors.amber),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Video-timed result — marked unofficial.',
                      style: TextStyle(color: Colors.amber),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _saving ? null : _saveAndContinue,
                child: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Choose ghost and replay'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _splitRow(String label, int? ms) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Text(
            ms != null ? _format(ms) : '—',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: ms != null ? Colors.black : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
