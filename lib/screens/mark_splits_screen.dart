import 'package:flutter/material.dart';
import 'dart:io';
import '../models/run_model.dart';
import 'result_screen.dart';

class MarkSplitsScreen extends StatefulWidget {
  final XFile videoFile;
  const MarkSplitsScreen({super.key, required this.videoFile});

  @override
  State<MarkSplitsScreen> createState() => _MarkSplitsScreenState();
}

class _MarkSplitsScreenState extends State<MarkSplitsScreen> {
  int? _startMs;
  int? _split30mMs;
  int? _split60mMs;
  int? _finishMs;
  bool _started = false;
  String? _error;

  void _mark(String label) {
    final now = DateTime.now().millisecondsSinceEpoch;
    setState(() {
      _error = null;
      switch (label) {
        case 'start':
          _startMs = now;
          _started = true;
          break;
        case '30m':
          _split30mMs = now;
          break;
        case '60m':
          _split60mMs = now;
          break;
        case 'finish':
          _finishMs = now;
          break;
      }
    });
  }

  void _unmark(String label) {
    setState(() {
      switch (label) {
        case 'start':
          _startMs = null;
          _started = false;
          break;
        case '30m':
          _split30mMs = null;
          break;
        case '60m':
          _split60mMs = null;
          break;
        case 'finish':
          _finishMs = null;
          break;
      }
    });
  }

  bool get _canFinish => _startMs != null && _finishMs != null;

  int _totalTimeMs() => _finishMs! - _startMs!;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mark splits')),
      body: Column(
        children: [
          Expanded(
            child: Container(
              color: Colors.black,
              child: Center(
                child: Text(
                  'Video preview (placeholder)\nTap start/30m/60m/finish as the runner passes each point.\n'
                  'Skip any mark not visible — it will stay null (never estimated).',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: _splitButton('Start', _startMs, 'start', _unmark)),
                    const SizedBox(width: 8),
                    Expanded(child: _splitButton('30 m', _split30mMs, '30m', _unmark)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _splitButton('60 m', _split60mMs, '60m', _unmark)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _canFinish ? () => _mark('finish') : null,
                        child: const Text('Finish'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0E6E4E),
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _canFinish ? _continue : null,
                    child: const Text('Continue to result'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0E6E4E),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(_error!, style: const TextStyle(color: Colors.red)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _splitButton(String label, int? ms, String key, void Function(String) unmark) {
    final marked = ms != null;
    return OutlinedButton(
      onPressed: () => setState(() => _mark(key)),
      style: OutlinedButton.styleFrom(
        foregroundColor: marked ? Colors.green : Colors.grey,
        side: BorderSide(color: marked ? Colors.green : Colors.grey),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          if (marked) Text(_format(ms!), style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  String _format(int ms) {
    final s = ms / 1000;
    return s.toStringAsFixed(2);
  }

  void _continue() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          videoFile: widget.videoFile,
          totalTimeMs: _totalTimeMs(),
          split30mMs: _split30mMs != null && _startMs != null
              ? _split30mMs! - _startMs!
              : null,
          split60mMs: _split60mMs != null && _startMs != null
              ? _split60mMs! - _startMs!
              : null,
          timingMethod: TimingMethod.video,
        ),
      ),
    );
  }
}
