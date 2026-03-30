// lib/screens/edit_preview_screen.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:video_player/video_player.dart';

class EditPreviewScreen extends StatefulWidget {
  final String filePath; // This is now the PROCESSED file path
  final String type;

  const EditPreviewScreen({
    super.key,
    required this.filePath,
    required this.type,
  });

  @override
  State<EditPreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<EditPreviewScreen> {
  VideoPlayerController? controller;
  bool isReady = false;
  bool isPlaying = true;

  bool get isVideo => widget.type == 'video';

  @override
  void initState() {
    super.initState();
    if (isVideo) {
      _initVideo();
    } else {
      // For images, we are ready immediately
      isReady = true;
    }
  }

  Future<void> _initVideo() async {
    controller = VideoPlayerController.file(File(widget.filePath));
    await controller!.initialize();
    if (!mounted) return;
    controller!
     ..setLooping(true)
     ..play();
    setState(() => isReady = true);
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  /// 💾 SAVE TO GALLERY
  /// This function now simply saves the widget.filePath because it's ALREADY PROCESSED.
  /// No more FFmpeg commands are needed here.
  Future<void> _saveToGallery() async {
    final permission = await PhotoManager.requestPermissionExtend();
    if (!(permission.isAuth || permission.isLimited)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Gallery permission denied")),
      );
      return;
    }

    try {
      if (isVideo) {
        await PhotoManager.editor.saveVideo(File(widget.filePath), title: "video_${DateTime.now().millisecondsSinceEpoch}.mp4");
      } else {
        await PhotoManager.editor.saveImageWithPath(widget.filePath, title: "image_${DateTime.now().millisecondsSinceEpoch}.png");
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Saved to gallery ✅")),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error saving to gallery: $e")),
      );
    }
  }

  void _togglePlay() {
    if (controller == null ||!controller!.value.isInitialized) return;
    setState(() {
      isPlaying? controller!.pause() : controller!.play();
      isPlaying =!isPlaying;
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
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: () { /* Your upload logic here */ },
            child: const Text(
              "Upload",
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
        ],
      ),
      body: Center(
        child:!isReady
           ? const CircularProgressIndicator(color: Colors.white)
            : Stack(
                alignment: Alignment.center,
                children: [
                  // This displays the FINAL, PROCESSED media.
                  isVideo
                     ? AspectRatio(
                          aspectRatio: controller!.value.aspectRatio,
                          child: GestureDetector(
                            onTap: _togglePlay,
                            child: VideoPlayer(controller!)
                          ),
                        )
                      : Image.file(File(widget.filePath), fit: BoxFit.contain),

                  // Play/pause button overlay
                  if (isVideo &&!isPlaying)
                    Icon(Icons.play_arrow, color: Colors.white.withOpacity(0.7), size: 60),

                  // Save button at the bottom
                  Positioned(
                    bottom: 20,
                    child: ElevatedButton.icon(
                      onPressed: _saveToGallery,
                      icon: const Icon(Icons.download),
                      label: const Text("Save"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
