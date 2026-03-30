import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_app/screen/preview_screen.dart';

import 'camera_picker_widget.dart';

class CreateMediaScreen extends StatefulWidget {
  const CreateMediaScreen({super.key});

  @override
  State<CreateMediaScreen> createState() => _CreateMediaScreenState();
}

class _CreateMediaScreenState extends State<CreateMediaScreen> {
  List<AssetEntity> mediaList = [];

  String mode = "gallery"; // gallery or reels

  File? selectedFile;
  String? selectedType;

  bool videoTooLong = false;

  @override
  void initState() {
    super.initState();
    loadMedia();
  }

  /// LOAD MEDIA
  Future<void> loadMedia() async {
    final permission = await PhotoManager.requestPermissionExtend();

    if (!permission.isAuth) return;

    final albums = await PhotoManager.getAssetPathList(
      type: mode == "gallery" ? RequestType.image : RequestType.video,
      hasAll: true,
    );

    if (albums.isEmpty) return;

    final media = await albums.first.getAssetListPaged(page: 0, size: 200);

    setState(() {
      mediaList = media;
    });
  }

  /// SELECT MEDIA
  Future<void> selectMedia(AssetEntity asset) async {
    final file = await asset.file;

    if (file == null) return;

    if (asset.type == AssetType.video) {
      final duration = asset.videoDuration;

      if (duration.inSeconds > 30) {
        setState(() {
          videoTooLong = true;
          selectedFile = file;
          selectedType = "video";
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Video must be ≤ 30 seconds")),
        );

        return;
      }
    }

    setState(() {
      selectedFile = file;
      selectedType = asset.type == AssetType.video ? "video" : "image";
      videoTooLong = false;
    });
  }

  /// OPEN CAMERA
  void openCamera() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CustomCameraView()),
    );

    if (result != null && result['file'] != null) {
      setState(() {
        selectedFile = result['file'];
        selectedType = result['type'];
      });
    }
  }

  /// TOP BAR
  Widget topBar() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(
                mode == "gallery" ? Icons.image : Icons.video_library,
                color: Colors.white,
              ),

              const SizedBox(width: 6),

              Text(
                mode == "gallery" ? "Gallery" : "Reels",
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
            ],
          ),

          IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  /// GRID
  Widget grid() {
    return Expanded(
      child: GridView.builder(
        itemCount: mediaList.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 2,
          mainAxisSpacing: 2,
        ),
        itemBuilder: (context, index) {
          final asset = mediaList[index];

          return FutureBuilder<Uint8List?>(
            future: asset.thumbnailDataWithSize(const ThumbnailSize(200, 200)),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return Container(color: Colors.grey);
              }

              return GestureDetector(
                onTap: () => selectMedia(asset),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Image.memory(snapshot.data!, fit: BoxFit.cover),
                    ),

                    if (asset.type == AssetType.video)
                      const Positioned(
                        bottom: 4,
                        right: 4,
                        child: Icon(Icons.videocam, color: Colors.white),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// RIGHT ICON COLUMN
  Widget rightIcons() {
    return Positioned(
      right: 10,
      top: MediaQuery.of(context).size.height * 0.35,
      child: Column(
        children: [
          IconButton(
            icon: const Icon(Icons.image, color: Colors.white),
            onPressed: () {
              setState(() {
                mode = "gallery";
              });
              loadMedia();
            },
          ),

          const SizedBox(height: 20),

          IconButton(
            icon: const Icon(Icons.video_library, color: Colors.white),
            onPressed: () {
              setState(() {
                mode = "reels";
              });
              loadMedia();
            },
          ),

          const SizedBox(height: 20),

          IconButton(
            icon: const Icon(
              Icons.radio_button_on,
              color: Colors.red,
              size: 36,
            ),
            onPressed: openCamera,
          ),
        ],
      ),
    );
  }

  /// BOTTOM BUTTONS
  Widget bottomButtons() {
    bool nextEnabled = selectedFile != null && !videoTooLong;

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[900],
              ),
              onPressed: selectedFile != null ? () {} : null,
              child: const Text("Edit with AI"),
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: nextEnabled ? Colors.blue : Colors.grey,
              ),
              onPressed: nextEnabled
                  ? () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PreviewScreen(
                            filePath: selectedFile!.path,
                            type: selectedType!,
                          ),
                        ),
                      );
                    }
                  : null,
              child: const Text("Next"),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(top: 20),
          child: Stack(
            children: [
              Column(children: [topBar(), grid(), bottomButtons()]),

              rightIcons(),
            ],
          ),
        ),
      ),
    );
  }
}
