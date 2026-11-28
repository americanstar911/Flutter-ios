import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

import '../models/diary_entry.dart';
import '../widgets/diary_card.dart';

class DiaryScreen extends StatefulWidget {
  const DiaryScreen({super.key});

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  final picker = ImagePicker();
  final captionController = TextEditingController();

  String? photoPath;
  Position? position;
  DateTime? timestamp;
  bool isLoadingGps = false;

  // Diary is kept in memory, it is cleared when the app is closed.
  final List<DiaryEntry> entries = [];

  @override
  void dispose() {
    captionController.dispose();
    super.dispose();
  }

  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // Dialog for the cases when the user must change something in settings.
  void showSettingsDialog(String title, String text, bool openGpsSettings) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: Text(text),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                if (openGpsSettings) {
                  Geolocator.openLocationSettings();
                } else {
                  Geolocator.openAppSettings();
                }
              },
              child: const Text('Open settings'),
            ),
          ],
        );
      },
    );
  }

  // Camera or gallery, the photo is compressed by image_picker.
  Future<void> pickPhoto(ImageSource source) async {
    try {
      final file = await picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1080,
      );

      // The user closed the camera or the gallery without a photo.
      if (file == null) return;
      if (!mounted) return;

      setState(() {
        photoPath = file.path;
      });

      // After a new photo from the camera we get the GPS automatically.
      if (source == ImageSource.camera) {
        await fetchLocation();
      }
    } catch (e) {
      if (!mounted) return;
      showMessage('Could not open camera or gallery. Check the permissions.');
    }
  }

  Future<void> fetchLocation() async {
    // Step 1: is GPS turned on?
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (!mounted) return;
      showSettingsDialog(
        'GPS is off',
        'Please turn on location services to get your coordinates.',
        true,
      );
      return;
    }

    // Step 2: do we have the permission?
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (!mounted) return;

    if (permission == LocationPermission.denied) {
      showMessage('Location permission was denied');
      return;
    }

    // "Don't ask again": the system dialog will not appear anymore.
    if (permission == LocationPermission.deniedForever) {
      showSettingsDialog(
        'Permission blocked',
        'Location permission is blocked. Please allow it in the app settings.',
        false,
      );
      return;
    }

    // Step 3: get the position and show the loading spinner meanwhile.
    setState(() {
      isLoadingGps = true;
    });

    try {
      final result = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      position = result;
      timestamp = DateTime.now();
    } catch (e) {
      if (mounted) {
        showMessage('Could not get your location. Try again.');
      }
    }

    if (!mounted) return;

    setState(() {
      isLoadingGps = false;
    });
  }

  void saveEntry() {
    if (photoPath == null) {
      showMessage('Take or pick a photo first');
      return;
    }

    if (position == null) {
      showMessage('Fetch the GPS location first');
      return;
    }

    String caption = captionController.text.trim();
    if (caption.isEmpty) {
      caption = 'Untitled';
    }

    final entry = DiaryEntry(
      photoPath: photoPath!,
      caption: caption,
      latitude: position!.latitude,
      longitude: position!.longitude,
      time: timestamp ?? DateTime.now(),
    );

    setState(() {
      entries.insert(0, entry);
      photoPath = null;
      position = null;
      timestamp = null;
    });

    captionController.clear();
    showMessage('Entry saved');
  }

  @override
  Widget build(BuildContext context) {
    final latText = position == null
        ? '-'
        : position!.latitude.toStringAsFixed(6);
    final lngText = position == null
        ? '-'
        : position!.longitude.toStringAsFixed(6);
    final altText = position == null
        ? '-'
        : '${position!.altitude.toStringAsFixed(1)} m';
    final accuracyText = position == null
        ? '-'
        : '± ${position!.accuracy.toStringAsFixed(1)} m';
    final timeText = timestamp == null ? '-' : formatTime(timestamp!);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Narxoz Photo Journal'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Photo preview, or a camera icon if there is no photo yet.
          Container(
            height: 250,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(16),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: photoPath == null
                  ? const Center(
                      child: Icon(
                        Icons.camera_alt,
                        size: 64,
                        color: Colors.grey,
                      ),
                    )
                  : Image.file(
                      File(photoPath!),
                      fit: BoxFit.cover,
                      width: double.infinity,
                    ),
            ),
          ),
          const SizedBox(height: 16),

          // GPS data
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: isLoadingGps
                  ? const Center(child: CircularProgressIndicator())
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Latitude: $latText'),
                        const SizedBox(height: 4),
                        Text('Longitude: $lngText'),
                        const SizedBox(height: 4),
                        Text('Altitude: $altText'),
                        const SizedBox(height: 4),
                        Text('Accuracy: $accuracyText'),
                        const SizedBox(height: 4),
                        Text('Timestamp: $timeText'),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => pickPhoto(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera),
                  label: const Text('Take Photo'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => pickPhoto(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Pick Gallery'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonalIcon(
              onPressed: isLoadingGps ? null : fetchLocation,
              icon: const Icon(Icons.my_location),
              label: const Text('Fetch Current GPS Location'),
            ),
          ),

          const Divider(height: 32),

          TextField(
            controller: captionController,
            decoration: const InputDecoration(
              labelText: 'Caption',
              hintText: 'Campus Quad at Narxoz',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: saveEntry,
              icon: const Icon(Icons.save),
              label: const Text('Save Entry to Diary'),
            ),
          ),

          const SizedBox(height: 24),
          const Text(
            'Diary Entries',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          if (entries.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text('No entries yet'),
            )
          else
            ...entries.map((entry) => DiaryCard(entry: entry)),
        ],
      ),
    );
  }
}
