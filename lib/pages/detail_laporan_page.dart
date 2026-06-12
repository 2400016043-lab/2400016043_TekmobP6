// lib/pages/detail_laporan_page.dart

import 'dart:io';
import 'package:flutter/material.dart';
import '../models/laporan.dart';

class DetailLaporanPage extends StatelessWidget {
  final Laporan laporan;
  const DetailLaporanPage({super.key, required this.laporan});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      body: CustomScrollView(
        slivers: [
          // ── App Bar dengan foto sebagai background ─────────────────
          SliverAppBar(
            expandedHeight: laporan.fotoPath != null &&
                    File(laporan.fotoPath!).existsSync()
                ? 260
                : 130,
            pinned: true,
            backgroundColor: const Color(0xFF1565C0),
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'Laporan #${laporan.id}',
                style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
              background: laporan.fotoPath != null &&
                      File(laporan.fotoPath!).existsSync()
                  ? GestureDetector(
                      onTap: () => _showFullScreenPhoto(context),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.file(File(laporan.fotoPath!),
                              fit: BoxFit.cover),
                          // Gradient overlay supaya teks terbaca
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withOpacity(0.5),
                                ],
                              ),
                            ),
                          ),
                          // Badge tap to fullscreen
                          Positioned(
                            top: 80,
                            right: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.4),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.fullscreen_rounded,
                                      color: Colors.white, size: 14),
                                  SizedBox(width: 4),
                                  Text('Lihat penuh',
                                      style: TextStyle(
                                          color: Colors.white, fontSize: 11)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF1976D2), Color(0xFF1565C0)],
                        ),
                      ),
                      child: Center(
                        child: Icon(Icons.image_not_supported_outlined,
                            size: 48,
                            color: Colors.white.withOpacity(0.3)),
                      ),
                    ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Header judul & tanggal ──────────────────────
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1565C0),
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: Text('#${laporan.id}',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold)),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                laporan.judul,
                                style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1A237E)),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Icon(Icons.access_time_rounded,
                                size: 14, color: Colors.grey[400]),
                            const SizedBox(width: 5),
                            Text(laporan.tanggal,
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey[400])),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // ── Deskripsi ───────────────────────────────────
                  _buildInfoCard(
                    icon: Icons.description_rounded,
                    title: 'Deskripsi Kejadian',
                    child: Text(
                      laporan.deskripsi,
                      style: const TextStyle(
                          fontSize: 14, height: 1.7, color: Color(0xFF333333)),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // ── Koordinat GPS ───────────────────────────────
                  _buildInfoCard(
                    icon: Icons.location_on_rounded,
                    title: 'Koordinat GPS',
                    child: laporan.latitude != null
                        ? Column(
                            children: [
                              _buildKoordinatRow(
                                  'Latitude', laporan.latitude!,
                                  icon: Icons.swap_vert_rounded),
                              const SizedBox(height: 8),
                              _buildKoordinatRow(
                                  'Longitude', laporan.longitude!,
                                  icon: Icons.swap_horiz_rounded),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF0F4FF),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.info_outline_rounded,
                                        size: 14,
                                        color: Color(0xFF1565C0)),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        '${laporan.latitude!.toStringAsFixed(8)}, ${laporan.longitude!.toStringAsFixed(8)}',
                                        style: const TextStyle(
                                            fontSize: 11,
                                            fontFamily: 'monospace',
                                            color: Color(0xFF1565C0)),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              Icon(Icons.location_off_rounded,
                                  size: 16, color: Colors.grey[300]),
                              const SizedBox(width: 8),
                              Text(
                                'Koordinat GPS tidak tersedia',
                                style: TextStyle(
                                    color: Colors.grey[400],
                                    fontStyle: FontStyle.italic,
                                    fontSize: 13),
                              ),
                            ],
                          ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showFullScreenPhoto(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                child: Image.file(File(laporan.fotoPath!),
                    fit: BoxFit.contain),
              ),
            ),
            Positioned(
              top: 40,
              right: 16,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close_rounded,
                      color: Colors.white, size: 20),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F2FD),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: const Color(0xFF1565C0), size: 16),
              ),
              const SizedBox(width: 10),
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Color(0xFF1A237E))),
            ],
          ),
          const Divider(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildKoordinatRow(String label, double value,
      {required IconData icon}) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: const Color(0xFFE3F2FD),
            borderRadius: BorderRadius.circular(7),
          ),
          child: Icon(icon, size: 14, color: const Color(0xFF1565C0)),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: TextStyle(fontSize: 11, color: Colors.grey[400])),
            Text(
              value.toStringAsFixed(6),
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A237E),
                  fontFamily: 'monospace'),
            ),
          ],
        ),
      ],
    );
  }
}