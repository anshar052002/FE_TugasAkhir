import 'dart:developer' as developer;
import 'dart:io';
import '../services/api_service.dart';

class ModelTest {
  /// Test complete model calling flow
  static Future<Map<String, dynamic>> testModelFlow(File imageFile) async {
    Map<String, dynamic> results = {
      'image_valid': false,
      'api_call': false,
      'model_response': null,
      'classification_result': null,
      'errors': [],
      'timing': {}
    };

    developer.log('Starting model test flow...', name: 'ModelTest');
    
    // Test 1: Validate image file
    try {
      if (!await imageFile.exists()) {
        results['errors'].add('Image file does not exist');
        return results;
      }
      
      int fileSize = await imageFile.length();
      if (fileSize == 0) {
        results['errors'].add('Image file is empty');
        return results;
      }
      
      results['image_valid'] = true;
      developer.log('✓ Image file valid (${fileSize} bytes)', name: 'ModelTest');
    } catch (e) {
      results['errors'].add('Image validation failed: ${e.toString()}');
      return results;
    }

    // Test 2: API Call to backend
    try {
      DateTime startTime = DateTime.now();
      
      final response = await ApiService.classifyImage(imageFile);
      
      DateTime endTime = DateTime.now();
      results['timing']['api_call_ms'] = endTime.difference(startTime).inMilliseconds;
      
      results['api_call'] = true;
      results['model_response'] = response;
      
      developer.log('✓ API call successful (${results['timing']['api_call_ms']}ms)', name: 'ModelTest');
      
      // Test 3: Validate response structure
      if (response['success'] == true) {
        if (response['class'] != null) {
          results['classification_result'] = {
            'class': response['class'],
            'confidence': response['confidence'] ?? 0.0,
            'prediction': response['prediction'],
            'disease_info': response['disease_info']
          };
          developer.log('✓ Classification successful: ${response['class']}', name: 'ModelTest');
        } else {
          results['errors'].add('Response missing classification class');
        }
      } else {
        results['errors'].add('API response indicates failure');
      }
      
    } catch (e) {
      results['errors'].add('API call failed: ${e.toString()}');
      developer.log('✗ API call failed: $e', name: 'ModelTest');
    }

    return results;
  }

  /// Quick test to check if backend model is responding
  static Future<bool> quickModelTest() async {
    try {
      // Test health endpoint first
      final health = await ApiService.healthCheck();
      if (health['model_status'] != 'loaded') {
        developer.log('Model not loaded in backend', name: 'ModelTest');
        return false;
      }
      
      // Test model info endpoint
      final modelInfo = await ApiService.getModelInfo();
      if (modelInfo.isEmpty) {
        developer.log('Model info not available', name: 'ModelTest');
        return false;
      }
      
      developer.log('✓ Model is ready for classification', name: 'ModelTest');
      return true;
    } catch (e) {
      developer.log('✗ Model test failed: $e', name: 'ModelTest');
      return false;
    }
  }

  /// Generate detailed report of model test
  static String generateModelReport(Map<String, dynamic> results) {
    StringBuffer report = StringBuffer();
    report.writeln('=== MODEL CALLING TEST REPORT ===\n');
    
    // Image validation
    report.writeln('📁 Image File: ${results['image_valid'] ? '✅ Valid' : '❌ Invalid'}');
    
    // API call
    report.writeln('🔗 API Call: ${results['api_call'] ? '✅ Success' : '❌ Failed'}');
    
    if (results['timing']['api_call_ms'] != null) {
      report.writeln('⏱️  Response Time: ${results['timing']['api_call_ms']}ms');
    }
    
    // Model response
    if (results['model_response'] != null) {
      var response = results['model_response'];
      report.writeln('🤖 Model Response: ✅ Received');
      report.writeln('   Success: ${response['success']}');
      
      if (response['class'] != null) {
        report.writeln('   Classification: ${response['class']}');
        report.writeln('   Confidence: ${response['confidence'] ?? 'N/A'}');
      }
    }
    
    // Classification result
    if (results['classification_result'] != null) {
      var result = results['classification_result'];
      report.writeln('🎯 Classification: ✅ Success');
      report.writeln('   Class: ${result['class']}');
      report.writeln('   Confidence: ${result['confidence']}');
    }
    
    // Errors
    if (results['errors'].isNotEmpty) {
      report.writeln('\n❌ ERRORS:');
      for (String error in results['errors']) {
        report.writeln('   • $error');
      }
    }
    
    // Overall status
    bool success = results['image_valid'] && 
                   results['api_call'] && 
                   results['classification_result'] != null;
    
    report.writeln('\n📊 OVERALL: ${success ? '✅ SUCCESS' : '❌ FAILED'}');
    
    return report.toString();
  }

  /// Test specific disease classes
  static Future<Map<String, dynamic>> testDiseaseDatabase() async {
    try {
      final diseases = await ApiService.getAllDiseases();
      
      Map<String, dynamic> results = {
        'database_available': diseases['diseases']?.isNotEmpty ?? false,
        'disease_count': diseases['diseases']?.length ?? 0,
        'disease_classes': [],
        'errors': []
      };
      
      if (results['database_available']) {
        for (var disease in diseases['diseases']) {
          results['disease_classes'].add(disease['name']);
        }
        developer.log('✓ Disease database available with ${results['disease_count']} classes', name: 'ModelTest');
      } else {
        results['errors'].add('Disease database not available');
      }
      
      return results;
    } catch (e) {
      return {
        'database_available': false,
        'disease_count': 0,
        'disease_classes': [],
        'errors': ['Database test failed: ${e.toString()}']
      };
    }
  }
}
