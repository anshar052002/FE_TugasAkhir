import 'package:flutter/material.dart';

class HelpPage extends StatefulWidget {
  const HelpPage({super.key});

  @override
  State<HelpPage> createState() => _HelpPageState();
}

class _HelpPageState extends State<HelpPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F5E8),
      appBar: AppBar(
        title: const Text('Bantuan'),
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.play_circle_outline), text: 'Tutorial'),
            Tab(icon: Icon(Icons.help_outline), text: 'FAQ'),
            Tab(icon: Icon(Icons.lightbulb_outline), text: 'Tips'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildTutorialTab(),
          _buildFAQTab(),
          _buildTipsTab(),
        ],
      ),
    );
  }

  Widget _buildTutorialTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildTutorialCard(
            '1. Mengambil Foto Daun',
            'Pelajari cara mengambil foto daun cabai yang baik untuk mendapatkan hasil optimal',
            [
              'Pastikan pencahayaan cukup terang',
              'Fokuskan kamera pada daun yang ingin diperiksa',
              'Ambil foto dari jarak 15-20 cm',
              'Pastikan daun terlihat jelas dan tidak buram',
              'Hindari bayangan yang menutupi daun'
            ],
            Icons.camera_alt,
            const Color(0xFF2196F3),
          ),
          const SizedBox(height: 16),
          _buildTutorialCard(
            '2. Melakukan Prediksi',
            'Langkah-langkah untuk mendapatkan hasil diagnosis penyakit daun',
            [
              'Pilih foto dari galeri atau ambil foto baru',
              'Tunggu proses analisis AI selesai',
              'Lihat hasil prediksi yang muncul',
              'Baca informasi detail tentang kondisi daun'
            ],
            Icons.psychology,
            const Color(0xFF9C27B0),
          ),
          const SizedBox(height: 16),
          _buildTutorialCard(
            '3. Memahami Hasil',
            'Cara membaca dan memahami hasil diagnosis yang diberikan',
            [
              'Perhatikan nama penyakit yang terdeteksi',
              'Baca deskripsi kondisi daun',
              'Pahami penyebab masalah yang terjadi',
              'Ikuti rekomendasi perawatan yang diberikan',
              'Monitor perkembangan tanaman secara berkala'
            ],
            Icons.analytics,
            const Color(0xFF4CAF50),
          ),
          const SizedBox(height: 16),
          _buildTutorialCard(
            '4. Mengelola Riwayat',
            'Cara menggunakan fitur riwayat untuk tracking kesehatan tanaman',
            [
              'Akses menu riwayat dari halaman utama',
              'Lihat semua prediksi yang pernah dilakukan',
              'Bandingkan kondisi daun dari waktu ke waktu',
              'Hapus riwayat yang tidak diperlukan',
              'Export data untuk dokumentasi'
            ],
            Icons.history,
            const Color(0xFFFF9800),
          ),
        ],
      ),
    );
  }

  Widget _buildFAQTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildFAQItem('Mengapa hasil prediksi tidak akurat?'),
          _buildFAQItem('Apakah aplikasi bisa digunakan offline?'),
          _buildFAQItem('Bagaimana cara mengambil foto yang baik?'),
          _buildFAQItem('Apa yang harus dilakukan jika aplikasi error?'),
          _buildFAQItem('Bisakah mendeteksi penyakit pada tanaman lain?'),
          _buildFAQItem('Bagaimana cara menghapus riwayat?'),
          _buildFAQItem('Apakah data saya aman?'),
          _buildFAQItem('Mengapa model AI lambat memuat?'),
        ],
      ),
    );
  }

  Widget _buildTipsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildTipsCard(
            'Tips Fotografi',
            [
              'Gunakan pencahayaan alami saat pagi atau sore',
              'Bersihkan lensa kamera sebelum mengambil foto',
              'Gunakan mode macro jika tersedia',
              'Ambil beberapa foto dari sudut berbeda',
              'Hindari menggunakan flash yang terlalu terang'
            ],
            Icons.camera_alt,
            const Color(0xFF2196F3),
          ),
          const SizedBox(height: 16),
          _buildTipsCard(
            'Tips Perawatan Tanaman',
            [
              'Lakukan pemeriksaan rutin setiap 2-3 hari',
              'Siram tanaman pada pagi atau sore hari',
              'Pastikan drainase tanah berfungsi baik',
              'Berikan pupuk sesuai jadwal yang tepat',
              'Isolasi tanaman yang terinfeksi penyakit'
            ],
            Icons.eco,
            const Color(0xFF4CAF50),
          ),
          const SizedBox(height: 16),
          _buildTipsCard(
            'Tips Menggunakan Aplikasi',
            [
              'Simpan hasil prediksi penting ke riwayat',
              'Bandingkan foto sebelum dan sesudah perawatan',
              'Gunakan fitur export untuk dokumentasi',
              'Atur notifikasi untuk reminder pemeriksaan',
              'Update aplikasi secara berkala'
            ],
            Icons.phone_android,
            const Color(0xFF9C27B0),
          ),
          const SizedBox(height: 16),
          _buildTipsCard(
            'Tips Pencegahan Penyakit',
            [
              'Jaga kebersihan area sekitar tanaman',
              'Hindari penyiraman berlebihan',
              'Berikan sirkulasi udara yang baik',
              'Gunakan mulsa untuk menjaga kelembaban tanah',
              'Lakukan tindakan preventif jika memungkinkan'
            ],
            Icons.shield,
            const Color(0xFFFF9800),
          ),
        ],
      ),
    );
  }

  Widget _buildTutorialCard(String title, String description, List<String> steps, IconData icon, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
      color: color.withAlpha((0.1 * 255).toInt()),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              description,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
    ...steps.map((step) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.only(top: 6, right: 12),
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      step,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            )).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildFAQItem(String question) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        title: Text(
          question,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Jawaban untuk pertanyaan "$question" akan ditampilkan di sini. Anda dapat menambahkan konten yang sesuai.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipsCard(String title, List<String> tips, IconData icon, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
      color: color.withAlpha((0.1 * 255).toInt()),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
    ...tips.map((tip) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.only(top: 6, right: 12),
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      tip,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            )).toList(),
          ],
        ),
      ),
    );
  }
}
