import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Для MethodChannel
import 'package:image_picker/image_picker.dart'; // Для камери

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lab 14 Native',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const NativeLabScreen(),
    );
  }
}

class NativeLabScreen extends StatefulWidget {
  const NativeLabScreen({super.key});

  @override
  State<NativeLabScreen> createState() => _NativeLabScreenState();
}

class _NativeLabScreenState extends State<NativeLabScreen> {
  static const platform = MethodChannel('com.example.lab14/native_channel');

  String _nativeResult = 'No data yet';
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  Future<void> _getNativeData() async {
    String result;
    try {
      final String message = await platform.invokeMethod('getHelloString');
      result = 'Native says: $message';
    } on PlatformException catch (e) {
      result = "Failed to get native data: '${e.message}'.";
    }

    setState(() {
      _nativeResult = result;
    });
  }

  Future<void> _takePhoto() async {
    try {
      final XFile? photo = await _picker.pickImage(source: ImageSource.camera);
      if (photo != null) {
        setState(() {
          _selectedImage = File(photo.path);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error taking photo: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lab 14: Native & Camera')),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_selectedImage != null)
                Container(
                  width: 300,
                  height: 300,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                  ),
                  child: Image.file(_selectedImage!, fit: BoxFit.cover),
                )
              else
                Container(
                  width: 300,
                  height: 300,
                  margin: const EdgeInsets.only(bottom: 20),
                  color: Colors.grey[200],
                  child: const Center(child: Text('No image taken')),
                ),

              ElevatedButton.icon(
                onPressed: _takePhoto,
                icon: const Icon(Icons.camera_alt),
                label: const Text('Take Photo'),
              ),

              const Divider(height: 40),

              Text(
                _nativeResult,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              ElevatedButton.icon(
                onPressed: _getNativeData,
                icon: const Icon(Icons.message),
                label: const Text('Get Message from Native'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
