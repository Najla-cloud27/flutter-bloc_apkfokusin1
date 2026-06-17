import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:fokusin_app1/blocs/kategori/kategori_bloc.dart';
import 'package:fokusin_app1/blocs/kategori/kategori_event.dart';
import 'package:fokusin_app1/blocs/kategori/kategori_state.dart';
import 'package:fokusin_app1/drawer/custom_sidebar_kategori.dart';
import 'package:fokusin_app1/screens/kategori/edit_kategori.dart';
import 'package:fokusin_app1/screens/kategori/list_kategori.dart';
import 'package:fokusin_app1/screens/kategori/tambah_kategori_tugas.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fokusin_app1/models/kategori_model.dart';

class KelolaKategoriPage extends StatefulWidget {
  const KelolaKategoriPage({Key? key}) : super(key: key);

  @override
  State<KelolaKategoriPage> createState() => _KelolaKategoriPageState();
}

class _KelolaKategoriPageState extends State<KelolaKategoriPage> {
  int _selectedIndex = 1;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    context.read<KategoriBloc>().add(LoadKategori());
  }

  Color _parseColor(String hex) {
    hex = hex.replaceAll('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    return Color(int.parse(hex, radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E4),
      drawer: CustomSidebarKategori(
        selectedIndex: _selectedIndex,
        onItemSelected: (index) {
          setState(() => _selectedIndex = index);
          if (index == 0) {
            context.go('/home');
          }
        },
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          onPressed: () => setState(() => _isEditing = !_isEditing),
          backgroundColor: const Color(0xFFFFF8E4),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          icon: SvgPicture.asset(
            'assets/icons/mingcute_pencil.svg',
            width: 20,
            height: 20,
            colorFilter: const ColorFilter.mode(
              Color(0xFF229EFF),
              BlendMode.srcIn,
            ),
          ),
          label: Text(
            _isEditing ? 'Selesai' : 'Edit',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF229EFF),
            ),
          ),
        ),
      ),
      body: Builder(
        builder: (context) {
          return SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(
                      top: 25, left: 16, right: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () =>
                                Scaffold.of(context).openDrawer(),
                            child: SizedBox(
                              width: 44,
                              child: Center(
                                child: SvgPicture.asset(
                                  'assets/icons/logo_panah.svg',
                                  width: 28,
                                  height: 28,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Kelola Kategori',
                            style: GoogleFonts.poppins(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF141414),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const TambahKategoriTugas(),
                            ),
                          );
                        },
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
                                  padding:
                                      const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    borderRadius:
                                        BorderRadius.circular(36),
                                    border: Border.all(
                                      color:
                                          const Color(0xFFFFCB33),
                                      width: 2,
                                    ),
                                  ),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color:
                                          const Color(0xFF229EFF),
                                      borderRadius:
                                          BorderRadius.circular(34),
                                    ),
                                    padding:
                                        const EdgeInsets.only(
                                            right: 16),
                                    child: Row(
                                      children: [
                                        SizedBox(
                                          width: 40,
                                          child: Center(
                                            child: SvgPicture.asset(
                                              'assets/icons/Vector 1.svg',
                                              width: 20,
                                              height: 20,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Text(
                                          'Tambahkan Kategori',
                                          style:
                                              GoogleFonts.poppins(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight:
                                                FontWeight.w600,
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
                  color: Color(0xFF929292),
                  thickness: 1,
                  height: 1,
                ),
                Expanded(
                  child: BlocBuilder<KategoriBloc, KategoriState>(
                    builder: (context, state) {
                      if (state is KategoriLoading) {
                        return const Center(
                            child: CircularProgressIndicator());
                      }
                      if (state is KategoriError) {
                        return Center(
                          child: Text(state.error),
                        );
                      }
                      if (state is KategoriLoaded &&
                          state.list.isEmpty) {
                        return Center(
                          child: Text(
                            'Belum ada kategori',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: const Color(0xFF141414),
                            ),
                          ),
                        );
                      }
                      final list = state is KategoriLoaded
                          ? state.list
                          : <KategoriModel>[];

                      return Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: GridView.builder(
                          itemCount: list.length,
                          gridDelegate:
                              const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 130,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 16,
                            childAspectRatio: 96 / 95,
                          ),
                          itemBuilder: (context, index) {
                            final item = list[index];
                            final warna = _parseColor(item.warna);

                            return GestureDetector(
                              onTap: () {
                                if (_isEditing) {
                                  Navigator.push(
                                    context,
                                    PageRouteBuilder(
                                      opaque: false,
                                      transitionDuration:
                                          const Duration(milliseconds: 250),
                                      pageBuilder: (context, _, __) =>
                                          EditKategori(
                                        id: item.id,
                                        namaKategori: item.namaKategori,
                                        warnaKategori: warna,
                                      ),
                                    ),
                                  );
                                } else {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => KategoriList(
                                        kategoriId: item.id,
                                        namaKategori: item.namaKategori,
                                        warnaKategori: warna,
                                      ),
                                    ),
                                  );
                                }
                              },
                              child: Stack(
                                children: [
                                  Positioned.fill(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFFF8E4),
                                        borderRadius:
                                            BorderRadius.circular(10),
                                        border:
                                            Border.all(color: warna, width: 2),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black
                                                .withValues(alpha: 0.05),
                                            blurRadius: 6,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(10),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            // Maskot 45x45
                                            SizedBox(
                                              width: 65,
                                              height: 65,
                                              child: Image.asset(
                                                'assets/images/gambar6.png',
                                                fit: BoxFit.contain,
                                              ),
                                            ),
                                            // Judul di bawah dalam card
                                            Text(
                                              item.namaKategori,
                                              textAlign: TextAlign.center,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.poppins(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600,
                                                color: const Color(0xFF141414),
                                                height: 1.2,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (_isEditing)
                                    Positioned(
                                      top: 8,
                                      left: 8,
                                      child: Container(
                                        width: 18,
                                        height: 18,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.white,
                                          border: Border.all(
                                            color: const Color(0xFF141414),
                                            width: 1.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
