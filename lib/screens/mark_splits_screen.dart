import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import '../models/run_model.dart';
import 'result_screen.dart';

class MarkSplitsScreen extends StatefulWidget {
  final XFile videoFile;
  const MarkSplitsScreen({super.key, required this.videoFile});

  @override
  State<MarkSplitsScreen> createState() => _MarkSplitsScreenState();
}

class _MarkSplitsScreenState extends State<MarkSplitsScreen> {
  VideoPlayerController? _controller;
  int? _startMs;
  int? _split30mMs;
  int? _split60mMs;
  int? _finishMs;
  bool _started = false;
  bool _isPlaying = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initVideo();
  }

  Future<void> _initVideo() async {
    try {
      _controller = VideoPlayerController.file(File(widget.videoFile.path));
      await _controller!.initialize();
      if (!mounted) return;
      setState(() {});
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    }
  }

  void _mark(String label) {
    if (_controller == null || !_controller!.value.isInitialized) return;
    final now = _controller!.value.position.inMilliseconds;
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

  void _togglePlay() {
    if (_controller == null || !_controller!.value.isInitialized) return;
    setState(() {
      _isPlaying = !_isPlaying;
      if (_isPlaying) {
        _controller!.play();
      } else {
        _controller!.pause();
      }
    });
  }

  bool get _canFinish => _startMs != null && _finishMs != null;

  int _totalTimeMs() => _finishMs! - _startMs!;

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mark splits')),
      body: Column(
        children: [
          Expanded(
            child: _controller == null || !_controller!.value.isInitialized
                ? const Center(child: CircularProgressIndicator())
                : Stack(
                    children: [
                      VideoPlayer(_controller!),
                      Positioned.fill(
                        child: Container(
                          color: Colors.black.withOpacity(0.25),
                          child: const Center(
                            child: Text(
                              'Tap start/30m/60m/finish as the runner passes each point.\n'
                              'Skip any mark not visible — it will stay null (never estimated).',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white70),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: VideoProgressIndicator(
                          _controller!,
                          allowScrubbing: true,
                          colors: const VideoProgressColors(
                            playedColor: Color(0xFF0E6E4E),
                            bufferedColor: Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isPlaying ? null : () => _mark('start'),
                        icon: const Icon(Icons.play_circle),
                        label: const Text('Start'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0E6E4E),
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isPlaying ? null : () => _mark('30m'),
                        icon: const Icon(Icons.timer),
                        label: const Text('30 m'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isPlaying ? null : () => _mark('60m'),
                        icon: const Icon(Icons.timer),
                        label: const Text('60 m'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _canFinish ? null : () => _mark('finish'),
                        icon: const Icon(Icons.stop),
                        label: const Text('Finish'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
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
                  child: ElevatedButton.icon(
                    onPressed: _canFinish ? _continue : null,
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Continue to result'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0E6E4E),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: IconButton(
                        onPressed: _togglePlay,
                        icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
                      ),
                    ),
                    if (_error != null)
                      Expanded(
                        child: Text(
                          _error!,
                          style: const TextStyle(color: Colors.red),
                          textAlign: TextAlign.center,
                        ),
                      ),
                  ],
                ),
                if (_error != null) const SizedBox(height: 8),
              ],
            ),
          ),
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
