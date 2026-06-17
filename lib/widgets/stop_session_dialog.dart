import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ─── Frame 412: Yakin ingin batalkan sesi fokus? ──────────────────────────────
class StopSessionDialog extends StatelessWidget {
  final String taskName;
  final VoidCallback onConfirm;

  const StopSessionDialog({
    super.key,
    required this.taskName,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 340),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8E4),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Header: judul merah + maskot gambar8 mirror ───────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    'Yakin ingin batalkan\nsesi fokus?',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFE32525),
                      height: 1.3,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // gambar8.png di-mirror horizontal
                Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()..scale(-1.0, 1.0, 1.0),
                  child: Image.asset(
                    'assets/images/gambar8.png',
                    width: 57,
                    height: 57,
                    fit: BoxFit.contain,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(color: Color(0xFFD0D0D0), thickness: 1),
            const SizedBox(height: 12),
            // ─── Body ───────────────────────────────────────────────────────
            Text(
              'Progress tugas yang sedang berjalan tidak akan disimpan dan kamu harus memulai ulang dari awal.',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF2D2D2D),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            // ─── Tombol ─────────────────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: _DialogButton(
                    label: 'Ya, Batalkan',
                    backgroundColor: const Color(0xFFE32525),
                    textColor: Colors.white,
                    onTap: () {
                      Navigator.of(context).pop();
                      onConfirm();
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _DialogButton(
                    label: 'Lanjutkan',
                    backgroundColor: const Color(0xFF229EFF),
                    textColor: Colors.white,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Frame 416: Sesi berhasil diselesaikan! ───────────────────────────────────
class SessionCompleteDialog extends StatelessWidget {
  /// Dipanggil saat user klik "Lanjutkan" → tampilkan Frame 417
  final VoidCallback onLanjutkan;

  const SessionCompleteDialog({
    super.key,
    required this.onLanjutkan,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 340),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8E4),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Header: maskot gambar9 + judul biru ──────────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset(
                  'assets/images/gambar9.png',
                  width: 57,
                  height: 57,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Selamat, sesi berhasil diselesaikan!',
                    style: GoogleFonts.poppins(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF229EFF),
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(color: Color(0xFFD0D0D0), thickness: 1),
            const SizedBox(height: 12),
            // ─── Body ───────────────────────────────────────────────────────
            Text(
              'Konsistensi kecil kamu hari ini akan membawa hasil besar nanti!!',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF2D2D2D),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            // ─── Tombol tengah ───────────────────────────────────────────────
            Center(
              child: SizedBox(
                width: 160,
                child: _DialogButton(
                  label: 'Lanjutkan',
                  backgroundColor: const Color(0xFF229EFF),
                  textColor: Colors.white,
                  onTap: () {
                    Navigator.of(context).pop();
                    onLanjutkan();
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Frame 417: Apa yang ingin kamu lakukan selanjutnya? ─────────────────────
class NextActionDialog extends StatelessWidget {
  final VoidCallback onIstirahat;
  final VoidCallback onPilihTugas;

  const NextActionDialog({
    super.key,
    required this.onIstirahat,
    required this.onPilihTugas,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 340),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8E4),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Header: maskot image%2027 + judul biru ───────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset(
                  'assets/images/image%2027.png',
                  width: 57,
                  height: 57,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Apa yang ingin kamu lakukan selanjutnya?',
                    style: GoogleFonts.poppins(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF229EFF),
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(color: Color(0xFFD0D0D0), thickness: 1),
            const SizedBox(height: 12),
            // ─── Body ───────────────────────────────────────────────────────
            Text(
              'Pilih untuk melanjutkan tugas berikutnya atau mengambil waktu istirahat sejenak',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF2D2D2D),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            // ─── Tombol ─────────────────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: _DialogButton(
                    label: 'Istirahat',
                    backgroundColor: const Color(0xFFE32525),
                    textColor: Colors.white,
                    onTap: () {
                      Navigator.of(context).pop();
                      onIstirahat();
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _DialogButton(
                    label: 'Pilih Tugas',
                    backgroundColor: const Color(0xFF229EFF),
                    textColor: Colors.white,
                    onTap: () {
                      Navigator.of(context).pop();
                      onPilihTugas();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Shared button widget ──────────────────────────────────────────────────────
class _DialogButton extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final VoidCallback onTap;

  const _DialogButton({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(30),
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
