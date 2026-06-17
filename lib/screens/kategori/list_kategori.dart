import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fokusin_app1/blocs/timer_session/timer_session_cubit.dart';
import 'package:fokusin_app1/blocs/tugas/tugas_bloc.dart';
import 'package:fokusin_app1/blocs/tugas/tugas_event.dart';
import 'package:fokusin_app1/blocs/tugas/tugas_state.dart';
import 'package:fokusin_app1/screens/kategori/kelola_kategori_page.dart';
import 'package:fokusin_app1/services/notification_service.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fokusin_app1/screens/home/home_screen.dart';
import 'package:fokusin_app1/models/tugas_model.dart';
import 'tambah_list_bottom_sheet.dart';
import 'tugas_item.dart';

class KategoriList extends StatefulWidget {
  final int kategoriId;
  final String namaKategori;
  final Color warnaKategori;

  const KategoriList({
    Key? key,
    required this.kategoriId,
    required this.namaKategori,
    required this.warnaKategori,
  }) : super(key: key);

  @override
  State<KategoriList> createState() => _KategoriListState();
}

class _KategoriListState extends State<KategoriList> {
  List<TugasModel> daftarTugas = [];
  int? indeksTugasTerpilih;

  @override
  void initState() {
    super.initState();
    context.read<TugasBloc>().add(LoadTugas());
  }

  String _formatTanggalBuatHeader(DateTime date) {
    final List<String> hari = [
      'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'
    ];
    final List<String> bulan = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    return '${hari[date.weekday - 1]}, ${date.day} ${bulan[date.month - 1]}';
  }

  String _formatSubtitleTugas(TugasModel tugas) {
    String info = "";
    if (tugas.tenggatWaktu != null) {
      final dt = DateTime.tryParse(tugas.tenggatWaktu!);
      if (dt != null) {
        final m = dt.minute.toString().padLeft(2, '0');
        info += "${dt.hour}:$m WIB";
      }
    } else {
      info += "--:-- WIB";
    }
    if (tugas.durasiMenit != null && tugas.durasiMenit! > 0) {
      info += ", ${tugas.durasiMenit}:00min";
    }
    return info;
  }

  DateTime? _parseTanggalTugas(TugasModel tugas) {
    if (tugas.tenggatWaktu != null) {
      return DateTime.tryParse(tugas.tenggatWaktu!);
    }
    return null;
  }

  void _showHapusDialog(BuildContext context, TugasModel tugas) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            width: 320,
            decoration: BoxDecoration(
              color: const Color(0xFFFFFDF5),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFF229EFF), width: 2),
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Kamu ingin menghapus list ini?',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF141414),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          height: 46,
                          decoration: BoxDecoration(
                            color: const Color(0xFF626262),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: const Color(0xFFA7D8FF),
                              width: 2,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              'Batal',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                          context.read<TugasBloc>().add(DeleteTugas(tugas.id));
                        },
                        child: Container(
                          height: 46,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE32525),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: const Color(0xFFFFCB33),
                              width: 2,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              'Hapus',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showMulaiTugasDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            width: 340,
            decoration: BoxDecoration(
              color: const Color(0xFFFFFDF5),
              borderRadius: BorderRadius.circular(24),
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        'Yakin ingin memulai tugas ini?',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFFE32525),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Image.asset(
                      'assets/images/logo_kelola.png',
                      height: 45,
                      width: 45,
                      fit: BoxFit.contain,
                      errorBuilder: (c, o, s) =>
                          const SizedBox(width: 45, height: 45),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Divider(color: Color(0xFF929292), thickness: 1),
                const SizedBox(height: 12),
                Text(
                  'Setelah sesi dimulai, aplikasi akan terkunci hingga timer selesai atau sesi dibatalkan',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: const Color(0xFF141414),
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          height: 46,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE32525),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: const Color(0xFFA7D8FF),
                              width: 2,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              'Kembali',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          final tugas = daftarTugas[indeksTugasTerpilih!];
                          context
                              .read<TimerSessionCubit>()
                              .setTask(
                                tugas.id,
                                tugas.judul,
                                widget.namaKategori,
                                durationSeconds: (tugas.durasiMenit ?? 0) * 60,
                              );
                          Navigator.pop(context);
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const HomeScreen(),
                            ),
                            (route) => false,
                          );
                        },
                        child: Container(
                          height: 46,
                          decoration: BoxDecoration(
                            color: const Color(0xFF229EFF),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: const Color(0xFFFFCB33),
                              width: 2,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              'Mulai Sekarang',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showTambahListPanel(BuildContext context) async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: const TambahListBottomSheet(),
        );
      },
    );

    if (result != null && mounted) {
      final data = result as Map<String, dynamic>;
      final nama = data['nama'] as String? ?? '';
      final selectedDate = data['tanggal'] as DateTime?;
      final selectedTime = data['jam'] as TimeOfDay?;
      final selectedDuration = data['durasi'] as Duration?;
      final isRepeat = data['isRepeat'] as bool? ?? false;

      String? tenggatWaktu;
      if (selectedDate != null && selectedTime != null) {
        final dt = DateTime(
          selectedDate.year,
          selectedDate.month,
          selectedDate.day,
          selectedTime.hour,
          selectedTime.minute,
        );
        tenggatWaktu = dt.toIso8601String();
      }

      final tugas = TugasModel(
        id: 0,
        kategoriId: widget.kategoriId,
        judul: nama,
        status: 'pending',
        tenggatWaktu: tenggatWaktu,
        durasiMenit: selectedDuration?.inMinutes,
        pengulangan: isRepeat,
      );

      context.read<TugasBloc>().add(CreateTugas(tugas));

      if (tenggatWaktu != null) {
        final waktuTugas = DateTime.tryParse(tenggatWaktu);
        if (waktuTugas != null) {
          NotificationService.instance.scheduleTaskReminder(
            id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
            title: widget.namaKategori,
            body: isRepeat
                ? 'Waktunya: $nama (setiap hari)'
                : 'Waktunya: $nama',
            scheduledDate: waktuTugas,
            repeating: isRepeat,
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TugasBloc, TugasState>(
      listener: (context, state) {
        if (state is TugasLoaded) {
          setState(() {
            daftarTugas = state.list
                .where((t) => t.kategoriId == widget.kategoriId)
                .toList();
          });
        } else if (state is TugasError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Error: ${state.error}',
                style: GoogleFonts.poppins(fontSize: 13),
              ),
              behavior: SnackBarBehavior.floating,
              backgroundColor: const Color(0xFFE32525),
            ),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: const Color(0xFFFFF8E4),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerFloat,
          floatingActionButton: Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: FloatingActionButton(
              onPressed: () {
                if (indeksTugasTerpilih != null) {
                  final t = daftarTugas[indeksTugasTerpilih!];
                  if (t.isSelesai) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Tugas sudah selesai, tidak bisa dimulai ulang',
                          style: GoogleFonts.poppins(fontSize: 13),
                        ),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: const Color(0xFF626262),
                      ),
                    );
                    return;
                  }
                  _showMulaiTugasDialog(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Pilih salah satu list tugas terlebih dahulu untuk dimulai!',
                        style: GoogleFonts.poppins(fontSize: 13),
                      ),
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: const Color(0xFF626262),
                    ),
                  );
                }
              },
              backgroundColor: const Color(0xFF229EFF),
              shape: const CircleBorder(),
              elevation: 4,
              child: SvgPicture.asset(
                'assets/icons/pemutar_video.svg',
                width: 24,
                height: 24,
              ),
            ),
          ),
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding:
                      const EdgeInsets.only(top: 25, left: 16, right: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const KelolaKategoriPage(),
                                ),
                                (route) => false,
                              );
                            },
                            child: SizedBox(
                              width: 44,
                              child: Center(
                                child: SvgPicture.asset(
                                  'assets/icons/arrow_back_blue.svg',
                                  width: 28,
                                  height: 28,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            widget.namaKategori,
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF141414),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: () => _showTambahListPanel(context),
                        child: SizedBox(
                          width: double.infinity,
                          height: 85,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Positioned(
                                bottom: 0,
                                left: 0,
                                right: 0,
                                child: Container(
                                  height: 58,
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    borderRadius:
                                        BorderRadius.circular(36),
                                    border: Border.all(
                                      color: const Color(0xFFFFCB33),
                                      width: 2,
                                    ),
                                  ),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF229EFF),
                                      borderRadius:
                                          BorderRadius.circular(34),
                                    ),
                                    padding:
                                        const EdgeInsets.only(right: 16),
                                    child: Row(
                                      children: [
                                        SizedBox(
                                          width: 40,
                                          child: Center(
                                            child: SvgPicture.asset(
                                              'assets/icons/Vector 1.svg',
                                              width: 20,
                                              height: 20,
                                              colorFilter:
                                                  const ColorFilter.mode(
                                                Color(0xFFFFCB33),
                                                BlendMode.srcIn,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Text(
                                          'Tambahkan List',
                                          style: GoogleFonts.poppins(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                right: 12,
                                bottom: 0,
                                child: Image.asset(
                                  'assets/images/logo_kelola.png',
                                  height: 80,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Divider(
                    color: Color(0xFF929292), thickness: 1, height: 1),
                Expanded(
                  child: state is TugasLoading
                      ? const Center(child: CircularProgressIndicator())
                      : daftarTugas.isEmpty
                          ? _buildEmptyState()
                          : _buildDynamicTaskList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Opacity(
        opacity: 0.6,
        child: SizedBox(
          width: 201,
          height: 221,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Image.asset(
                  'assets/images/logo_list.png',
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Belum ada List nih, ayo isi!',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: const Color(0xFF141414),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRepeatSeparator() {
    return Container(
      width: double.infinity,
      height: 34,
      decoration: BoxDecoration(
        color: const Color(0xFF229EFF),
        borderRadius: BorderRadius.circular(26),
      ),
      padding: const EdgeInsets.only(
        top: 4,
        right: 14,
        bottom: 4,
        left: 14,
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            'Pengulangan setiap hari',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildTaskSectionWidgets(List<TugasModel> tugasList) {
    Map<String, List<TugasModel>> grup = {};
    for (var tugas in tugasList) {
      final tgl = _parseTanggalTugas(tugas) ?? DateTime.now();
      String key = _formatTanggalBuatHeader(tgl);
      grup.putIfAbsent(key, () => []);
      grup[key]!.add(tugas);
    }

    List<Widget> widgets = [];
    List<String> headers = grup.keys.toList();
    for (int i = 0; i < headers.length; i++) {
      String teksTanggal = headers[i];
      List<TugasModel> listTugas = grup[teksTanggal]!;

      widgets.add(
        Padding(
          padding: EdgeInsets.only(
            bottom: 12,
            top: i == 0 ? 0 : 20,
          ),
          child: Text(
            teksTanggal,
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF141414),
            ),
          ),
        ),
      );

      for (var tugas in listTugas) {
        int indeksAsli = daftarTugas.indexOf(tugas);
        bool apakahTerpilih = indeksTugasTerpilih == indeksAsli;

        final tgl = _parseTanggalTugas(tugas) ?? DateTime.now();
        final jam = tugas.tenggatWaktu != null
            ? DateTime.tryParse(tugas.tenggatWaktu!)
            : null;
        DateTime waktuLogikaTugas;
        if (jam != null) {
          waktuLogikaTugas = jam;
        } else {
          waktuLogikaTugas = DateTime(
            tgl.year, tgl.month, tgl.day, 0, 0,
          );
        }

        bool isSelesai = tugas.isSelesai;
        bool isTerlewat =
            DateTime.now().isAfter(waktuLogikaTugas) && !isSelesai;

        widgets.add(
          TugasItem(
            namaTugas: tugas.judul,
            infoWaktu: _formatSubtitleTugas(tugas),
            apakahTerpilih: apakahTerpilih,
            isRepeat: false,
            isSelesai: isSelesai,
            isTerlewat: isTerlewat,
            onTap: () {
              if (isSelesai) return;
              setState(() {
                if (indeksTugasTerpilih == indeksAsli) {
                  indeksTugasTerpilih = null;
                } else {
                  indeksTugasTerpilih = indeksAsli;
                }
              });
            },
            onToggleSelesai: () {
              context
                  .read<TugasBloc>()
                  .add(ToggleTugasSelesai(tugas.id));
              NotificationService.instance.showTaskCompleted(
                id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
                kategori: widget.namaKategori,
                namaTugas: tugas.judul,
              );
            },
            onHapus: () {
              _showHapusDialog(context, tugas);
            },
          ),
        );
      }
    }
    return widgets;
  }

  Widget _buildDynamicTaskList() {
    List<TugasModel> normalTugas = [];
    List<TugasModel> repeatTugas = [];
    for (var tugas in daftarTugas) {
      if (tugas.pengulangan == true) {
        repeatTugas.add(tugas);
      } else {
        normalTugas.add(tugas);
      }
    }

    List<Widget> allWidgets = [];

    if (normalTugas.isNotEmpty) {
      allWidgets.addAll(_buildTaskSectionWidgets(normalTugas));
    }

    if (repeatTugas.isNotEmpty) {
      allWidgets.add(const SizedBox(height: 10));
      allWidgets.add(_buildRepeatSeparator());
      allWidgets.add(const SizedBox(height: 10));
      for (var tugas in repeatTugas) {
        int indeksAsli = daftarTugas.indexOf(tugas);
        bool apakahTerpilih = indeksTugasTerpilih == indeksAsli;

        final tgl = _parseTanggalTugas(tugas) ?? DateTime.now();
        final jam = tugas.tenggatWaktu != null
            ? DateTime.tryParse(tugas.tenggatWaktu!)
            : null;
        DateTime waktuLogikaTugas;
        if (jam != null) {
          waktuLogikaTugas = jam;
        } else {
          waktuLogikaTugas = DateTime(
            tgl.year, tgl.month, tgl.day, 0, 0,
          );
        }

        bool isSelesai = tugas.isSelesai;
        bool isTerlewat;
        bool isMenunggu = false;

        if (jam != null) {
          final satuJamSebelum =
              waktuLogikaTugas.subtract(const Duration(hours: 1));
          if (DateTime.now().isBefore(satuJamSebelum)) {
            isMenunggu = true;
            isSelesai = false;
            isTerlewat = false;
          } else {
            isTerlewat =
                DateTime.now().isAfter(waktuLogikaTugas) && !isSelesai;
          }
        } else {
          isTerlewat =
              DateTime.now().isAfter(waktuLogikaTugas) && !isSelesai;
        }

        allWidgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TugasItem(
              namaTugas: tugas.judul,
              infoWaktu: _formatSubtitleTugas(tugas),
              apakahTerpilih: apakahTerpilih,
              isRepeat: true,
              isSelesai: isSelesai,
              isTerlewat: isTerlewat,
              isMenunggu: isMenunggu,
              onTap: () {
                if (isSelesai || isMenunggu) return;
                setState(() {
                  if (indeksTugasTerpilih == indeksAsli) {
                    indeksTugasTerpilih = null;
                  } else {
                    indeksTugasTerpilih = indeksAsli;
                  }
                });
              },
              onToggleSelesai: () {
                context
                    .read<TugasBloc>()
                    .add(ToggleTugasSelesai(tugas.id));
                NotificationService.instance.showTaskCompleted(
                  id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
                  kategori: widget.namaKategori,
                  namaTugas: tugas.judul,
                );
              },
              onHapus: () {
                _showHapusDialog(context, tugas);
              },
            ),
          ),
        );
      }
    }

    return ListView(
      padding: const EdgeInsets.only(
          left: 16, right: 16, top: 20, bottom: 90),
      children: allWidgets,
    );
  }
}
