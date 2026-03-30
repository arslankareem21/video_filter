import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';

import 'package:path/path.dart' show join;
import 'package:permission_handler/permission_handler.dart';

import 'package:video_app/screen/preview_screen.dart';

class CustomCameraView extends StatefulWidget {
  const CustomCameraView({super.key});

  @override
  State<CustomCameraView> createState() => _CustomCameraViewState();
}

class _CustomCameraViewState extends State<CustomCameraView> {
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  bool _isRecording = false;
  Timer? _recordTimer;
  int _secondsRecorded = 0;
  final int _maxVideoDurationSeconds = 30;
  double _currentZoomLevel = 1.0;
  double _minAvailableZoom = 1.0;
  double _maxAvailableZoom = 1.0;
  bool _isCameraInitialized = false; // Track initialization state

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    // Request permissions
    final cameraStatus = await Permission.camera.request();
    final micStatus = await Permission.microphone.request();

    if (!cameraStatus.isGranted ||!micStatus.isGranted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Camera and microphone permissions are required.')),
        );
        Navigator.pop(context, null); // Return null on permission denial
      }
      return;
    }

    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No cameras found.')),
          );
          Navigator.pop(context, null);
        }
        return;
      }

      _cameraController = CameraController(
        _cameras.firstWhere(
          (camera) => camera.lensDirection == CameraLensDirection.back,
          orElse: () => _cameras.first,
        ),
        ResolutionPreset.max,
        
        enableAudio: true,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );

      await _cameraController!.initialize();

      _minAvailableZoom = await _cameraController!.getMinZoomLevel();
      _maxAvailableZoom = await _cameraController!.getMaxZoomLevel();

      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
        });
      }
    } on CameraException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error initializing camera: ${e.description}')),
        );
        Navigator.pop(context, null); // Return null on camera error
      }
    }
  }

  @override
  void dispose() {
    // Ensure camera controller is disposed properly
    _cameraController?.dispose();
    _recordTimer?.cancel();
    super.dispose();
  }

  // Handle post-capture flow to PreviewScreen
  Future<void> _handleCapturedMedia(File file, String type) async {
    final Map<String, dynamic>? result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PreviewScreen(
          filePath: file.path,
          type: type,
        ),
      ),
    );

    // If result is not null, it means 'Next' was pressed on PreviewScreen
    if (result!= null) {
      Navigator.pop(context, result); // Pass result back to MediaPickerBottomSheet
    }
    // If result is null, user hit back on PreviewScreen. Stay in CustomCameraView.
  }

  // Handle photo capture
  Future<void> _takePicture() async {
    if (!_isCameraInitialized || _cameraController == null) return;

    try {
      final XFile image = await _cameraController!.takePicture();
      final File file = File(image.path);
      _handleCapturedMedia(file, 'image');
    } on CameraException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error taking picture: ${e.description}')),
        );
      }
    }
  }

  // Handle video recording start
  Future<void> _startVideoRecording() async {
    if (!_isCameraInitialized || _cameraController == null || _cameraController!.value.isRecordingVideo) {
      return;
    }

    try {
      await _cameraController!.startVideoRecording();
      setState(() {
        _isRecording = true;
        _secondsRecorded = 0;
      });

      _recordTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          _secondsRecorded++;
        });
        if (_secondsRecorded >= _maxVideoDurationSeconds) {
          _stopVideoRecording(); // Auto-stop after max duration
        }
      });
    } on CameraException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error starting video recording: ${e.description}')),
        );
      }
    }
  }

  // Handle video recording stop
  Future<void> _stopVideoRecording() async {
    if (!_isCameraInitialized || _cameraController == null ||!_cameraController!.value.isRecordingVideo) {
      return;
    }

    try {
      _recordTimer?.cancel();
      final XFile video = await _cameraController!.stopVideoRecording();
      final File file = File(video.path);
      _handleCapturedMedia(file, 'video');
    } on CameraException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error stopping video recording: ${e.description}')),
        );
      }
    } finally {
      setState(() {
        _isRecording = false;
        _secondsRecorded = 0;
      });
    }
  }

  // Toggle between front and back camera
  Future<void> _toggleCamera() async {
    if (!_isCameraInitialized || _cameras.isEmpty || _cameraController == null) return;

    final CameraDescription newCamera = _cameras.firstWhere(
      (camera) => camera.lensDirection!= _cameraController!.description.lensDirection,
      orElse: () => _cameras.first,
    );

    // If the new camera is the same as current, or no other camera found
    if (newCamera.lensDirection == _cameraController!.description.lensDirection && _cameras.length == 1) return;

    // Dispose current controller
    await _cameraController!.dispose();

    // Create new controller
    _cameraController = CameraController(
      newCamera,
      ResolutionPreset.max,
      enableAudio: true,
      imageFormatGroup: ImageFormatGroup.yuv420,
    );

    try {
      await _cameraController!.initialize();
      _minAvailableZoom = await _cameraController!.getMinZoomLevel();
      _maxAvailableZoom = await _cameraController!.getMaxZoomLevel();
    } on CameraException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error switching camera: ${e.description}')),
        );
      }
    }

    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isCameraInitialized || _cameraController == null) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final size = MediaQuery.of(context).size;
    var scale = size.aspectRatio * _cameraController!.value.aspectRatio;
    if (scale < 1) scale = 1 / scale;

    return PopScope(
      canPop:!_isRecording, // Allow pop if not recording
      onPopInvoked: (didPop) {
        if (didPop) {
          // If a pop is allowed and it's a system back button, we're good.
          // If we're recording, canPop is false, so this won't be invoked.
          return;
        }
        // If canPop is false (i.e., _isRecording is true), this means
        // user tried to use system back button during recording.
        if (_isRecording) {
          _stopVideoRecording(); // Stop recording instead of popping
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            Positioned.fill(
              child: Transform.scale(
                scale: scale,
                child: Center(
                  child: CameraPreview(_cameraController!),
                ),
              ),
            ),

            // Top controls
            Positioned(
              top: 40,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white, size: 30),
                    onPressed: () {
                      if (_isRecording) {
                        _stopVideoRecording(); // Stop recording first
                      }
                      Navigator.pop(context, null); // Always pop with null on close
                    },
                  ),
                  if (_isRecording)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        '${_secondsRecorded.toString().padLeft(2, '0')}/${_maxVideoDurationSeconds.toString().padLeft(2, '0')}',
                        style: const TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ),
                  IconButton(
                    icon: const Icon(Icons.flip_camera_ios, color: Colors.white, size: 30),
                    onPressed: _toggleCamera,
                  ),
                ],
              ),
            ),

            // Zoom slider
            Positioned(
              right: 10,
              top: MediaQuery.of(context).size.height / 3,
              bottom: MediaQuery.of(context).size.height / 3,
              child: RotatedBox(
                quarterTurns: 3,
                child: SizedBox(
                  width: 200,
                  child: Slider(
                    value: _currentZoomLevel,
                    min: _minAvailableZoom,
                    max: _maxAvailableZoom,
                    activeColor: Colors.white,
                    inactiveColor: Colors.white54,
                    onChanged: (value) async {
                      _currentZoomLevel = value;
                      await _cameraController!.setZoomLevel(value);
                      setState(() {});
                    },
                  ),
                ),
              ),
            ),

            // Capture button and controls
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Center(
                child: GestureDetector(
                  onTap: _takePicture,
                  onLongPressStart: (_) => _startVideoRecording(),
                  onLongPressEnd: (_) => _stopVideoRecording(),
                  child: Container(
                    height: 40,
                    width: 40,
                    decoration: BoxDecoration(
                      color: _isRecording? Colors.red : Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white,
                        width: 5,
                      ),
                    ),
                    child: _isRecording
                       ? const Icon(Icons.stop, color: Colors.white, size: 40)
                        : const Icon(Icons.camera, color: Colors.black, size: 40),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}