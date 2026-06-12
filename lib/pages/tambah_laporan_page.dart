// lib/pages/tambah_laporan_page.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';

import '../helpers/database_helper.dart';
import '../helpers/preferences_helper.dart';
import '../models/laporan.dart';

class TambahLaporanPage extends StatefulWidget {
  const TambahLaporanPage({super.key});

  @override
  State<TambahLaporanPage> createState() => _TambahLaporanPageState();
}

class _TambahLaporanPageState extends State<TambahLaporanPage> {
  final _formKey = GlobalKey<FormState>();
  final _judulController = TextEditingController();
  final _deskripsiController = TextEditingController();

  File? _imageFile;
  Position? _currentPosition;
  bool _isLoadingLocation = false;
  bool _isSubmitting = false;

  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _judulController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  Future<void> _ambilFoto() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );
      if (photo != null) {
        setState(() => _imageFile = File(photo.path));
        _showSnackBar('Foto berhasil diambil', Colors.green);
      }
    } catch (e) {
      _showSnackBar('Gagal mengakses kamera: $e', Colors.red);
    }
  }

  Future<void> _pilihDariGaleri() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (photo != null) {
        setState(() => _imageFile = File(photo.path));
        _showSnackBar('Foto dipilih dari galeri', Colors.green);
      }
    } catch (e) {
      _showSnackBar('Gagal membuka galeri: $e', Colors.red);
    }
  }

  Future<void> _ambilLokasi() async {
    setState(() => _isLoadingLocation = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) throw Exception('GPS tidak aktif.');

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Izin lokasi ditolak.');
        }
      }
      if (permission == LocationPermission.deniedForever) {
        throw Exception('Izin lokasi ditolak permanen. Aktifkan di Pengaturan.');
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {
        _currentPosition = position;
        _isLoadingLocation = false;
      });
      _showSnackBar('Koordinat berhasil didapatkan', Colors.blue);
    } catch (e) {
      setState(() => _isLoadingLocation = false);
      _showSnackBar('Gagal mendapatkan lokasi: $e', Colors.red);
    }
  }

  Future<void> _submitLaporan() async {
    if (!_formKey.currentState!.validate()) return;

    if (_imageFile == null) {
      final ok = await _showKonfirmasiDialog(
        'Tanpa Foto',
        'Anda belum mengambil foto bukti. Tetap kirim laporan?',
      );
      if (!ok) return;
    }

    setState(() => _isSubmitting = true);
    try {
      final tanggal =
          DateFormat('dd MMM yyyy, HH:mm').format(DateTime.now());
      final laporan = Laporan(
        judul: _judulController.text.trim(),
        deskripsi: _deskripsiController.text.trim(),
        latitude: _currentPosition?.latitude,
        longitude: _currentPosition?.longitude,
        fotoPath: _imageFile?.path,
        tanggal: tanggal,
      );

      final id = await DatabaseHelper.insertLaporan(laporan);
      await PreferencesHelper.incrementTotalLaporan();

      setState(() => _isSubmitting = false);
      if (mounted) {
        _showSnackBar('Laporan #$id berhasil disimpan!', Colors.green);
        _resetForm();
      }
    } catch (e) {
      setState(() => _isSubmitting = false);
      _showSnackBar('Gagal menyimpan laporan: $e', Colors.red);
    }
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _judulController.clear();
    _deskripsiController.clear();
    setState(() {
      _imageFile = null;
      _currentPosition = null;
    });
  }

  void _showSnackBar(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(12),
      ),
    );
  }

  Future<bool> _showKonfirmasiDialog(String title, String content) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text(title),
            content: Text(content),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1565C0),
                    foregroundColor: Colors.white),
                child: const Text('Ya, Kirim'),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _showFotoOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Text('Pilih Sumber Foto',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              _bottomSheetOption(
                icon: Icons.camera_alt_rounded,
                iconColor: const Color(0xFF1565C0),
                iconBg: const Color(0xFFE3F2FD),
                title: 'Kamera',
                subtitle: 'Ambil foto langsung',
                onTap: () {
                  Navigator.pop(context);
                  _ambilFoto();
                },
              ),
              const SizedBox(height: 8),
              _bottomSheetOption(
                icon: Icons.photo_library_rounded,
                iconColor: const Color(0xFF388E3C),
                iconBg: const Color(0xFFE8F5E9),
                title: 'Galeri',
                subtitle: 'Pilih dari galeri foto',
                onTap: () {
                  Navigator.pop(context);
                  _pilihDariGaleri();
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bottomSheetOption({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration:
                  BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 14)),
                Text(subtitle,
                    style:
                        TextStyle(fontSize: 12, color: Colors.grey[500])),
              ],
            ),
            const Spacer(),
            Icon(Icons.chevron_right, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      body: CustomScrollView(
        slivers: [
          // ── App Bar dengan efek collapse ──────────────────────────────
          SliverAppBar(
            expandedHeight: 110,
            floating: false,
            pinned: true,
            backgroundColor: const Color(0xFF1565C0),
            foregroundColor: Colors.white,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding:
                  const EdgeInsets.only(left: 16, bottom: 14),
              title: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Buat Laporan Baru',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                  Text(
                    'Isi semua data dengan lengkap',
                    style: TextStyle(
                        fontSize: 11,
                        color: Colors.white.withOpacity(0.75)),
                  ),
                ],
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1976D2), Color(0xFF1565C0)],
                  ),
                ),
                child: Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 30, right: 20),
                    child: Icon(Icons.assignment_rounded,
                        size: 64,
                        color: Colors.white.withOpacity(0.08)),
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Form(
              key: _formKey,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ── Step indicator ─────────────────────────────────
                    _buildStepIndicator(),
                    const SizedBox(height: 20),

                    // ── CARD: Foto Bukti ───────────────────────────────
                    _buildSectionCard(
                      icon: Icons.camera_alt_rounded,
                      title: 'Foto Bukti',
                      subtitle: 'Ambil foto kondisi lapangan',
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: _showFotoOptions,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              height: 180,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF0F4FF),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _imageFile != null
                                      ? const Color(0xFF1565C0)
                                      : Colors.grey[300]!,
                                  width: _imageFile != null ? 2 : 1.5,
                                  style: _imageFile != null
                                      ? BorderStyle.solid
                                      : BorderStyle.solid,
                                ),
                              ),
                              child: _imageFile != null
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(11),
                                      child: Image.file(_imageFile!,
                                          fit: BoxFit.cover,
                                          width: double.infinity),
                                    )
                                  : Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Container(
                                          width: 56,
                                          height: 56,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFBBDEFB),
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                          child: const Icon(
                                              Icons.add_a_photo_rounded,
                                              color: Color(0xFF1565C0),
                                              size: 28),
                                        ),
                                        const SizedBox(height: 12),
                                        const Text('Ketuk untuk ambil foto',
                                            style: TextStyle(
                                                fontWeight: FontWeight.w500,
                                                color: Color(0xFF1565C0),
                                                fontSize: 14)),
                                        const SizedBox(height: 4),
                                        Text('Kamera atau galeri',
                                            style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey[400])),
                                      ],
                                    ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _showFotoOptions,
                                  icon: Icon(
                                    _imageFile == null
                                        ? Icons.camera_alt_rounded
                                        : Icons.edit_rounded,
                                    size: 18,
                                  ),
                                  label: Text(_imageFile == null
                                      ? 'Ambil Foto'
                                      : 'Ganti Foto'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFF1565C0),
                                    side: const BorderSide(
                                        color: Color(0xFF1565C0)),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(10)),
                                  ),
                                ),
                              ),
                              if (_imageFile != null) ...[
                                const SizedBox(width: 8),
                                Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFEBEE),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                        color: Colors.red[200]!),
                                  ),
                                  child: IconButton(
                                    onPressed: () =>
                                        setState(() => _imageFile = null),
                                    icon: const Icon(Icons.delete_rounded,
                                        color: Colors.red),
                                    tooltip: 'Hapus foto',
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // ── CARD: GPS ──────────────────────────────────────
                    _buildSectionCard(
                      icon: Icons.location_on_rounded,
                      title: 'Koordinat GPS',
                      subtitle: 'Lokasi kejadian saat ini',
                      child: Column(
                        children: [
                          if (_currentPosition != null)
                            _buildGpsChip(),
                          const SizedBox(height: 4),
                          ElevatedButton.icon(
                            onPressed:
                                _isLoadingLocation ? null : _ambilLokasi,
                            icon: _isLoadingLocation
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white),
                                  )
                                : const Icon(Icons.my_location_rounded,
                                    size: 20),
                            label: Text(
                              _isLoadingLocation
                                  ? 'Mengambil lokasi...'
                                  : _currentPosition == null
                                      ? 'Ambil Lokasi Saat Ini'
                                      : 'Perbarui Lokasi',
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1565C0),
                              foregroundColor: Colors.white,
                              minimumSize:
                                  const Size(double.infinity, 48),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // ── CARD: Form Detail ──────────────────────────────
                    _buildSectionCard(
                      icon: Icons.notes_rounded,
                      title: 'Detail Laporan',
                      subtitle: 'Judul dan deskripsi kejadian',
                      child: Column(
                        children: [
                          _buildInputField(
                            controller: _judulController,
                            label: 'Judul Laporan',
                            hint:
                                'Contoh: Kerusakan jalan di Jl. Merdeka',
                            icon: Icons.title_rounded,
                            validator: (v) {
                              if (v == null || v.trim().isEmpty)
                                return 'Judul tidak boleh kosong';
                              if (v.trim().length < 5)
                                return 'Minimal 5 karakter';
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          _buildInputField(
                            controller: _deskripsiController,
                            label: 'Deskripsi Kejadian',
                            hint:
                                'Jelaskan kejadian secara detail...',
                            icon: Icons.description_rounded,
                            maxLines: 4,
                            validator: (v) {
                              if (v == null || v.trim().isEmpty)
                                return 'Deskripsi tidak boleh kosong';
                              if (v.trim().length < 10)
                                return 'Minimal 10 karakter';
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // ── Tombol Submit ──────────────────────────────────
                    ElevatedButton.icon(
                      onPressed: _isSubmitting ? null : _submitLaporan,
                      icon: _isSubmitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.send_rounded, size: 22),
                      label: Text(
                        _isSubmitting ? 'Menyimpan...' : 'Kirim Laporan',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E7D32),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 54),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        elevation: 2,
                      ),
                    ),

                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: _resetForm,
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Reset Form'),
                      style: TextButton.styleFrom(
                          foregroundColor: Colors.grey[500]),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── WIDGET HELPERS ──────────────────────────────────────────────────────

  Widget _buildStepIndicator() {
    final steps = [
      {'icon': Icons.camera_alt_rounded, 'label': 'Foto', 'done': _imageFile != null},
      {'icon': Icons.location_on_rounded, 'label': 'GPS', 'done': _currentPosition != null},
      {'icon': Icons.notes_rounded, 'label': 'Detail', 'done': false},
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey[100]!),
      ),
      child: Row(
        children: List.generate(steps.length * 2 - 1, (i) {
          if (i.isOdd) {
            return Expanded(
              child: Container(
                height: 2,
                color: (steps[(i - 1) ~/ 2]['done'] as bool)
                    ? const Color(0xFF1565C0)
                    : Colors.grey[200],
              ),
            );
          }
          final step = steps[i ~/ 2];
          final done = step['done'] as bool;
          return Column(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: done
                      ? const Color(0xFF1565C0)
                      : Colors.grey[100],
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  done ? Icons.check_rounded : (step['icon'] as IconData),
                  color: done ? Colors.white : Colors.grey[400],
                  size: 18,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                step['label'] as String,
                style: TextStyle(
                  fontSize: 11,
                  color: done
                      ? const Color(0xFF1565C0)
                      : Colors.grey[400],
                  fontWeight:
                      done ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildGpsChip() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F2FD),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF90CAF9)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFF1565C0),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.location_on_rounded,
                color: Colors.white, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Lokasi Terdeteksi',
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: Color(0xFF1565C0))),
                const SizedBox(height: 2),
                Text(
                  '${_currentPosition!.latitude.toStringAsFixed(6)}, ${_currentPosition!.longitude.toStringAsFixed(6)}',
                  style: const TextStyle(
                      fontSize: 11,
                      fontFamily: 'monospace',
                      color: Color(0xFF5C9ED6)),
                ),
              ],
            ),
          ),
          Text(
            '±${_currentPosition!.accuracy.toStringAsFixed(0)}m',
            style: TextStyle(fontSize: 11, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE3F2FD),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(icon,
                      color: const Color(0xFF1565C0), size: 18),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Color(0xFF1A237E))),
                    Text(subtitle,
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey[400])),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: child,
          ),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: const Color(0xFF1565C0)),
            const SizedBox(width: 5),
            Text(label,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[600])),
          ],
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          textCapitalization: TextCapitalization.sentences,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle:
                TextStyle(color: Colors.grey[400], fontSize: 13),
            filled: true,
            fillColor: const Color(0xFFF8FAFF),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                  color: Color(0xFF1565C0), width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.red),
            ),
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 14, vertical: 12),
          ),
        ),
      ],
    );
  }
}