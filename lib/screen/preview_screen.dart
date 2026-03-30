import 'dart:io';
import 'package:flutter/material.dart';
import 'package:video_app/screen/video_editor_screen.dart';




import 'package:video_player/video_player.dart';

class PreviewScreen extends StatefulWidget {
  final String filePath;
  final String type; // 'image' or 'video'

  const PreviewScreen({super.key, required this.filePath, required this.type});

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  VideoPlayerController? _videoPlayerController;
  bool _isInitialized = false;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    if (widget.type == 'video') {
      _initVideoPlayer();
    } else {
      _isInitialized = true; // Image needs no controller
    }
  }

  Future<void> _initVideoPlayer() async {
    _videoPlayerController = VideoPlayerController.file(File(widget.filePath));
    await _videoPlayerController?.initialize();
    setState(() {
      _isInitialized = true;
      _isPlaying = true;
    });
    _videoPlayerController?.setLooping(true);
    _videoPlayerController?.play();
  }

  @override
  void dispose() {
    _videoPlayerController?.dispose();
    super.dispose();
  }

  void _onNextPressed() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            EditorScreen(fileType: widget.type, filePath: widget.filePath),
      ),
    );
  }

  void _togglePlayPause() {
    if (_videoPlayerController == null) return;
    setState(() {
      if (_videoPlayerController!.value.isPlaying) {
        _videoPlayerController!.pause();
        _isPlaying = false;
      } else {
        _videoPlayerController!.play();
        _isPlaying = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Preview"),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context, null),
        ),
        actions: [
          TextButton(
            onPressed: _onNextPressed,
            child: const Text(
              "Next",
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
        ],
      ),
      body: Center(
        child: _isInitialized
            ? Stack(
                alignment: Alignment.center,
                children: [
                  widget.type == 'image'
                      ? Image.file(File(widget.filePath), fit: BoxFit.contain)
                      : AspectRatio(
                          aspectRatio:
                              _videoPlayerController!.value.aspectRatio,
                          child: VideoPlayer(_videoPlayerController!),
                        ),
                  if (widget.type == 'video')
                    Positioned(
                      bottom: 30,
                      child: FloatingActionButton(
                        backgroundColor: Colors.black54,
                        onPressed: _togglePlayPause,
                        child: Icon(
                          _isPlaying ? Icons.pause : Icons.play_arrow,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              )
            : const CircularProgressIndicator(),
      ),
    );
  }
}
