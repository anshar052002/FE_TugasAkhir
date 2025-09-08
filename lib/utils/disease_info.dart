class DiseaseInfo {
  static Map<String, Map<String, String>> getDiseaseDetails() {
    return {
      'Curl Leaf': {
        'title': 'Daun Keriting (Curl Leaf)',
        'description': 'Daun menggulung atau melengkung ke dalam dengan permukaan bergelombang.',
        'causes': 'Virus (Chili Leaf Curl Virus), serangan kutu kebul, cuaca ekstrem',
        'symptoms': '• Daun keriting ke dalam\n• Permukaan bergelombang\n• Pertumbuhan terhambat',
        'treatment': '• Kendalikan kutu kebul\n• Gunakan varietas tahan\n• Sanitasi lingkungan',
        'severity': 'Tinggi',
        'color': 'red'
      },
      'Healthy Leaf': {
        'title': 'Daun Sehat (Healthy Leaf)',
        'description': 'Daun dalam kondisi normal dan sehat tanpa tanda-tanda penyakit.',
        'causes': 'Perawatan optimal, nutrisi cukup, lingkungan mendukung',
        'symptoms': '• Warna hijau segar\n• Permukaan halus\n• Bentuk normal',
        'treatment': '• Pertahankan perawatan\n• Monitor rutin\n• Jaga kebersihan',
        'severity': 'Normal',
        'color': 'green'
      },
      'Spot Leaf': {
        'title': 'Daun Bercak (Spot Leaf)',
        'description': 'Muncul bercak-bercak pada permukaan daun yang dapat menyebar.',
        'causes': 'Infeksi jamur (Cercospora, Alternaria), kelembaban tinggi',
        'symptoms': '• Bercak coklat/hitam\n• Daun menguning\n• Dapat gugur',
        'treatment': '• Fungisida organik\n• Perbaiki drainase\n• Kurangi kelembaban',
        'severity': 'Sedang',
        'color': 'orange'
      },
      'Yellowish Leaf': {
        'title': 'Daun Menguning (Yellowish Leaf)',
        'description': 'Daun berubah warna dari hijau menjadi kuning secara bertahap.',
        'causes': 'Kekurangan nutrisi, gangguan akar, stress air, penyakit virus',
        'symptoms': '• Perubahan warna kuning\n• Dimulai dari daun tua\n• Dapat gugur prematur',
        'treatment': '• Perbaiki nutrisi\n• Atur penyiraman\n• Periksa sistem akar',
        'severity': 'Sedang',
        'color': 'orange'
      },
    };
  }

  static Map<String, String> getDiseaseDetail(String diseaseName) {
    final details = getDiseaseDetails();
    return details[diseaseName] ?? {
      'title': 'Tidak Dikenal',
      'description': 'Penyakit tidak dikenali',
      'causes': 'Tidak diketahui',
      'symptoms': 'Tidak ada data',
      'treatment': 'Konsultasi ahli',
      'severity': 'Unknown',
      'color': 'grey'
    };
  }
}
