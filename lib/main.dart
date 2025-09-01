import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:typed_data';
import 'dart:math';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Breast Cancer Detector',
      theme: ThemeData(
        primarySwatch: Colors.pink,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const LoginScreen(),
    );
  }
}

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.pink.shade100,
              Colors.white,
            ],
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.medical_services,
                  size: 100,
                  color: Colors.pink,
                ),
                const SizedBox(height: 20),
                const Text(
                  'Breast Cancer Detector',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.pink,
                  ),
                ),
                const SizedBox(height: 40),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const HomeScreen()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pink,
                    padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    'Get Started',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  XFile? _pickedFile;
  Uint8List? _webImage;
  final ImagePicker _picker = ImagePicker();
  bool _isAnalyzing = false;

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _pickedFile = pickedFile;
      });
      
      if (kIsWeb) {
        var bytes = await pickedFile.readAsBytes();
        setState(() {
          _webImage = bytes;
        });
      }
    }
  }

  Future<void> _analyzeImage() async {
    if (_pickedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please upload an image first')),
      );
      return;
    }

    setState(() {
      _isAnalyzing = true;
    });

    // Simulate processing delay
    await Future.delayed(const Duration(seconds: 2));

    // Mock analysis result using random values
    final random = Random();
    final types = ['Normal', 'Benign', 'Malignant'];
    final selectedType = types[random.nextInt(types.length)];
    final hasCancer = selectedType != 'Normal';
    final accuracy = 70.0 + random.nextDouble() * 25.0; // Between 70% and 95%
    
    final normalProb = selectedType == 'Normal' ? accuracy : (100 - accuracy) / 2;
    final benignProb = selectedType == 'Benign' ? accuracy : (selectedType == 'Normal' ? (100 - accuracy) / 2 : (100 - accuracy) / 4);
    final malignantProb = selectedType == 'Malignant' ? accuracy : (selectedType == 'Normal' ? (100 - accuracy) / 2 : (100 - accuracy) / 4);

    final result = {
      'hasCancer': hasCancer,
      'accuracy': accuracy,
      'type': selectedType,
      'details': {
        'normalProbability': normalProb,
        'benignProbability': benignProb,
        'malignantProbability': malignantProb,
      }
    };

    setState(() {
      _isAnalyzing = false;
    });

    _showResultDialog(result);
  }

  void _showResultDialog(Map<String, dynamic> result) {
    final hasCancer = result['hasCancer'] as bool;
    final accuracy = result['accuracy'] as double;
    final type = result['type'] as String;
    final details = result['details'] as Map<String, dynamic>;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text('Analysis Result'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                hasCancer ? Icons.warning : Icons.check_circle,
                color: hasCancer ? Colors.red : Colors.green,
                size: 50,
              ),
              const SizedBox(height: 20),
              Text(
                hasCancer ? 'Breast Cancer Detected ($type)' : 'No Breast Cancer Detected',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text('Confidence: ${accuracy.toStringAsFixed(2)}%'),
              const SizedBox(height: 20),
              const Text('Detailed Analysis:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              Text('Normal: ${details['normalProbability'].toStringAsFixed(2)}%'),
              Text('Benign: ${details['benignProbability'].toStringAsFixed(2)}%'),
              Text('Malignant: ${details['malignantProbability'].toStringAsFixed(2)}%'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildImageWidget() {
    if (_pickedFile == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_photo_alternate,
              size: 64,
              color: Colors.pink.shade200,
            ),
            const SizedBox(height: 20),
            const Text(
              'Upload your image here',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    if (kIsWeb) {
      return _webImage != null 
        ? Image.memory(
            _webImage!,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          )
        : const Center(child: CircularProgressIndicator());
    } else {
      return Image.file(
        File(_pickedFile!.path),
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Breast Cancer Detector'),
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.pink.shade50,
              Colors.white,
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: double.infinity,
                height: 300,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.2),
                      spreadRadius: 2,
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: _isAnalyzing
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(),
                              SizedBox(height: 16),
                              Text('Analyzing image...'),
                            ],
                          ),
                        )
                      : _buildImageWidget(),
                ),
              ),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: _isAnalyzing ? null : _pickImage,
                    icon: const Icon(Icons.upload_file),
                    label: const Text('Upload Image'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.pink,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _isAnalyzing ? null : _analyzeImage,
                    icon: const Icon(Icons.analytics),
                    label: const Text('Analyze'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.pink,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
