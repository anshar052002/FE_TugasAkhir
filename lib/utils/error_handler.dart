import 'package:flutter/material.dart';
import 'dart:developer' as developer;

// Custom Exception Classes
class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;

  AppException(this.message, {this.code, this.originalError});

  @override
  String toString() => 'AppException: $message';
}

class NetworkException extends AppException {
  NetworkException(super.message, {super.code, super.originalError});
}

class ApiException extends AppException {
  final int? statusCode;
  
  ApiException(super.message, {this.statusCode, super.code, super.originalError});
}

class ValidationException extends AppException {
  ValidationException(super.message, {super.code, super.originalError});
}

class FileException extends AppException {
  FileException(super.message, {super.code, super.originalError});
}

class ModelException extends AppException {
  ModelException(super.message, {super.code, super.originalError});
}

// Error Handler Class
class ErrorHandler {
  static const String _logName = 'ErrorHandler';

  /// Handle and log errors, return user-friendly message
  static String handleError(dynamic error, {String? context}) {
    developer.log(
      'Error in ${context ?? 'Unknown'}: $error',
      name: _logName,
      error: error,
    );

    if (error is AppException) {
      return error.message;
    }

    // Network related errors
    if (error.toString().contains('SocketException') ||
        error.toString().contains('TimeoutException') ||
        error.toString().contains('HandshakeException')) {
      return 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.';
    }

    // HTTP errors
    if (error.toString().contains('HttpException')) {
      return 'Terjadi kesalahan pada server. Silakan coba lagi nanti.';
    }

    // File system errors
    if (error.toString().contains('FileSystemException') ||
        error.toString().contains('PathNotFoundException')) {
      return 'File tidak dapat diakses. Periksa izin aplikasi.';
    }

    // Format errors
    if (error.toString().contains('FormatException')) {
      return 'Format data tidak valid. Silakan coba lagi.';
    }

    // Permission errors
    if (error.toString().contains('PermissionException') ||
        error.toString().contains('MissingPluginException')) {
      return 'Aplikasi memerlukan izin untuk mengakses fitur ini.';
    }

    // Generic error
    return 'Terjadi kesalahan yang tidak terduga. Silakan coba lagi.';
  }

  /// Show error dialog
  static void showErrorDialog(
    BuildContext context,
    dynamic error, {
    String? title,
    String? errorContext,
    VoidCallback? onRetry,
  }) {
    final errorMessage = handleError(error, context: errorContext);
    
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) => ErrorDialog(
        title: title ?? 'Terjadi Kesalahan',
        message: errorMessage,
        onRetry: onRetry,
      ),
    );
  }

  /// Show error snackbar
  static void showErrorSnackBar(
    BuildContext context,
    dynamic error, {
    String? errorContext,
    Duration duration = const Duration(seconds: 4),
  }) {
    final errorMessage = handleError(error, context: errorContext);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                errorMessage,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.red[600],
        duration: duration,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  /// Handle API errors specifically
  static AppException handleApiError(dynamic error, int? statusCode) {
    if (statusCode != null) {
      switch (statusCode) {
        case 400:
          return ApiException('Permintaan tidak valid', statusCode: statusCode);
        case 401:
          return ApiException('Tidak memiliki akses', statusCode: statusCode);
        case 403:
          return ApiException('Akses ditolak', statusCode: statusCode);
        case 404:
          return ApiException('Layanan tidak ditemukan', statusCode: statusCode);
        case 408:
          return ApiException('Koneksi timeout', statusCode: statusCode);
        case 429:
          return ApiException('Terlalu banyak permintaan', statusCode: statusCode);
        case 500:
          return ApiException('Server mengalami masalah', statusCode: statusCode);
        case 502:
          return ApiException('Server tidak dapat diakses', statusCode: statusCode);
        case 503:
          return ApiException('Layanan sedang maintenance', statusCode: statusCode);
        default:
          return ApiException('Kesalahan server ($statusCode)', statusCode: statusCode);
      }
    }
    
    return ApiException(handleError(error, context: 'API'));
  }

  /// Handle file operation errors
  static FileException handleFileError(dynamic error) {
    if (error.toString().contains('Permission denied')) {
      return FileException('Tidak memiliki izin untuk mengakses file');
    }
    if (error.toString().contains('No such file')) {
      return FileException('File tidak ditemukan');
    }
    if (error.toString().contains('Storage full')) {
      return FileException('Penyimpanan penuh');
    }
    
    return FileException('Gagal memproses file');
  }

  /// Handle model/prediction errors
  static ModelException handleModelError(dynamic error) {
    if (error.toString().contains('Model not loaded')) {
      return ModelException('Model AI belum dimuat. Silakan tunggu sebentar.');
    }
    if (error.toString().contains('Invalid input')) {
      return ModelException('Format gambar tidak didukung');
    }
    if (error.toString().contains('Prediction failed')) {
      return ModelException('Gagal menganalisis gambar. Coba dengan gambar yang lebih jelas.');
    }
    
    return ModelException('Terjadi kesalahan saat memproses gambar');
  }
}

// Error Dialog Widget
class ErrorDialog extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onRetry;
  final VoidCallback? onCancel;

  const ErrorDialog({
    super.key,
    required this.title,
    required this.message,
    this.onRetry,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      title: Row(
        children: [
          Icon(
            Icons.error_outline,
            color: Colors.red[600],
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
          ),
        ],
      ),
      content: Text(
        message,
        style: TextStyle(
          fontSize: 16,
          color: Colors.grey[600],
          height: 1.4,
        ),
      ),
      actions: [
        if (onCancel != null)
          TextButton(
            onPressed: onCancel ?? () => Navigator.of(context).pop(),
            child: Text(
              'Batal',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
        if (onRetry != null)
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              onRetry!();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF50),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Coba Lagi'),
          )
        else
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF50),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('OK'),
          ),
      ],
    );
  }
}

