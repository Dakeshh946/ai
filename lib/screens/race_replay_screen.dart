import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../models/run_model.dart';

class RaceReplayScreen extends StatefulWidget {
  final String? ghostId;
  final int currentRunMs;
  const RaceReplayScreen({super.key, this.ghostId, required this.currentRunMs});

  @override
  State<RaceReplayScreen> createState() => _RaceReplayScreenState();
}

class _RaceReplayScreenState extends State<RaceReplayScreen> {
  RunModel? _ghostRun;
  VideoPlayerController? _videoController;
  bool _loading = true;
  String? _error;
  String? _videoError;

  @override
  void initState() {
    super.initState();
    _loadGhost();
  }

  Future<void> _loadGhost() async {
    if (widget.ghostId == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    try {
      final auth = context.read<AuthService>();
      final uid = auth.currentUser?.uid;
      if (uid == null) throw Exception('Not signed in');
      final runs = await context.read<DatabaseService>().userRuns(uid).first;
      final ghost = runs.firstWhere(
        (r) => r.id == widget.ghostId,
        orElse: () => throw Exception('Ghost run not found'),
      );
      if (mounted) {
        setState(() {
          _ghostRun = ghost;
          _loading = false;
        });
      }
      final videoPath = ghost.videoPath;
      if (videoPath != null && videoPath.startsWith('/')) {
        final controller = VideoPlayerController.file(File(videoPath));
        try {
          await controller.initialize();
          if (!mounted) {
            await controller.dispose();
            return;
          }
          setState(() => _videoController = controller);
        } catch (e) {
          await controller.dispose();
          if (mounted) setState(() => _videoError = e.toString());
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  String _format(int ms) {
    final s = ms / 1000;
    return s.toStringAsFixed(2);
  }

  String? _gapLabel(int? ghostMs) {
    if (ghostMs == null) return null;
    final gap = widget.currentRunMs - ghostMs;
    final sign = gap >= 0 ? '+' : '-';
    return '$sign${_format(gap.abs())}s';
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Race Replay')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Text(
                    'Runner vs Ghost',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      color: Colors.black.withOpacity(0.05),
                      child: _videoController == null
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.directions_run,
                                    size: 64, color: Color(0xFF0E6E4E)),
                                const SizedBox(height: 12),
                                const Text('You', style: TextStyle(fontSize: 18)),
                                const SizedBox(height: 32),
                                const VerticalDivider(thickness: 2),
                                const SizedBox(height: 32),
                                const Icon(Icons.accessibility_new,
                                    size: 64, color: Colors.grey),
                                const SizedBox(height: 12),
                                const Text('Ghost',
                                    style: TextStyle(fontSize: 18, color: Colors.grey)),
                              ],
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                AspectRatio(
                                  aspectRatio:
                                      _videoController!.value.aspectRatio,
                                  child: VideoPlayer(_videoController!),
                                ),
                                IconButton(
                                  icon: Icon(_videoController!.value.isPlaying
                                      ? Icons.pause
                                      : Icons.play_arrow),
                                  onPressed: () {
                                    setState(() {
                                      _videoController!.value.isPlaying
                                          ? _videoController!.pause()
                                          : _videoController!.play();
                                    });
                                  },
                                ),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Your time: ${_format(widget.currentRunMs)}',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  if (_ghostRun == null && widget.ghostId != null)
                    const Text(
                      'Ghost run not found.',
                      style: TextStyle(fontSize: 16, color: Colors.red),
                    )
                  else if (_ghostRun == null)
                    const Text(
                      'No previous best to race against.',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    )
                  else ...[
                    Text(
                      'Ghost time: ${_format(_ghostRun!.totalTimeMs)}',
                      style: const TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Gap: ${_gapLabel(_ghostRun!.totalTimeMs)}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: widget.currentRunMs <= _ghostRun!.totalTimeMs
                            ? Colors.green
                            : Colors.red,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text('Gap at each split:', style: TextStyle(fontSize: 14, color: Colors.grey)),
                    const SizedBox(height: 8),
                    _gapRow('30 m', _ghostRun!.split30mMs),
                    _gapRow('60 m', _ghostRun!.split60mMs),
                    _gapRow('Finish', _ghostRun!.totalTimeMs),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    Text(_error!, style: const TextStyle(color: Colors.red)),
                  ],
                  if (_videoError != null) ...[
                    const SizedBox(height: 8),
                    Text('Could not load local video: $_videoError',
                        style: const TextStyle(color: Colors.red)),
                  ],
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

  Widget _gapRow(String label, int? ghostMs) {
    if (ghostMs == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 14)),
            const Text('—', style: TextStyle(fontSize: 14, color: Colors.grey)),
          ],
        ),
      );
    }
    final gap = widget.currentRunMs - ghostMs;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14)),
          Text(
            '${gap >= 0 ? '+' : '-'}${_format(gap.abs())}s',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: gap <= 0 ? Colors.green : Colors.red,
            ),
          ),
        ],
      ),
    );
  }
}
