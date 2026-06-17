import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

class TugasItem extends StatelessWidget {
  final String namaTugas;
  final String infoWaktu;
  final bool apakahTerpilih;
  final bool isRepeat;
  final bool isSelesai;
  final bool isTerlewat;
  final bool isMenunggu;
  final VoidCallback onTap;
  final VoidCallback? onToggleSelesai;
  final VoidCallback onHapus;

  const TugasItem({
    super.key,
    required this.namaTugas,
    required this.infoWaktu,
    required this.apakahTerpilih,
    this.isRepeat = false,
    this.isSelesai = false,
    this.isTerlewat = false,
    this.isMenunggu = false,
    required this.onTap,
    this.onToggleSelesai,
    required this.onHapus,
  });

  @override
  Widget build(BuildContext context) {
    // ─── Warna per state ──────────────────────────────────────────────────────
    //
    // Kadaluarsa  : background abu-abu gelap, border abu, teks abu
    // Selesai     : background biru muda (sama dgn dipilih), border biru, centang biru
    // Dipilih     : background biru muda, border biru, lingkaran KOSONG
    // Normal      : background transparan, border biru muda, lingkaran kosong
    //
    final Color backgroundColor;
    final Color borderColor;
    final Color textColor;

    if (isTerlewat) {
      backgroundColor = const Color(0xFFBDBDBD); // abu-abu gelap
      borderColor = const Color(0xFF9E9E9E);
      textColor = const Color(0xFF757575);
    } else if (isSelesai || apakahTerpilih) {
      // Selesai & dipilih pakai warna biru muda yang sama
      backgroundColor = const Color(0xFFA7D8FF);
      borderColor = const Color(0xFF229EFF);
      textColor = const Color(0xFF141414);
    } else {
      backgroundColor = Colors.transparent;
      borderColor = const Color(0xFFBEE3F8);
      textColor = const Color(0xFF141414);
    }

    return GestureDetector(
      onTap: (isSelesai || isTerlewat || isMenunggu) ? null : onTap,
      onLongPress: (isSelesai || isTerlewat || isMenunggu) ? null : onToggleSelesai,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Badge pengulangan ────────────────────────────────────────────
            if (isRepeat)
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isMenunggu
                      ? const Color(0xFFB0B0B0)
                      : isTerlewat
                          ? const Color(0xFF9E9E9E)
                          : const Color(0xFF229EFF),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Text(
                  isMenunggu ? 'Belum waktunya' : 'Pengulangan setiap hari',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

            // ─── Kotak utama ──────────────────────────────────────────────────
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: isRepeat
                    ? const BorderRadius.only(
                        bottomLeft: Radius.circular(24),
                        bottomRight: Radius.circular(24),
                      )
                    : BorderRadius.circular(24),
                border: Border.all(color: borderColor, width: 1.5),
              ),
              child: Row(
                children: [
                  // ─── Ikon status ──────────────────────────────────────────
                  GestureDetector(
                    onTap: (isSelesai || isTerlewat || isMenunggu) ? null : onTap,
                    child: _buildStatusIcon(),
                  ),
                  const SizedBox(width: 16),

                  // ─── Teks tugas ───────────────────────────────────────────
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          namaTugas,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                            decoration: TextDecoration.none,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          infoWaktu,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: const Color(0xFF757575),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ─── Tombol hapus ─────────────────────────────────────────
                  GestureDetector(
                    onTap: onHapus,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: SvgPicture.asset(
                        'assets/icons/cuida_trash-outline.svg',
                        width: 24,
                        height: 24,
                        colorFilter: const ColorFilter.mode(
                          Color(0xFFE32525),
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusIcon() {
    // ─── Menunggu: lingkaran abu-abu transparan ─────────────────────────────
    if (isMenunggu) {
      return Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.transparent,
          border: Border.all(color: const Color(0xFFB0B0B0), width: 2),
        ),
      );
    }

    // ─── Kadaluarsa: lingkaran kosong abu-abu ────────────────────────────────
    if (isTerlewat) {
      return Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.transparent,
          border: Border.all(color: const Color(0xFF9E9E9E), width: 2),
        ),
      );
    }

    // ─── Selesai: centang biru ────────────────────────────────────────────────
    if (isSelesai) {
      return Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF229EFF),
          border: Border.all(color: const Color(0xFF141414), width: 2),
        ),
        child: const Icon(Icons.check, color: Colors.white, size: 16),
      );
    }

    // ─── Dipilih: lingkaran KOSONG dengan border biru ─────────────────────────
    if (apakahTerpilih) {
      return Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.transparent,
          border: Border.all(color: const Color(0xFF229EFF), width: 2.5),
        ),
      );
    }

    // ─── Normal / belum dikerjakan: lingkaran kosong hitam ────────────────────
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.transparent,
        border: Border.all(color: const Color(0xFF141414), width: 2),
      ),
    );
  }
}
