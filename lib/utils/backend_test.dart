import 'dart:developer' as developer;
import '../services/api_service.dart';

class BackendTest {
  /// Test komprehensif koneksi backend dan model
  static Future<Map<String, dynamic>> runFullTest() async {
    Map<String, dynamic> results = {
      'connection': false,
      'health': null,
      'model_info': null,
      'diseases': false,
      'errors': [],
      'recommendations': []
    };

    developer.log('Starting backend connection test...', name: 'BackendTest');

    // Test 1: Basic Connection
    try {
      bool connected = await ApiService.testConnection();
      results['connection'] = connected;
      
      if (!connected) {
        results['errors'].add('Backend tidak dapat dijangkau');
        results['recommendations'].add('Pastikan backend berjalan di http://localhost:8000');
        return results;
      }
      
      developer.log('✓ Backend connection successful', name: 'BackendTest');
    } catch (e) {
      results['errors'].add('Connection failed: ${e.toString()}');
      return results;
    }

    // Test 2: Health Check
    try {
      Map<String, dynamic> health = await ApiService.healthCheck();
      results['health'] = health;
      
      if (health['model_status'] == 'loaded') {
        developer.log('✓ Model loaded successfully', name: 'BackendTest');
      } else {
        results['errors'].add('Model tidak ter-load: ${health['model_status']}');
        results['recommendations'].add('Periksa file model_cabai.tflite di backend/assets/');
      }
    } catch (e) {
      results['errors'].add('Health check failed: ${e.toString()}');
    }

    // Test 3: Model Info
    try {
      Map<String, dynamic> modelInfo = await ApiService.getModelInfo();
      results['model_info'] = modelInfo;
      developer.log('✓ Model info retrieved', name: 'BackendTest');
    } catch (e) {
      results['errors'].add('Model info failed: ${e.toString()}');
    }

    // Test 4: Diseases Database
    try {
      Map<String, dynamic> diseases = await ApiService.getAllDiseases();
      results['diseases'] = diseases['diseases']?.isNotEmpty ?? false;
      
      if (results['diseases']) {
        developer.log('✓ Diseases database accessible', name: 'BackendTest');
      } else {
        results['errors'].add('Diseases database kosong atau tidak dapat diakses');
      }
    } catch (e) {
      results['errors'].add('Diseases test failed: ${e.toString()}');
    }

    return results;
  }

  /// Test sederhana untuk status backend
  static Future<String> getQuickStatus() async {
    try {
      bool connected = await ApiService.testConnection();
      if (!connected) return 'Disconnected';
      
      String status = await ApiService.getBackendStatus();
      return status;
    } catch (e) {
      return 'Error: ${e.toString()}';
    }
  }

  /// Generate laporan test yang mudah dibaca
  static String generateReport(Map<String, dynamic> results) {
    StringBuffer report = StringBuffer();
    report.writeln('=== BACKEND CONNECTION TEST REPORT ===\n');
    
    // Connection Status
    report.writeln('🔗 Connection: ${results['connection'] ? '✅ Connected' : '❌ Failed'}');
    
    // Health Status
    if (results['health'] != null) {
      var health = results['health'];
      report.writeln('🏥 Health: ${health['status'] ?? 'Unknown'}');
      report.writeln('🤖 Model: ${health['model_status'] ?? 'Unknown'}');
      report.writeln('📊 Labels: ${health['labels_count'] ?? 0} classes');
    }
    
    // Model Info
    if (results['model_info'] != null) {
      var model = results['model_info'];
      report.writeln('📋 Model Info: Available');
      if (model['input_shape'] != null) {
        report.writeln('   Input: ${model['input_shape']}');
      }
    }
    
    // Diseases
    report.writeln('💊 Diseases DB: ${results['diseases'] ? '✅ Available' : '❌ Failed'}');
    
    // Errors
    if (results['errors'].isNotEmpty) {
      report.writeln('\n❌ ERRORS:');
      for (String error in results['errors']) {
        report.writeln('   • $error');
      }
    }
    
    // Recommendations
    if (results['recommendations'].isNotEmpty) {
      report.writeln('\n💡 RECOMMENDATIONS:');
      for (String rec in results['recommendations']) {
        report.writeln('   • $rec');
      }
    }
    
    return report.toString();
  }

  /// Test klasifikasi dengan gambar dummy (untuk test lengkap)
  static Future<bool> testClassification() async {
    // Implementasi test klasifikasi bisa ditambahkan nanti
    // Memerlukan sample image untuk test
    return false;
  }
}
