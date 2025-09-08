import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../utils/tflite_helper.dart';

class AppController extends ChangeNotifier {
  final TFLiteHelper _tfliteHelper = TFLiteHelper();
  
  // State variables
  File? _currentImage;
  String? _currentResult;
  bool _isLoading = false;
  bool _isModelLoaded = false;
  String _errorMessage = '';

  // Getters
  File? get currentImage => _currentImage;
  String? get currentResult => _currentResult;
  bool get isLoading => _isLoading;
  bool get isModelLoaded => _isModelLoaded;
  String get errorMessage => _errorMessage;

  // Initialize model
  Future<void> initializeModel() async {
    try {
      _setLoading(true);
      await _tfliteHelper.loadModel();
      _isModelLoaded = true;
      _errorMessage = '';
    } catch (e) {
      _errorMessage = 'Gagal memuat model: $e';
      _isModelLoaded = false;
    } finally {
      _setLoading(false);
    }
  }

  // Pick image from camera or gallery
  Future<void> pickImage(ImageSource source) async {
    try {
      _setLoading(true);
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: source);
      
      if (pickedFile != null) {
        _currentImage = File(pickedFile.path);
        _currentResult = null; // Reset previous result
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Gagal mengambil gambar: $e';
    } finally {
      _setLoading(false);
    }
  }

  // Predict disease from current image
  Future<void> predictDisease() async {
    if (_currentImage == null || !_isModelLoaded) return;
    
    try {
      _setLoading(true);
      _currentResult = await _tfliteHelper.predict(_currentImage!);
      _errorMessage = '';
    } catch (e) {
      _errorMessage = 'Gagal melakukan prediksi: $e';
      _currentResult = null;
    } finally {
      _setLoading(false);
    }
  }

  // Reset all data
  void reset() {
    _currentImage = null;
    _currentResult = null;
    _errorMessage = '';
    notifyListeners();
  }

  // Private helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  @override
  void dispose() {
    _tfliteHelper.close();
    super.dispose();
  }
}
