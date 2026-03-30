import 'package:flutter/material.dart';

class EditingControls extends StatelessWidget {
  final String mediaType;
  final double currentBrightness;
  final String selectedFilter;
  final double currentAspectRatio;

  final ValueChanged<double> onBrightnessChanged;
  final ValueChanged<String> onFilterSelected;
  final VoidCallback onRotate;
  final ValueChanged<double> onAspectRatioSelected;
  final VoidCallback onExport;

  const EditingControls({
    super.key,
    required this.mediaType,
    required this.currentBrightness,
    required this.selectedFilter,
    required this.currentAspectRatio,
    required this.onBrightnessChanged,
    required this.onFilterSelected,
    required this.onRotate,
    required this.onAspectRatioSelected,
    required this.onExport,
  });

  final Map<String, String> filters = const {
    'None': 'none',
    'Grayscale': 'grayscale',
    'Sepia': 'sepia',
    'Invert': 'invert',
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Aspect Ratio Controls
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildAspectRatioButton("9:16", 9 / 16),
            _buildAspectRatioButton("1:1", 1),
            _buildAspectRatioButton("16:9", 16 / 9),
          ],
        ),
        // Brightness Slider
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Slider(
            value: currentBrightness,
            min: -1,
            max: 1,
            onChanged: onBrightnessChanged,
            activeColor: Colors.white,
            inactiveColor: Colors.grey,
          ),
        ),
        // Filter List
        SizedBox(
          height: 60,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: filters.keys.map((key) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: ChoiceChip(
                  label: Text(key),
                  selected: selectedFilter == filters[key],
                  onSelected: (selected) {
                    if (selected) {
                      onFilterSelected(filters[key]!);
                    }
                  },
                  selectedColor: Colors.blue,
                  backgroundColor: Colors.grey[800],
                  labelStyle: TextStyle(color: selectedFilter == filters[key]? Colors.white : Colors.white70),
                ),
              );
            }).toList(),
          ),
        ),
        // Rotation and Export Button
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              icon: const Icon(Icons.rotate_right, color: Colors.white, size: 30),
              onPressed: onRotate,
            ),
            ElevatedButton(
              onPressed: onExport,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(
                mediaType == 'video'? "Export Video" : "Done",
                style: const TextStyle(fontSize: 16, color: Colors.white),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildAspectRatioButton(String text, double ratio) {
    return TextButton(
      onPressed: () => onAspectRatioSelected(ratio),
      child: Text(
        text,
        style: TextStyle(color: currentAspectRatio == ratio? Colors.blue : Colors.white),
      ),
    );
  }
}