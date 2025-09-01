import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

class ModelService {
  static const int inputSize = 224; // Typical input size for medical image models
  static final ModelService _instance = ModelService._internal();
  Interpreter? _interpreter;
  bool _modelLoaded = false;

  factory ModelService() {
    return _instance;
  }

  ModelService._internal();

  Future<void> loadModel() async {
    try {
      final options = InterpreterOptions();
      
      // Load model from assets
      _interpreter = await Interpreter.fromAsset(
        'assets/model/model.tflite',
        options: options,
      );
      
      _modelLoaded = true;
      debugPrint('Model loaded successfully');
    } catch (e) {
      debugPrint('Error loading model: $e');
    }
  }

  Future<Map<String, dynamic>> analyzeImage(dynamic imageData) async {
    if (!_modelLoaded || _interpreter == null) {
      await loadModel();
      if (!_modelLoaded || _interpreter == null) {
        return {
          'error': 'Model could not be loaded',
          'hasCancer': false,
          'accuracy': 0.0,
          'type': 'Unknown'
        };
      }
    }

    try {
      final processedImage = await _preprocessImage(imageData);
      final result = await _runInference(processedImage);
      return result;
    } catch (e) {
      debugPrint('Error during inference: $e');
      return {
        'error': 'Error during analysis: $e',
        'hasCancer': false,
        'accuracy': 0.0,
        'type': 'Unknown'
      };
    }
  }

  Future<Float32List> _preprocessImage(dynamic imageData) async {
    img.Image? image;
    
    if (kIsWeb && imageData is Uint8List) {
      // For web
      image = img.decodeImage(imageData);
    } else if (imageData is File) {
      // For native platforms
      image = img.decodeImage(await imageData.readAsBytes());
    } else if (imageData is String) {
      // For path as string
      final file = File(imageData);
      image = img.decodeImage(await file.readAsBytes());
    }

    if (image == null) {
      throw Exception('Could not decode image');
    }

    // Resize image to the input size expected by the model
    final resizedImage = img.copyResize(
      image,
      width: inputSize,
      height: inputSize,
    );

    // Convert to Float32List and normalize
    final Float32List result = Float32List(1 * inputSize * inputSize * 3);
    int pixelIndex = 0;
    
    for (int y = 0; y < inputSize; y++) {
      for (int x = 0; x < inputSize; x++) {
        final pixel = resizedImage.getPixel(x, y);
        
        // Normalize pixel values to [0, 1]
        result[pixelIndex++] = img.getRed(pixel) / 255.0;
        result[pixelIndex++] = img.getGreen(pixel) / 255.0;
        result[pixelIndex++] = img.getBlue(pixel) / 255.0;
      }
    }

    return result;
  }

  Future<Map<String, dynamic>> _runInference(Float32List imageData) async {
    // Prepare input tensor
    final input = [imageData.reshape([1, inputSize, inputSize, 3])];
    
    // Prepare output tensor
    // Assuming model outputs 3 classes: normal, benign, malignant
    final output = [Float32List(3)];
    
    // Run inference
    _interpreter!.run(input, output);
    
    // Process results
    final resultList = output[0];
    final normalProb = resultList[0];
    final benignProb = resultList[1];
    final malignantProb = resultList[2];
    
    double maxProb = normalProb;
    String resultType = 'Normal';
    
    if (benignProb > maxProb) {
      maxProb = benignProb;
      resultType = 'Benign';
    }
    
    if (malignantProb > maxProb) {
      maxProb = malignantProb;
      resultType = 'Malignant';
    }
    
    final hasCancer = resultType != 'Normal';
    final accuracy = maxProb * 100; // Convert to percentage
    
    return {
      'hasCancer': hasCancer,
      'accuracy': accuracy,
      'type': resultType,
      'details': {
        'normalProbability': normalProb * 100,
        'benignProbability': benignProb * 100,
        'malignantProbability': malignantProb * 100,
      }
    };
  }

  void dispose() {
    if (_interpreter != null) {
      _interpreter!.close();
    }
  }
} 