import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fokusin_app1/blocs/kategori/kategori_bloc.dart';
import 'package:fokusin_app1/blocs/kategori/kategori_event.dart';
import 'package:fokusin_app1/models/kategori_model.dart';

class EditKategori extends StatefulWidget {
  final int? id;
  final String namaKategori;
  final Color warnaKategori;

  const EditKategori({
    super.key,
    this.id,
    required this.namaKategori,
    required this.warnaKategori,
  });

  @override
  State<EditKategori> createState() => _EditKategoriState();
}

class _EditKategoriState extends State<EditKategori> {
  late TextEditingController _namaController;
  final List<Color> categoryColors = [
    const Color(0xFFF16E96),
    const Color(0xFFFC9390),
    const Color(0xFFAB82A4),
    const Color(0xFF7759A3),
    const Color(0xFF76BBC0),
    const Color(0xFF899064),
    const Color(0xFFDB3E8D),
    const Color(0xFFFFAFEC),
    const Color(0xFFF5C45D),
    const Color(0xFF66A4ED),
    const Color(0xFFA609F0),
    const Color(0xFF000180),
    const Color(0xFF006EE9),
    const Color(0xFF83E7FF),
    const Color(0xFFD1FFA4),
    const Color(0xFFB1C228),
    const Color(0xFF535C1D),
    const Color(0xFFFA6B41),
    const Color(0xFFFC3C31),
    const Color(0xFFFE8616),
    const Color(0xFFA7FE3D),
    const Color(0xFF00B6FF),
    const Color(0xFF2B6B6D),
    const Color(0xFF7B46F8),
  ];

  late int selectedColorIndex;

  String _colorToHex(Color c) {
    return '#${c.value.toRadixString(16).substring(2).toUpperCase()}';
  }

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(text: widget.namaKategori);
    selectedColorIndex = categoryColors.indexOf(widget.warnaKategori);
    if (selectedColorIndex == -1) selectedColorIndex = 0;
  }

  @override
  void dispose() {
    _namaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.4),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                FocusScope.of(context).unfocus();
                Navigator.pop(context);
              },
              child: Container(color: Colors.transparent),
            ),
          ),
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 30),
                padding: const EdgeInsets.only(
                  top: 40,
                  left: 24,
                  right: 24,
                  bottom: 24,
                ),
                decoration: const BoxDecoration(
                  color: Color(0xFFFFF8E4),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF229EFF),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Nama kategori',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          TextField(
                            controller: _namaController,
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 16,
                            ),
                            cursorColor: Colors.white,
                            decoration: InputDecoration(
                              hintText: 'Tugas Sekolah',
                              hintStyle: GoogleFonts.poppins(
                                color: Colors.white70,
                                fontSize: 16,
                              ),
                              contentPadding:
                                  const EdgeInsets.symmetric(vertical: 8),
                              enabledBorder: const UnderlineInputBorder(
                                borderSide:
                                    BorderSide(color: Colors.white, width: 1),
                              ),
                              focusedBorder: const UnderlineInputBorder(
                                borderSide:
                                    BorderSide(color: Colors.white, width: 2),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF229EFF),
                        borderRadius: BorderRadius.circular(7),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0xFFFFE085),
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        'Pilih Warna',
                        style: GoogleFonts.poppins(
                          color: Color(0xFFFFF8E4),
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 6,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        childAspectRatio: 1.0,
                      ),
                      itemCount: categoryColors.length,
                      itemBuilder: (context, index) {
                        final color = categoryColors[index];
                        final isSelected = selectedColorIndex == index;
                        return GestureDetector(
                          onTap: () {
                            setState(() => selectedColorIndex = index);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius:
                                  BorderRadius.circular(isSelected ? 16 : 8),
                              border: isSelected
                                  ? Border.all(
                                      color: Colors.black87, width: 3)
                                  : null,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 32),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF626262),
                              padding:
                                  const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                                side: const BorderSide(
                                  color: Color(0xFF7AC5FF),
                                  width: 2,
                                ),
                              ),
                              elevation: 0,
                            ),
                            child: Text(
                              'Batal',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              final nama = _namaController.text.trim();
                              if (nama.isEmpty) return;
                              if (widget.id != null) {
                                context.read<KategoriBloc>().add(UpdateKategori(
                                      widget.id!,
                                      KategoriModel(
                                        id: widget.id!,
                                        namaKategori: nama,
                                        warna: _colorToHex(
                                            categoryColors[selectedColorIndex]),
                                      ),
                                    ));
                              }
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF229EFF),
                              padding:
                                  const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                                side: const BorderSide(
                                  color: Color(0xFFFFCB33),
                                  width: 2,
                                ),
                              ),
                              elevation: 0,
                            ),
                            child: Text(
                              'Selesai',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
              Positioned(
                top: 0,
                child: Container(
                  width: 60,
                  height: 60,
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Color(0xFF229EFF),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFFFFE085),
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: SvgPicture.asset(
                      'assets/icons/logo_white.svg',
                      width: 32,
                      height: 38,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
