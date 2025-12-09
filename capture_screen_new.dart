import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CaptureScreenNew extends StatefulWidget {
  final Function(String) onNavigateToAnalysis;

  const CaptureScreenNew({Key? key, required this.onNavigateToAnalysis})
      : super(key: key);

  @override
  State<CaptureScreenNew> createState() => _CaptureScreenNewState();
}

class _CaptureScreenNewState extends State<CaptureScreenNew> {
  // Map to store images for specific views
  final Map<String, File?> _images = {
    'Front': null,
    'Rear': null,
    'Side': null,
    'Udder': null,
    'Top': null,
  };

  bool _isUploading = false;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(String view) async {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Wrap(
        children: [
          ListTile(
            leading: const Icon(Icons.camera_alt),
            title: const Text('Take Photo'),
            onTap: () async {
              Navigator.pop(ctx);
              final XFile? photo = await _picker.pickImage(source: ImageSource.camera);
              if (photo != null) setState(() => _images[view] = File(photo.path));
            },
          ),
          ListTile(
            leading: const Icon(Icons.photo_library),
            title: const Text('Choose from Gallery'),
            onTap: () async {
              Navigator.pop(ctx);
              final XFile? photo = await _picker.pickImage(source: ImageSource.gallery);
              if (photo != null) setState(() => _images[view] = File(photo.path));
            },
          ),
        ],
      ),
    );
  }

  Future<void> _handleUploadAndAnalyze() async {
    // 1. Validation: Ensure ALL critical views are captured (Front, Rear, Side, Top)
    if (_images['Front'] == null || 
        _images['Rear'] == null || 
        _images['Side'] == null || 
        _images['Top'] == null) {
      
      // Use setState only if mounted, though this is usually safe at the start
      if (mounted) setState(() {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please capture Front, Rear, Side, and Top views to continue.'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 3),
          ),
        );
      });
      return;
    }

    // Set uploading status
    if (mounted) setState(() => _isUploading = true);

    try {
      // 2. Generate IDs
      final docRef = FirebaseFirestore.instance.collection('cattle_profiles').doc();
      final String animalId = 'CATTLE-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';

      // 3. Upload Images - MAINTAIN ORDER
      final viewOrder = ['Front', 'Rear', 'Side', 'Udder', 'Top'];
      List<String> imageUrls = [];
      
      for (String view in viewOrder) {
        File? file = _images[view];
        if (file != null) {
          final storageRef = FirebaseStorage.instance
              .ref()
              .child('cattle_uploads/${docRef.id}/$view.jpg');
          
          // CRITICAL: await operations occur here
          await storageRef.putFile(file);
          final url = await storageRef.getDownloadURL();
          imageUrls.add(url);
        }
      }

      // Save to Firestore
      await docRef.set({
        'id': docRef.id,
        'animalId': animalId,
        'userId': FirebaseAuth.instance.currentUser?.uid ?? 'guest',
        'timestamp': FieldValue.serverTimestamp(),
        'imageUrls': imageUrls,
        'status': 'uploaded',
      });

      // 5. Navigate
      // FINAL STABILITY FIX: Check 'mounted' before calling the parent's setState via callback.
      if (mounted) {
          widget.onNavigateToAnalysis(docRef.id);
      }

    } catch (e) {
      print("Upload failed: $e");
      // Only show snackbar if the widget is still mounted
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload failed: $e')),
        );
      }
    } finally {
      // CRITICAL FIX: Only update the uploading status if the widget still exists
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Capture Images'),
        backgroundColor: const Color(0xFF1B5E6F),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Capture Cattle Views",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            const Text(
              "For best results, ensure good lighting and clear view of the animal.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            
            // Image Pickers Grid
            Wrap(
              spacing: 15,
              runSpacing: 15,
              alignment: WrapAlignment.center,
              children: _images.entries.map((entry) {
                return _buildImageCard(entry.key, entry.value);
              }).toList(),
            ),

            const SizedBox(height: 30),
            
            ElevatedButton(
              onPressed: _isUploading ? null : _handleUploadAndAnalyze,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1B5E6F),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isUploading
                  ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        SizedBox(width: 15),
                        Text("Uploading & Processing..."),
                      ],
                    )
                  : const Text(
                      "Upload & Analyze",
                      style: TextStyle(fontSize: 18),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageCard(String title, File? image) {
    return GestureDetector(
      onTap: () => _pickImage(title),
      child: Column(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[400]!),
              image: image != null
                  ? DecorationImage(image: FileImage(image), fit: BoxFit.cover)
                  : null,
            ),
            child: image == null
                ? const Icon(Icons.add_a_photo, color: Colors.grey, size: 30)
                : null,
          ),
          const SizedBox(height: 5),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}