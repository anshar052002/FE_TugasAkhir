import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'dart:developer' as developer;
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../utils/error_handler.dart';

class ApiService {
  // PILIHAN 1: Untuk Android Emulator
  static const String baseUrl = 'http://10.0.2.2:8000';
  
  // PILIHAN 2: Untuk Physical Device - ganti dengan IP komputer Anda
  // Cari IP dengan: ipconfig | findstr "IPv4" di Command Prompt
  // static const String baseUrl = 'http://192.168.1.100:8000';  // Contoh IP
  
  // PILIHAN 3: Untuk localhost testing
  // static const String baseUrl = 'http://localhost:8000';
  
  // PILIHAN 4: Untuk mode offline (akan otomatis gunakan TensorFlow Lite)
  // static const String baseUrl = 'http://OFFLINE_MODE:8000';
  
  static const Duration timeout = Duration(seconds: 15); // Increased timeout

  /// Health check to verify backend connection
  static Future<Map<String, dynamic>> healthCheck() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/health'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(timeout);

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw ErrorHandler.handleApiError('Health check failed', response.statusCode);
      }
    } on TimeoutException {
      throw NetworkException('Connection timeout. Backend server mungkin tidak berjalan di $baseUrl');
    } on SocketException {
      throw NetworkException('Tidak dapat terhubung ke server. Pastikan backend berjalan di $baseUrl');
    } catch (e) {
      if (e is AppException) rethrow;
      throw NetworkException('Failed to connect to backend: ${e.toString()}');
    }
  }

  /// Classify disease from image file
  static Future<Map<String, dynamic>> classifyImage(File imageFile) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/classify'),
      );

      // Read file bytes and add with explicit content type
      final bytes = await imageFile.readAsBytes();
      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: 'image.jpg',
          contentType: MediaType('image', 'jpeg'),
        ),
      );

      // Send request
      var streamedResponse = await request.send().timeout(timeout);
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        
        // Backend returns: { success: true, prediction: {...}, disease_info: {...}, confidence: ..., class: ... }
        // Normalize to match Flutter app expectations
        return {
          'success': result['success'] ?? true,
          'prediction': {
            'class': result['class'] ?? result['prediction']?['class'],
            'confidence': result['confidence'] ?? result['prediction']?['confidence'],
            'disease_name': result['class'] ?? result['prediction']?['class'],
            'all_scores': result['prediction']?['all_scores'] ?? {}
          },
          'disease_info': result['disease_info'] ?? {},
          'top_predictions': _convertToTopPredictions(result['prediction']?['all_scores'] ?? {})
        };
      } else {
        final error = json.decode(response.body);
        throw ErrorHandler.handleApiError(
          error['detail'] ?? 'Classification failed', 
          response.statusCode
        );
      }
    } catch (e) {
      if (e is AppException) rethrow;
      throw ErrorHandler.handleFileError(e);
    }
  }

  /// Convert all_scores to top_predictions format
  static List<Map<String, dynamic>> _convertToTopPredictions(Map<String, dynamic> allScores) {
    if (allScores.isEmpty) return [];
    
    // Convert to list and sort by confidence
    List<MapEntry<String, dynamic>> entries = allScores.entries.toList();
    entries.sort((a, b) => (b.value as double).compareTo(a.value as double));
    
    // Take top 3
    return entries.take(3).map((entry) => {
      'class': entry.key,
      'confidence': entry.value
    }).toList();
  }

  /// Get all diseases information
  static Future<Map<String, dynamic>> getAllDiseases() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/diseases'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(timeout);

      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        
        // Backend returns disease data directly, convert to expected format
        List<Map<String, dynamic>> diseases = [];
        if (result is Map<String, dynamic>) {
          result.forEach((key, value) {
            if (value is Map<String, dynamic>) {
              diseases.add({
                'name': key,
                'indonesian_name': value['title'] ?? key,
                'description': value['description'] ?? '',
                'symptoms': value['symptoms']?.split('\n') ?? [],
                'treatment': value['treatment']?.split('\n') ?? [],
                'prevention': [], // Not provided in backend
                'severity': value['severity'] ?? 'Unknown',
                'color': value['color'] ?? 'grey'
              });
            }
          });
        }
        
        return {'diseases': diseases};
      } else {
        throw ErrorHandler.handleApiError('Failed to get diseases', response.statusCode);
      }
    } catch (e) {
      if (e is AppException) rethrow;
      throw NetworkException('Failed to fetch diseases: ${e.toString()}');
    }
  }

  /// Get specific disease information
  static Future<Map<String, dynamic>> getDiseaseInfo(String diseaseName) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/diseases/${Uri.encodeComponent(diseaseName)}'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(timeout);

      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        
        // Backend returns disease info directly
        return {
          'disease': {
            'name': diseaseName,
            'indonesian_name': result['title'] ?? diseaseName,
            'description': result['description'] ?? '',
            'symptoms': result['symptoms']?.split('\n') ?? [],
            'treatment': result['treatment']?.split('\n') ?? [],
            'prevention': [], // Not provided in backend
            'severity': result['severity'] ?? 'Unknown',
            'color': result['color'] ?? 'grey',
            'causes': result['causes'] ?? ''
          },
          'success': true
        };
      } else if (response.statusCode == 404) {
        throw ApiException('Disease not found', statusCode: 404);
      } else {
        throw ErrorHandler.handleApiError('Failed to get disease info', response.statusCode);
      }
    } catch (e) {
      if (e is AppException) rethrow;
      throw NetworkException('Failed to fetch disease info: ${e.toString()}');
    }
  }

  /// Get model information
  static Future<Map<String, dynamic>> getModelInfo() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/model/info'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(timeout);

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw ErrorHandler.handleApiError('Failed to get model info', response.statusCode);
      }
    } catch (e) {
      if (e is AppException) rethrow;
      throw NetworkException('Failed to fetch model info: ${e.toString()}');
    }
  }

  /// Test backend connection with better error handling
  static Future<bool> testConnection() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/health'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 5));

      return response.statusCode == 200;
    } catch (e) {
      developer.log('Backend connection test failed: $e', name: 'ApiService');
      return false;
    }
  }

  /// Get backend status with detailed error information
  static Future<String> getBackendStatus() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/health'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final health = json.decode(response.body);
        if (health['status'] == 'healthy') {
          return 'Connected';
        } else {
          return 'Backend Error';
        }
      } else {
        return 'Server Error (${response.statusCode})';
      }
    } on TimeoutException {
      return 'Timeout - Server tidak merespons';
    } on SocketException {
      return 'Disconnected - Server tidak berjalan';
    } catch (e) {
      return 'Error - ${e.toString().split(':').first}';
    }
  }
}
