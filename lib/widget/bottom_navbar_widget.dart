import 'package:flutter/material.dart';
import 'package:video_app/screen/home_screen.dart';
import 'package:video_app/screen/reels_screen.dart';

import 'package:photo_manager/photo_manager.dart';

import 'package:video_app/widget/create_mrdia_screen.dart';

class BottomNavBarWidget extends StatefulWidget {
  const BottomNavBarWidget({super.key});

  @override
  State<BottomNavBarWidget> createState() => _BottomNavBarWidgetState();
}

class _BottomNavBarWidgetState extends State<BottomNavBarWidget> {
  int selectedIndex = 0;

  final List<Widget> screens = const [
    HomeScreen(),
    SizedBox.shrink(), // Upload tab handled by sheet
    ReelsScreen(),
  ];

  void onTabTapped(int index) async {
    if (index == 1) {
      final PermissionState permissionState =
          await PhotoManager.requestPermissionExtend();

      if (permissionState.isAuth) {
        // Show the media picker bottom sheet
        final Map<String, dynamic>? selectedMedia = await showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          enableDrag: false,
          backgroundColor: Colors.white,
          builder: (context) {
            return SizedBox(
              height: MediaQuery.of(context).size.height,
              child: const CreateMediaScreen(),
            );
          },
        );

        // Handle the selected media (e.g., upload it)
        if (selectedMedia != null) {
          // Here, you would handle the `selectedMedia['file']` and `selectedMedia['type']`
          // For now, let's just show a snackbar
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                "Selected: ${selectedMedia['file'].path} (${selectedMedia['type']})",
              ),
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              "Media access permission denied. Please grant it in app settings.",
            ),
            action: SnackBarAction(
              label: "Settings",
              onPressed: () {
                PhotoManager.openSetting();
              },
            ),
          ),
        );
      }
    } else {
      setState(() {
        selectedIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: screens[selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: onTabTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.add), label: "Upload"),
          BottomNavigationBarItem(
            icon: Icon(Icons.video_collection),
            label: "Reels",
          ),
        ],
      ),
    );
  }
}
