import 'dart:io';
import 'dart:typed_data';
import 'dart:developer' as developer;
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;
import '../services/api_service.dart';
import 'error_handler.dart';

class TFLiteHelper {
  bool _isLoaded = false;
  bool _offlineMode = false;
  Interpreter? _interpreter;
  Interpreter? _binaryInterpreter; // Model1 for leaf detection
  List<String> _labels = [];
  List<String> _binaryLabels = []; // Labels for Model1
  final bool _useBackend = true; // Flag to use backend or local model

  Future<void> loadModel() async {
    if (_useBackend) {
      // Test backend connection first
      try {
        final isConnected = await ApiService.testConnection();
        if (isConnected) {
          _isLoaded = true;
          _offlineMode = false;
          developer.log('Backend API connected successfully', name: 'TFLiteHelper');
          return;
        }
      } catch (e) {
        developer.log('Backend connection failed: $e', name: 'TFLiteHelper');
      }
    }
    
    // Load local TensorFlow Lite models for offline mode
    try {
      developer.log('Loading local TensorFlow Lite models...', name: 'TFLiteHelper');
      
      // Load Model1 (binary classifier: leaf vs non-leaf)
      try {
        _binaryInterpreter = await Interpreter.fromAsset('assets/model1_binary.tflite');
        final binaryLabelsData = await rootBundle.loadString('assets/model1_labels.txt');
        _binaryLabels = binaryLabelsData.split('\n').where((label) => label.isNotEmpty).toList();
        developer.log('Model1 (binary) loaded with ${_binaryLabels.length} classes', name: 'TFLiteHelper');
      } catch (e) {
        developer.log('Failed to load Model1 (binary): $e', name: 'TFLiteHelper');
        _binaryInterpreter = null;
        _binaryLabels = ['Not Leaf', 'Leaf'];
      }
      
      // Load Model2 (chili disease classifier)
      _interpreter = await Interpreter.fromAsset('assets/model_cabai.tflite');
      
      // Load labels
      final labelsData = await rootBundle.loadString('assets/labels.txt');
      _labels = labelsData.split('\n').where((label) => label.isNotEmpty).toList();
      
      _isLoaded = true;
      _offlineMode = true;
      developer.log('TensorFlow Lite models loaded successfully. Model1: ${_binaryLabels.length} classes, Model2: ${_labels.length} classes', name: 'TFLiteHelper');
      
    } catch (e) {
      developer.log('Failed to load TensorFlow Lite model: $e', name: 'TFLiteHelper');
      // Fallback to mock predictions
      _isLoaded = true;
      _offlineMode = true;
      _interpreter = null;
      _labels = ['Curl Leaf', 'Healthy Leaf', 'Spot Leaf', 'Yellowish Leaf'];
      developer.log('Using mock predictions as fallback', name: 'TFLiteHelper');
    }
  }

  Future<String> predict(File imageFile) async {
    if (!_isLoaded) {
      throw ModelException('Model not available. Please check your connection and try again.');
    }

    if (_offlineMode) {
      // Use two-stage TensorFlow Lite classification
      return await _predictTwoStage(imageFile);
    }

    if (_useBackend) {
      try {
        final result = await ApiService.classifyImage(imageFile);
        
        if (result['success'] == true) {
          return result['class'] ?? 'Unknown';
        } else {
          throw ModelException('Classification failed');
        }
      } catch (e) {
        // Fallback to offline mode if backend fails
        developer.log('Backend prediction failed, using offline mode: $e', name: 'TFLiteHelper');
        _offlineMode = true;
        return await _predictTwoStage(imageFile);
      }
    } else {
      return await _predictTwoStage(imageFile);
    }
  }

  /// Get detailed prediction result with confidence and disease info
  Future<Map<String, dynamic>> predictDetailed(File imageFile) async {
    if (!_isLoaded) {
      throw ModelException('Backend not available. Please check your connection and try again.');
    }

    if (_useBackend) {
      try {
        final result = await ApiService.classifyImage(imageFile);
        
        if (result['success'] == true) {
          return {
            'class': result['class'],
            'confidence': result['confidence'],
            'disease_info': result['disease_info'],
            'all_scores': result['prediction']['all_scores'],
          };
        } else {
          throw ModelException('Classification failed');
        }
      } catch (e) {
        if (e is AppException) rethrow;
        developer.log('Backend detailed prediction failed: $e', name: 'TFLiteHelper');
        throw ErrorHandler.handleModelError(e);
      }
    } else {
      // Use local two-stage prediction
      return await _predictTwoStageDetailed(imageFile);
    }
  }

  /// Check if backend is available
  Future<bool> isBackendAvailable() async {
    return await ApiService.testConnection();
  }

  /// Get backend status
  Future<String> getBackendStatus() async {
    return await ApiService.getBackendStatus();
  }

  /// Get model information
  Future<Map<String, dynamic>> getModelInfo() async {
    if (_useBackend) {
      return await ApiService.getModelInfo();
    } else {
      return {'status': 'local model not implemented'};
    }
  }

  /// Predict using TensorFlow Lite model
  Future<String> _predictWithTFLite(File imageFile) async {
    if (_interpreter == null) {
      throw ModelException('TensorFlow Lite model not loaded');
    }

    try {
      // Load and preprocess image
      final imageBytes = await imageFile.readAsBytes();
      final image = img.decodeImage(imageBytes);
      if (image == null) {
        throw ModelException('Failed to decode image');
      }

      // Resize to 224x224
      final resized = img.copyResize(image, width: 224, height: 224);
      
      // Convert to RGB and normalize
      final input = Float32List(1 * 224 * 224 * 3);
      int pixelIndex = 0;
      
      for (int y = 0; y < 224; y++) {
        for (int x = 0; x < 224; x++) {
          final pixel = resized.getPixel(x, y);
          input[pixelIndex++] = img.getRed(pixel) / 255.0;
          input[pixelIndex++] = img.getGreen(pixel) / 255.0;
          input[pixelIndex++] = img.getBlue(pixel) / 255.0;
        }
      }

      // Reshape input
      final inputTensor = input.reshape([1, 224, 224, 3]);
      
      // Prepare output
      final output = Float32List(1 * _labels.length).reshape([1, _labels.length]);
      
      // Run inference
      _interpreter!.run(inputTensor, output);
      
      // Get prediction
      final predictions = output[0] as List<double>;
      double maxScore = predictions[0];
      int maxIndex = 0;
      
      for (int i = 1; i < predictions.length; i++) {
        if (predictions[i] > maxScore) {
          maxScore = predictions[i];
          maxIndex = i;
        }
      }
      
      final predictedClass = _labels[maxIndex];
      developer.log('TFLite prediction: $predictedClass (confidence: ${(maxScore * 100).toStringAsFixed(1)}%)', name: 'TFLiteHelper');
      
      return predictedClass;
      
    } catch (e) {
      developer.log('TFLite prediction failed: $e', name: 'TFLiteHelper');
      // Fallback to mock prediction
      return _generateOfflinePrediction(imageFile);
    }
  }

  /// Two-stage prediction: Model1 (leaf detection) → Model2 (disease classification)
  Future<String> _predictTwoStage(File imageFile) async {
    try {
      // Stage 1: Check if image contains a leaf
      final isLeaf = await _predictBinary(imageFile);
      
      if (!isLeaf) {
        developer.log('Image classified as "Not Leaf" - stopping classification', name: 'TFLiteHelper');
        return 'Not Leaf';
      }
      
      developer.log('Image classified as "Leaf" - proceeding to disease classification', name: 'TFLiteHelper');
      
      // Stage 2: Classify chili disease
      if (_interpreter != null) {
        return await _predictWithTFLite(imageFile);
      } else {
        return _generateOfflinePrediction(imageFile);
      }
      
    } catch (e) {
      developer.log('Two-stage prediction failed: $e', name: 'TFLiteHelper');
      return _generateOfflinePrediction(imageFile);
    }
  }

  /// Two-stage detailed prediction with confidence scores
  Future<Map<String, dynamic>> _predictTwoStageDetailed(File imageFile) async {
    try {
      // Stage 1: Check if image contains a leaf
      final binaryResult = await _predictBinaryDetailed(imageFile);
      
      if (binaryResult['class'] == 'Not Leaf') {
        developer.log('Image classified as "Not Leaf" - stopping classification', name: 'TFLiteHelper');
        return {
          'class': 'Not Leaf',
          'confidence': binaryResult['confidence'],
          'disease_info': {
            'name': 'Not Leaf',
            'description': 'Gambar yang diupload bukan daun cabai. Silakan upload gambar daun cabai untuk analisis penyakit.',
            'severity': 'info',
            'color': '#6c757d'
          },
          'all_scores': binaryResult['all_scores'],
          'stage': 1
        };
      }
      
      developer.log('Image classified as "Leaf" - proceeding to disease classification', name: 'TFLiteHelper');
      
      // Stage 2: Classify chili disease
      final diseaseResult = await _predictWithTFLiteDetailed(imageFile);
      diseaseResult['stage'] = 2;
      diseaseResult['binary_confidence'] = binaryResult['confidence'];
      
      return diseaseResult;
      
    } catch (e) {
      developer.log('Two-stage detailed prediction failed: $e', name: 'TFLiteHelper');
      return {
        'class': 'Unknown',
        'confidence': 0.0,
        'disease_info': {
          'name': 'Error',
          'description': 'Terjadi kesalahan dalam klasifikasi. Silakan coba lagi.',
          'severity': 'error',
          'color': '#dc3545'
        },
        'all_scores': {},
        'stage': 0
      };
    }
  }

  /// Predict using binary classifier (Model1)
  Future<bool> _predictBinary(File imageFile) async {
    if (_binaryInterpreter == null) {
      // Fallback: use simple heuristic when binary model not available
      developer.log('Binary model not available, using fallback detection', name: 'TFLiteHelper');
      return _simpleBinaryFallback(imageFile);
    }

    try {
      // Load and preprocess image
      final imageBytes = await imageFile.readAsBytes();
      final image = img.decodeImage(imageBytes);
      if (image == null) {
        throw ModelException('Failed to decode image');
      }

      // Resize to 224x224
      final resized = img.copyResize(image, width: 224, height: 224);
      
      // Convert to RGB and normalize
      final input = Float32List(1 * 224 * 224 * 3);
      int pixelIndex = 0;
      
      for (int y = 0; y < 224; y++) {
        for (int x = 0; x < 224; x++) {
          final pixel = resized.getPixel(x, y);
          input[pixelIndex++] = img.getRed(pixel) / 255.0;
          input[pixelIndex++] = img.getGreen(pixel) / 255.0;
          input[pixelIndex++] = img.getBlue(pixel) / 255.0;
        }
      }

      // Reshape input
      final inputTensor = input.reshape([1, 224, 224, 3]);
      
      // Prepare output
      final output = Float32List(1 * _binaryLabels.length).reshape([1, _binaryLabels.length]);
      
      // Run inference
      _binaryInterpreter!.run(inputTensor, output);
      
      // Get prediction
      final predictions = output[0] as List<double>;
      double maxScore = predictions[0];
      int maxIndex = 0;
      
      for (int i = 1; i < predictions.length; i++) {
        if (predictions[i] > maxScore) {
          maxScore = predictions[i];
          maxIndex = i;
        }
      }
      
      final predictedClass = _binaryLabels[maxIndex];
      final isLeaf = predictedClass == 'Leaf';
      
      developer.log('Binary prediction: $predictedClass (confidence: ${(maxScore * 100).toStringAsFixed(1)}%)', name: 'TFLiteHelper');
      
      return isLeaf;
      
    } catch (e) {
      developer.log('Binary prediction failed: $e', name: 'TFLiteHelper');
      // Fallback: assume it's a leaf
      return true;
    }
  }

  /// Predict using binary classifier with detailed results
  Future<Map<String, dynamic>> _predictBinaryDetailed(File imageFile) async {
    if (_binaryInterpreter == null) {
      // Fallback: use simple heuristic when binary model not available
      developer.log('Binary model not available, using fallback detection', name: 'TFLiteHelper');
      final isLeaf = await _simpleBinaryFallback(imageFile);
      final confidence = isLeaf ? 0.7 : 0.8; // Lower confidence for fallback
      return {
        'class': isLeaf ? 'Leaf' : 'Not Leaf',
        'confidence': confidence,
        'all_scores': {
          'Not Leaf': isLeaf ? (1.0 - confidence) : confidence,
          'Leaf': isLeaf ? confidence : (1.0 - confidence)
        }
      };
    }

    try {
      // Load and preprocess image
      final imageBytes = await imageFile.readAsBytes();
      final image = img.decodeImage(imageBytes);
      if (image == null) {
        throw ModelException('Failed to decode image');
      }

      // Resize to 224x224
      final resized = img.copyResize(image, width: 224, height: 224);
      
      // Convert to RGB and normalize
      final input = Float32List(1 * 224 * 224 * 3);
      int pixelIndex = 0;
      
      for (int y = 0; y < 224; y++) {
        for (int x = 0; x < 224; x++) {
          final pixel = resized.getPixel(x, y);
          input[pixelIndex++] = img.getRed(pixel) / 255.0;
          input[pixelIndex++] = img.getGreen(pixel) / 255.0;
          input[pixelIndex++] = img.getBlue(pixel) / 255.0;
        }
      }

      // Reshape input
      final inputTensor = input.reshape([1, 224, 224, 3]);
      
      // Prepare output
      final output = Float32List(1 * _binaryLabels.length).reshape([1, _binaryLabels.length]);
      
      // Run inference
      _binaryInterpreter!.run(inputTensor, output);
      
      // Get prediction
      final predictions = output[0] as List<double>;
      double maxScore = predictions[0];
      int maxIndex = 0;
      
      for (int i = 1; i < predictions.length; i++) {
        if (predictions[i] > maxScore) {
          maxScore = predictions[i];
          maxIndex = i;
        }
      }
      
      final predictedClass = _binaryLabels[maxIndex];
      
      // Create all scores map
      final allScores = <String, double>{};
      for (int i = 0; i < _binaryLabels.length; i++) {
        allScores[_binaryLabels[i]] = predictions[i];
      }
      
      developer.log('Binary detailed prediction: $predictedClass (confidence: ${(maxScore * 100).toStringAsFixed(1)}%)', name: 'TFLiteHelper');
      
      return {
        'class': predictedClass,
        'confidence': maxScore,
        'all_scores': allScores
      };
      
    } catch (e) {
      developer.log('Binary detailed prediction failed: $e', name: 'TFLiteHelper');
      // Fallback: assume it's a leaf
      return {
        'class': 'Leaf',
        'confidence': 0.8,
        'all_scores': {'Not Leaf': 0.2, 'Leaf': 0.8}
      };
    }
  }

  /// Predict using TensorFlow Lite model with detailed results
  Future<Map<String, dynamic>> _predictWithTFLiteDetailed(File imageFile) async {
    if (_interpreter == null) {
      throw ModelException('TensorFlow Lite model not loaded');
    }

    try {
      // Load and preprocess image
      final imageBytes = await imageFile.readAsBytes();
      final image = img.decodeImage(imageBytes);
      if (image == null) {
        throw ModelException('Failed to decode image');
      }

      // Resize to 224x224
      final resized = img.copyResize(image, width: 224, height: 224);
      
      // Convert to RGB and normalize
      final input = Float32List(1 * 224 * 224 * 3);
      int pixelIndex = 0;
      
      for (int y = 0; y < 224; y++) {
        for (int x = 0; x < 224; x++) {
          final pixel = resized.getPixel(x, y);
          input[pixelIndex++] = img.getRed(pixel) / 255.0;
          input[pixelIndex++] = img.getGreen(pixel) / 255.0;
          input[pixelIndex++] = img.getBlue(pixel) / 255.0;
        }
      }

      // Reshape input
      final inputTensor = input.reshape([1, 224, 224, 3]);
      
      // Prepare output
      final output = Float32List(1 * _labels.length).reshape([1, _labels.length]);
      
      // Run inference
      _interpreter!.run(inputTensor, output);
      
      // Get prediction
      final predictions = output[0] as List<double>;
      double maxScore = predictions[0];
      int maxIndex = 0;
      
      for (int i = 1; i < predictions.length; i++) {
        if (predictions[i] > maxScore) {
          maxScore = predictions[i];
          maxIndex = i;
        }
      }
      
      final predictedClass = _labels[maxIndex];
      
      // Create all scores map
      final allScores = <String, double>{};
      for (int i = 0; i < _labels.length; i++) {
        allScores[_labels[i]] = predictions[i];
      }
      
      // Mock disease info (in real app, this would come from a database)
      final diseaseInfo = _getMockDiseaseInfo(predictedClass);
      
      developer.log('TFLite detailed prediction: $predictedClass (confidence: ${(maxScore * 100).toStringAsFixed(1)}%)', name: 'TFLiteHelper');
      
      return {
        'class': predictedClass,
        'confidence': maxScore,
        'disease_info': diseaseInfo,
        'all_scores': allScores
      };
      
    } catch (e) {
      developer.log('TFLite detailed prediction failed: $e', name: 'TFLiteHelper');
      throw ModelException('TensorFlow Lite prediction failed: $e');
    }
  }

  /// Get mock disease information
  Map<String, dynamic> _getMockDiseaseInfo(String className) {
    final diseaseInfoMap = {
      'Healthy Leaf': {
        'name': 'Daun Sehat',
        'description': 'Daun cabai dalam kondisi sehat, tidak terdeteksi adanya penyakit.',
        'severity': 'success',
        'color': '#28a745'
      },
      'Spot Leaf': {
        'name': 'Daun Bercak',
        'description': 'Daun cabai terinfeksi penyakit bercak. Segera lakukan perawatan.',
        'severity': 'warning',
        'color': '#ffc107'
      },
      'Curl Leaf': {
        'name': 'Daun Keriting',
        'description': 'Daun cabai mengalami keriting, kemungkinan karena virus atau hama.',
        'severity': 'danger',
        'color': '#dc3545'
      },
      'Yellowish Leaf': {
        'name': 'Daun Menguning',
        'description': 'Daun cabai menguning, kemungkinan kekurangan nutrisi atau penyakit.',
        'severity': 'warning',
        'color': '#fd7e14'
      }
    };
    
    return diseaseInfoMap[className] ?? {
      'name': 'Tidak Dikenal',
      'description': 'Kondisi daun tidak dapat diidentifikasi.',
      'severity': 'secondary',
      'color': '#6c757d'
    };
  }

  /// Simple fallback binary classification when Model1 is not available
  Future<bool> _simpleBinaryFallback(File imageFile) async {
    try {
      // Load and analyze image properties
      final imageBytes = await imageFile.readAsBytes();
      final image = img.decodeImage(imageBytes);
      if (image == null) {
        developer.log('Failed to decode image for fallback analysis', name: 'TFLiteHelper');
        return false; // If can't decode, probably not a leaf
      }

      // Simple heuristic: check if image has green-dominant colors
      // This is a very basic check - real Model1 would be much better
      int greenPixels = 0;
      int totalPixels = 0;
      
      // Sample every 10th pixel to avoid performance issues
      for (int y = 0; y < image.height; y += 10) {
        for (int x = 0; x < image.width; x += 10) {
          final pixel = image.getPixel(x, y);
          final red = img.getRed(pixel);
          final green = img.getGreen(pixel);
          final blue = img.getBlue(pixel);
          
          // Check if pixel is more green than red/blue (simple leaf detection)
          if (green > red && green > blue && green > 50) {
            greenPixels++;
          }
          totalPixels++;
        }
      }
      
      final greenRatio = greenPixels / totalPixels;
      final isLeaf = greenRatio > 0.15; // At least 15% green-dominant pixels
      
      developer.log('Fallback binary analysis: ${(greenRatio * 100).toStringAsFixed(1)}% green pixels, isLeaf: $isLeaf', name: 'TFLiteHelper');
      
      return isLeaf;
      
    } catch (e) {
      developer.log('Fallback binary analysis failed: $e', name: 'TFLiteHelper');
      return false; // If analysis fails, assume not a leaf to be safe
    }
  }

  void close() {
    _interpreter?.close();
    _binaryInterpreter?.close();
    _isLoaded = false;
  }

  /// Generate offline prediction using simple mock logic
  String _generateOfflinePrediction(File imageFile) {
    // Simple offline prediction based on file size for consistent results
    final diseases = [
      'Healthy Leaf',
      'Spot Leaf', 
      'Curl Leaf',
      'Yellowish Leaf'
    ];
    
    // Use file size as seed for consistent results for same image
    final fileSize = imageFile.lengthSync();
    final seedIndex = fileSize % diseases.length;
    
    developer.log('Offline prediction for file size: $fileSize, result: ${diseases[seedIndex]}', name: 'TFLiteHelper');
    return diseases[seedIndex];
  }



  bool get isLoaded => _isLoaded;
  bool get isOfflineMode => _offlineMode;
}
