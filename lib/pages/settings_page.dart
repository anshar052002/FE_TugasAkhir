import 'package:flutter/material.dart';
import '../utils/backend_test.dart'; // Import BackendTest utility
import '../utils/error_handler.dart'; // Import ErrorHandler utility

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notificationsEnabled = true;
  bool _autoSaveHistory = true;
  bool _autoSaveResults = false;
  String _selectedLanguage = 'Bahasa Indonesia';
  String _selectedTheme = 'Ikuti Sistem';
  String _backendStatus = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F5E8),
      appBar: AppBar(
        title: const Text('Pengaturan'),
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Pengaturan Aplikasi'),
            const SizedBox(height: 8),
            _buildSettingsCard([
              _buildSwitchTile(
                'Notifikasi',
                'Terima notifikasi dari aplikasi',
                Icons.notifications,
                _notificationsEnabled,
                (value) => setState(() => _notificationsEnabled = value),
              ),
              _buildSwitchTile(
                'Simpan Riwayat',
                'Otomatis simpan hasil prediksi',
                Icons.history,
                _autoSaveHistory,
                (value) => setState(() => _autoSaveHistory = value),
              ),
              _buildSwitchTile(
                'Auto Save Hasil',
                'Simpan gambar hasil prediksi',
                Icons.save,
                _autoSaveResults,
                (value) => setState(() => _autoSaveResults = value),
              ),
            ]),
            
            const SizedBox(height: 24),
            _buildSectionTitle('Tampilan'),
            const SizedBox(height: 8),
            _buildSettingsCard([
              _buildDropdownTile(
                'Bahasa',
                'Pilih bahasa aplikasi',
                Icons.language,
                _selectedLanguage,
                ['Bahasa Indonesia', 'English'],
                (value) => setState(() => _selectedLanguage = value!),
              ),
              _buildDropdownTile(
                'Tema',
                'Pilih tema aplikasi',
                Icons.palette,
                _selectedTheme,
                ['Ikuti Sistem', 'Terang', 'Gelap'],
                (value) => setState(() => _selectedTheme = value!),
              ),
            ]),
            
            const SizedBox(height: 24),
            _buildSectionTitle('Manajemen Data'),
            const SizedBox(height: 8),
            _buildSettingsCard([
              _buildActionTile(
                'Hapus Riwayat',
                'Hapus semua riwayat prediksi',
                Icons.delete_outline,
                Colors.red,
                () => _showDeleteHistoryDialog(),
              ),
              _buildActionTile(
                'Reset Pengaturan',
                'Kembalikan ke pengaturan default',
                Icons.refresh,
                Colors.orange,
                () => _showResetSettingsDialog(),
              ),
            ]),
            
            const SizedBox(height: 24),
            _buildSectionTitle('Backend Configuration'),
            const SizedBox(height: 8),
            _buildSettingsCard([
              _buildActionTile(
                'Backend Status',
                _backendStatus,
                Icons.cloud,
                Colors.blue,
                () => _checkBackendStatus(),
              ),
              _buildActionTile(
                'Server Settings',
                'Configure backend server URL',
                Icons.settings_ethernet,
                Colors.purple,
                () => _showServerSettingsDialog(),
              ),
            ]),
            
            const SizedBox(height: 24),
            _buildSectionTitle('Tentang'),
            const SizedBox(height: 8),
            _buildSettingsCard([
              _buildInfoTile(
                'Versi Aplikasi',
                '1.0.0',
                Icons.info_outline,
              ),
              _buildInfoTile(
                'Developer',
                'Tugas Akhir - Klasifikasi Daun Cabai',
                Icons.code,
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Color(0xFF2E7D32),
      ),
    );
  }

  Widget _buildSettingsCard(List<Widget> children) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    IconData icon,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFF4CAF50).withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: const Color(0xFF4CAF50), size: 24),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 14,
          color: Colors.grey[600],
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: const Color(0xFF4CAF50),
      ),
    );
  }

  Widget _buildDropdownTile(
    String title,
    String subtitle,
    IconData icon,
    String value,
    List<String> options,
    ValueChanged<String?> onChanged,
  ) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFF4CAF50).withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: const Color(0xFF4CAF50), size: 24),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 14,
          color: Colors.grey[600],
        ),
      ),
      trailing: DropdownButton<String>(
        value: value,
        onChanged: onChanged,
        underline: const SizedBox(),
        items: options.map((String option) {
          return DropdownMenuItem<String>(
            value: option,
            child: Text(option),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildActionTile(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 24),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 14,
          color: Colors.grey[600],
        ),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  Widget _buildInfoTile(String title, String value, IconData icon) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.grey.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Colors.grey[600], size: 24),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        value,
        style: TextStyle(
          fontSize: 14,
          color: Colors.grey[600],
        ),
      ),
    );
  }

  void _showDeleteHistoryDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Hapus Riwayat'),
          content: const Text('Apakah Anda yakin ingin menghapus semua riwayat prediksi?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Riwayat berhasil dihapus')),
                );
              },
              child: const Text('Hapus', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  void _showResetSettingsDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Reset Pengaturan'),
          content: const Text('Apakah Anda yakin ingin mengembalikan semua pengaturan ke default?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                setState(() {
                  _notificationsEnabled = true;
                  _autoSaveHistory = true;
                  _autoSaveResults = false;
                  _selectedLanguage = 'Bahasa Indonesia';
                  _selectedTheme = 'Ikuti Sistem';
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Pengaturan berhasil direset')),
                );
              },
              child: const Text('Reset', style: TextStyle(color: Colors.orange)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _checkBackendStatus() async {
    setState(() {
      _backendStatus = 'Checking...';
    });
    
    try {
      // Run comprehensive backend test
      Map<String, dynamic> testResults = await BackendTest.runFullTest();
      String report = BackendTest.generateReport(testResults);
      
      if (mounted) {
        // Show detailed test results in dialog
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Backend Test Results'),
            content: SingleChildScrollView(
              child: Text(
                report,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        );
        
        // Update status display
        if (testResults['connection'] == true) {
          var health = testResults['health'];
          if (health != null && health['model_status'] == 'loaded') {
            _backendStatus = 'Connected (Model OK)';
          } else {
            _backendStatus = 'Connected (Model Issue)';
          }
        } else {
          _backendStatus = 'Disconnected';
        }
        setState(() {});
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _backendStatus = 'Error: ${e.toString()}';
        });
        
        ErrorHandler.showErrorDialog(
          context,
          NetworkException('Failed to test backend: ${e.toString()}'),
        );
      }
    }
  }

  void _showServerSettingsDialog() {
    final TextEditingController urlController = TextEditingController();
    urlController.text = 'http://localhost:8000'; // Default URL
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Server Settings'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Configure backend server URL:'),
              const SizedBox(height: 16),
              TextField(
                controller: urlController,
                decoration: const InputDecoration(
                  labelText: 'Server URL',
                  hintText: 'http://localhost:8000',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Common URLs:\n'
                '• Localhost: http://localhost:8000\n'
                '• Android Emulator: http://10.0.2.2:8000\n'
                '• Physical Device: http://[YOUR_IP]:8000',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Server URL updated to: ${urlController.text}')),
                );
                // TODO: Implement actual URL saving to SharedPreferences
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }
}
