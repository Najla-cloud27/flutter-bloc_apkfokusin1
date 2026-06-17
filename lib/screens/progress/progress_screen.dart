import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fokusin_app1/blocs/progres/progres_bloc.dart';
import 'package:fokusin_app1/blocs/progres/progres_event.dart';
import 'package:fokusin_app1/blocs/progres/progres_state.dart';
import 'package:fokusin_app1/models/progres_model.dart';
import 'package:fokusin_app1/drawer/custom_sidebar_kategori.dart';
import 'package:fokusin_app1/screens/home/home_screen.dart';
import 'package:fokusin_app1/screens/kategori/kelola_kategori_page.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ProgresBloc>().add(LoadProgres());
  }

  String _formatTanggal(String? tgl) {
    if (tgl == null) return '';
    final dt = DateTime.tryParse(tgl);
    if (dt == null) return tgl;
    final List<String> bulan = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    return '${dt.day} ${bulan[dt.month - 1]} ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E4),
      drawer: CustomSidebarKategori(
        selectedIndex: 2,
        onItemSelected: (index) {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomeScreen()),
            );
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const KelolaKategoriPage()),
            );
          }
        },
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Header ───────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.only(left: 24, top: 40),
              child: Row(
                children: [
                  Builder(
                    builder: (ctx) => GestureDetector(
                      onTap: () => Scaffold.of(ctx).openDrawer(),
                      child: SvgPicture.asset(
                        'assets/icons/logo_blue.svg',
                        width: 24,
                        height: 24,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Progres Ku',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1A1A2E),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ─── Body: maskot background + konten ────────────────────────────
            Expanded(
              child: Stack(
                children: [
                  // Maskot selalu ada di background, di bawah semua konten
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Opacity(
                      opacity: 0.15,
                      child: Image.asset(
                        'assets/images/gambar7.png',
                        height: 260,
                        fit: BoxFit.contain,
                        alignment: Alignment.bottomCenter,
                      ),
                    ),
                  ),

                  // Konten BLoC di atas background
                  BlocBuilder<ProgresBloc, ProgresState>(
                    builder: (context, state) {
                      if (state is ProgresLoading || state is ProgresInitial) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFF229EFF),
                          ),
                        );
                      }
                      if (state is ProgresError) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              'Gagal memuat data: ${state.error}',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: const Color(0xFFE32525),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      }
                      if (state is ProgresLoaded) {
                        final list = state.list;
                        if (list.isEmpty) {
                          return Center(
                            child: Text(
                              'Belum ada data progres',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: const Color(0xFF757575),
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          );
                        }

                        return ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
                          itemCount: list.length,
                          itemBuilder: (context, index) {
                            return _ProgressCard(
                              item: list[index],
                              formatTanggal: _formatTanggal,
                            );
                          },
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Card Progress ─────────────────────────────────────────────────────────────
class _ProgressCard extends StatelessWidget {
  final ProgresModel item;
  final String Function(String?) formatTanggal;

  const _ProgressCard({
    required this.item,
    required this.formatTanggal,
  });

  @override
  Widget build(BuildContext context) {
    final persen = item.persentase;

    final today = DateTime.now();
    final todayStr =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    final isToday = item.tanggal == todayStr;
    final judulCard = isToday ? 'Progress Hari Ini' : 'Progress Harian';
    final tanggalKecil = formatTanggal(item.tanggal);

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      height: 155,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned.fill(
            child: Container(
              padding: const EdgeInsets.fromLTRB(18, 12, 16, 12),
              decoration: BoxDecoration(
                color: const Color(0xFF229EFF),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFFFFCB33),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF229EFF).withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 4,
                              children: [
                                Text(
                                  judulCard,
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  '($tanggalKecil)',
                                  style: GoogleFonts.poppins(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w400,
                                    color: Colors.white.withValues(alpha: 0.7),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${item.selesai}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 34,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFFFFCB33),
                                    height: 1,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 3),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Dari ${item.total}',
                                        style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.white
                                              .withValues(alpha: 0.9),
                                        ),
                                      ),
                                      Text(
                                        'selesai',
                                        style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.white
                                              .withValues(alpha: 0.9),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      SvgPicture.asset(
                        'assets/icons/logo_white.svg',
                        width: 46,
                        height: 46,
                      ),
                    ],
                  ),

                  const Spacer(),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: persen,
                      minHeight: 10,
                      backgroundColor: Colors.white.withValues(alpha: 0.3),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFFFFCB33),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            bottom: 6,
            left: _maskotLeft(context, persen),
            child: IgnorePointer(
              child: Image.asset(
                'assets/images/gambar7.png',
                height: 56,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Hitung posisi left maskot berdasarkan progress (persentase)
  /// Maskot bergerak dari kiri ke kanan mengikuti ujung progress bar
  double _maskotLeft(BuildContext context, double persen) {
    // Lebar card = lebar layar - padding kiri kanan (16+16) - padding internal (18+16)
    final screenWidth = MediaQuery.of(context).size.width;
    const horizontalPadding = 32.0; // padding list kiri + kanan
    const cardInternalPadding = 34.0; // padding dalam card kiri + kanan
    const maskotWidth = 40.0; // setengah lebar gambar agar terpusat di ujung bar
    final barWidth = screenWidth - horizontalPadding - cardInternalPadding;
    final pos = (barWidth * persen.clamp(0.0, 1.0)) - maskotWidth +
        horizontalPadding / 2 +
        cardInternalPadding / 2;
    return pos.clamp(16.0, screenWidth - horizontalPadding - maskotWidth);
  }
}
