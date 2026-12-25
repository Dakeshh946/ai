import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../models/run_model.dart';
import 'mark_splits_screen.dart';

class RecordScreen extends StatefulWidget {
  const RecordScreen({super.key});

  @override
  State<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends State<RecordScreen> {
  CameraController? _controller;
  bool _recording = false;
  bool _finished = false;
  XFile? _videoFile;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) setState(() => _error = 'No camera available');
        return;
      }
      _controller = CameraController(
        cameras.first,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await _controller!.initialize();
      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  Future<void> _toggleRecording() async {
    if (_controller == null || !_controller!.value.isInitialized) return;
    setState(() {
      _error = null;
    });
    try {
      if (!_recording) {
        final dir = await getApplicationDocumentsDirectory();
        final path = p.join(
          dir.path,
          'run_${DateTime.now().millisecondsSinceEpoch}.mp4',
        );
        await _controller!.startVideoRecording(path);
        setState(() {
          _recording = true;
        });
      } else {
        final file = await _controller!.stopVideoRecording();
        setState(() {
          _recording = false;
          _finished = true;
          _videoFile = file;
        });
      }
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Record')),
      body: Column(
        children: [
          Expanded(
            child: _controller == null || !_controller!.value.isInitialized
                ? const Center(child: CircularProgressIndicator())
                : Stack(
                    children: [
                      CameraPreview(_controller!),
                      Positioned.fill(
                        child: Container(
                          color: Colors.black.withOpacity(0.25),
                          child: const Center(
                            child: Text(
                              'Place phone at the start of a 100 m track.\n'
                              'Record the full sprint.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white, fontSize: 16),
                            ),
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
                if (_error != null)
                  Text(_error!, style: const TextStyle(color: Colors.red)),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: _toggleRecording,
                    icon: Icon(_recording ? Icons.stop : Icons.videocam),
                    label: Text(_recording ? 'Stop recording' : 'Start recording'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          _recording ? Colors.red : const Color(0xFF0E6E4E),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (_finished && _videoFile != null)
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MarkSplitsScreen(videoFile: _videoFile!),
                        ),
                      ),
                      child: const Text('Mark splits on video'),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
