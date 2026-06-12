// lib/models/laporan.dart

class Laporan {
  final int? id;
  final String judul;
  final String deskripsi;
  final double? latitude;
  final double? longitude;
  final String? fotoPath;
  final String tanggal;

  Laporan({
    this.id,
    required this.judul,
    required this.deskripsi,
    this.latitude,
    this.longitude,
    this.fotoPath,
    required this.tanggal,
  });

  // Konversi dari Map (dari database) ke objek Laporan
  factory Laporan.fromMap(Map<String, dynamic> map) {
    return Laporan(
      id: map['id'] as int?,
      judul: map['judul'] as String,
      deskripsi: map['deskripsi'] as String,
      latitude: map['latitude'] as double?,
      longitude: map['longitude'] as double?,
      fotoPath: map['foto_path'] as String?,
      tanggal: map['tanggal'] as String,
    );
  }

  // Konversi dari objek Laporan ke Map (untuk disimpan ke database)
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'judul': judul,
      'deskripsi': deskripsi,
      'latitude': latitude,
      'longitude': longitude,
      'foto_path': fotoPath,
      'tanggal': tanggal,
    };
  }

  // Tampilan koordinat yang rapi
  String get koordinatText {
    if (latitude == null || longitude == null) return 'Koordinat tidak tersedia';
    return 'Lat: ${latitude!.toStringAsFixed(6)}, Lng: ${longitude!.toStringAsFixed(6)}';
  }

  @override
  String toString() {
    return 'Laporan{id: $id, judul: $judul, tanggal: $tanggal}';
  }
}