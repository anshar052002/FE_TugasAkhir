import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/api_service.dart';
import '../utils/error_handler.dart';
import '../utils/loading_dialog.dart';
import '../utils/tflite_helper.dart';
import 'result_page.dart';
import 'help_page.dart';
import 'settings_page.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  final TFLiteHelper _tfliteHelper = TFLiteHelper();
  bool _modelInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeModel();
  }

  Future<void> _initializeModel() async {
    try {
      await _tfliteHelper.loadModel();
      if (mounted) {
        setState(() {
          _modelInitialized = true;
        });
      }
    } catch (e) {
      // Model initialization failed, but app can still work with backend
      if (mounted) {
        setState(() {
          _modelInitialized = false;
        });
      }
    }
  }

  Future<void> _pickImage(BuildContext context, ImageSource source) async {
    // Request permissions first
    bool hasPermission = await _requestPermissions(source);
    if (!hasPermission) {
      if (mounted) {
        ErrorHandler.showErrorSnackBar(
          context, 
          ValidationException('Izin kamera/galeri diperlukan untuk mengambil foto')
        );
      }
      return;
    }

    final picker = ImagePicker();
    try {
      final pickedFile = await picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      
      if (pickedFile != null) {
        if (!mounted) return;
        
        // Show loading dialog
        LoadingDialog.show(context, message: 'Menganalisis gambar...');
        
        try {
          String classificationResult;
          Map<String, dynamic>? detailedResult;
          
          if (_modelInitialized && _tfliteHelper.isLoaded) {
            // Use TFLiteHelper for detailed classification (supports two-stage workflow)
            try {
              detailedResult = await _tfliteHelper.predictDetailed(File(pickedFile.path));
              classificationResult = detailedResult['class'] ?? 'Unknown';
            } catch (e) {
              // Fallback to simple prediction if detailed prediction fails
              classificationResult = await _tfliteHelper.predict(File(pickedFile.path));
            }
          } else {
            // Fallback to direct API call
            final result = await ApiService.classifyImage(File(pickedFile.path));
            if (result['success'] == true && result['class'] != null) {
              classificationResult = result['class'];
              // Extract detailed result from API response
              detailedResult = {
                'class': result['class'],
                'confidence': result['confidence'],
                'all_scores': result['prediction']?['all_scores'],
                'stage': result['prediction']?['stage'],
                'binary_confidence': result['prediction']?['binary_confidence'],
                'disease_info': result['disease_info'],
              };
            } else {
              throw ApiException('Klasifikasi gagal. Silakan coba lagi.');
            }
          }
          
          // Hide loading dialog
          if (mounted) {
            LoadingDialog.hide(context);
          }
          
          // Navigate to result page with the classification result and detailed info
          if (!mounted) return;
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ResultPage(
                image: File(pickedFile.path), 
                result: classificationResult,
                detailedResult: detailedResult,
              ),
            ),
          );
        } catch (e) {
          // Hide loading dialog
          if (mounted) {
            LoadingDialog.hide(context);
          }
          
          // Show error dialog with retry option
          if (mounted) {
            String errorMessage = 'Terjadi kesalahan saat memproses gambar.';
            if (e is AppException) {
              errorMessage = e.message;
            } else if (!_modelInitialized) {
              errorMessage = 'Model tidak tersedia. Pastikan backend berjalan atau file model tersedia.';
            }
            
            ErrorHandler.showErrorDialog(
              context, 
              e is AppException ? e : ModelException(errorMessage),
              onRetry: () => _pickImage(context, source),
            );
          }
        }
      }
    } on PlatformException catch (e) {
      if (mounted) {
        String errorMessage = 'Gagal mengambil gambar';
        if (e.code == 'camera_access_denied') {
          errorMessage = 'Akses kamera ditolak. Silakan aktifkan di pengaturan.';
        } else if (e.code == 'photo_access_denied') {
          errorMessage = 'Akses galeri ditolak. Silakan aktifkan di pengaturan.';
        }
        ErrorHandler.showErrorSnackBar(context, ValidationException(errorMessage));
      }
    } catch (e) {
      if (mounted) {
        ErrorHandler.showErrorSnackBar(
          context, 
          FileException('Terjadi kesalahan saat mengambil gambar: ${e.toString()}')
        );
      }
    }
  }

  Future<bool> _requestPermissions(ImageSource source) async {
    if (source == ImageSource.camera) {
      final cameraStatus = await Permission.camera.request();
      return cameraStatus.isGranted;
    } else {
      // For gallery access - simplified approach
      if (Platform.isAndroid) {
        // Try photos permission first (for newer Android)
        var photosStatus = await Permission.photos.request();
        if (photosStatus.isGranted) return true;
        
        // Fallback to storage permission (for older Android)
        var storageStatus = await Permission.storage.request();
        return storageStatus.isGranted;
      } else {
        // iOS
        final photosStatus = await Permission.photos.request();
        return photosStatus.isGranted;
      }
    }
  }

  @override
  void dispose() {
    _tfliteHelper.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F5E8),
      appBar: AppBar(
        title: const Text('ChiliLeaf'),
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HelpPage()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsPage()),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              // Logo
              Container(
                width: 140,
                height: 140,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 15,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.eco,
                  size: 70,
                  color: Color(0xFF4CAF50),
                ),
              ),
              const SizedBox(height: 40),
              // App Title
              const Text(
                'ChiliLeaf',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4CAF50),
                ),
              ),
              const SizedBox(height: 16),
              // Subtitle
              const Text(
                'Klasifikasi Penyakit Daun Cabai',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 20),
              // Description
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: const Text(
                  'Gunakan AI untuk mendeteksi penyakit pada daun cabai Anda dengan akurat dan cepat',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Color.fromRGBO(158, 158, 158, 1),
                    height: 1.6,
                  ),
                ),
              ),
              const SizedBox(height: 50),
              // Tombol Ambil Gambar Kamera dan Pilih dari Galeri
              Column(
                children: [
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.8,
                    height: 60,
                    child: ElevatedButton.icon(
                      onPressed: () => _pickImage(context, ImageSource.camera),
                      icon: const Icon(Icons.camera_alt, color: Colors.white, size: 24),
                      label: const Text(
                        'Ambil Gambar Kamera',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4CAF50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        elevation: 6,
                        shadowColor: Colors.black.withAlpha((0.15 * 255).toInt()),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.8,
                    height: 60,
                    child: OutlinedButton.icon(
                      onPressed: () => _pickImage(context, ImageSource.gallery),
                      icon: const Icon(Icons.photo_library, color: Color(0xFF4CAF50), size: 24),
                      label: const Text(
                        'Pilih dari Galeri',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Color(0xFF4CAF50)),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF4CAF50), width: 2.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
