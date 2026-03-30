// lib/screens/editor_screen.dart

import 'dart:io';
import 'package:ffmpeg_kit_flutter_new_min_gpl/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new_min_gpl/return_code.dart';
import 'package:ffmpeg_kit_flutter_new_min_gpl/session.dart'; // <-- Import Session
import 'package:ffmpeg_kit_flutter_new_min_gpl/statistics.dart'; // <-- Import Statistics
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';

import '../filter/filter_config.dart';
import 'edit_preview_screen.dart';

class EditorScreen extends StatefulWidget {
  final String fileType;
  final String filePath;

  const EditorScreen({
    super.key,
    required this.fileType,
    required this.filePath,
  });

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  VideoPlayerController? _controller;
  int selectedIndex = 0;
  bool isProcessing = false;
  double _progress = 0.0;
  int? _videoDurationMs;

  bool get isVideo => widget.fileType == "video";
  bool get hasFilter => filters[selectedIndex].ffmpegFilter.isNotEmpty;

  @override
  void initState() {
    super.initState();
    if (isVideo) {
      _controller = VideoPlayerController.file(File(widget.filePath))
       ..initialize().then((_) {
          if (!mounted) return;
          _controller!.setLooping(true);
          _controller!.play();
          _videoDurationMs = _controller!.value.duration.inMilliseconds;
          setState(() {});
        });
    }
  }

  @override
  void dispose() {
    if (_controller!= null) {
      _controller!.dispose();
    }
    FFmpegKit.cancel(); // Also cancel any ongoing FFmpeg operations
    super.dispose();
  }

  Future<void> _onNext() async {
    setState(() {
      isProcessing = true;
      _progress = 0.0;
    });

    final dir = await getTemporaryDirectory();
    final filter = filters[selectedIndex].ffmpegFilter;
    final String outPath = isVideo
       ? "${dir.path}/processed_${DateTime.now().millisecondsSinceEpoch}.mp4"
        : "${dir.path}/processed_${DateTime.now().millisecondsSinceEpoch}.png";

    final String cmd =!hasFilter
       ? "-i '${widget.filePath}' -c copy '$outPath'"
        : isVideo
           ? "-i '${widget.filePath}' -vf \"format=yuv420p,$filter\" -preset ultrafast '$outPath'"
            : "-i '${widget.filePath}' -vf \"$filter\" '$outPath'";

    // ✅ CORRECTED: Use `FFmpegKit.executeAsync` with named callbacks
    await FFmpegKit.executeAsync(
      cmd,
      (Session session) async {
        // --- COMPLETE CALLBACK ---
        final returnCode = await session.getReturnCode();

        if (ReturnCode.isSuccess(returnCode)) {
          // Success
          if (!mounted) return;
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => EditPreviewScreen(
                filePath: outPath,
                type: widget.fileType,
              ),
            ),
          );
        } else if (ReturnCode.isCancel(returnCode)) {
          // Cancellation
          debugPrint('FFmpeg processing was cancelled.');
        } else {
          // Error
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Error applying filter!")),
          );
        }

        // Reset the UI state regardless of outcome
        if (mounted) {
          setState(() => isProcessing = false);
        }
      },
      null, // logCallback (not needed for this)
      (Statistics statistics) {
        // --- STATISTICS CALLBACK (FOR PROGRESS) ---
        if (isVideo && _videoDurationMs!= null && _videoDurationMs! > 0) {
          final newProgress = statistics.getTime() / _videoDurationMs!;
          if (mounted) {
            setState(() {
              _progress = newProgress.clamp(0.0, 1.0);
            });
          }
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedFilter = filters[selectedIndex];

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Editor"),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: ColorFiltered(
                colorFilter: ColorFilter.matrix(selectedFilter.matrix),
                child: isVideo
                   ? (_controller!= null && _controller!.value.isInitialized)
                       ? AspectRatio(
                            aspectRatio: _controller!.value.aspectRatio,
                            child: VideoPlayer(_controller!),
                          )
                        : const CircularProgressIndicator(color: Colors.white)
                    : Image.file(File(widget.filePath), fit: BoxFit.contain),
              ),
            ),
          ),
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: filters.length,
              itemBuilder: (_, i) {
                final isSelected = i == selectedIndex;
                final filter = filters[i];
                return GestureDetector(
                  onTap: isProcessing? null : () => setState(() => selectedIndex = i),
                  child: Container(
                    width: 90,
                    margin: const EdgeInsets.all(8),
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      border: isSelected? Border.all(color: Colors.blue, width: 2) : null,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        filter.name,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16)),
          onPressed: isProcessing? null : _onNext,
          child: isProcessing
             ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      isVideo
                         ? 'Processing ${(_progress * 100).toInt()}%'
                          : 'Processing...',
                    ),
                  ],
                )
              : Text(hasFilter? "Apply & Next" : "Next"),
        ),
      ),
    );
  }
}