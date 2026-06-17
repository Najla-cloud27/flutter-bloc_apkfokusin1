import 'dart:io';
import 'dart:ui';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:fokusin_app1/blocs/auth/auth_bloc.dart';
import 'package:fokusin_app1/blocs/auth/auth_event.dart';
import 'package:fokusin_app1/blocs/auth/auth_state.dart';
import 'package:fokusin_app1/data/repositories/auth_repository.dart';
import 'package:fokusin_app1/models/user_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _nameController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  bool _isUploadingPhoto = false;

  static const int _minNameLength = 3;

  static const Color _bgColor = Color(0xFFFDF7E7);
  static const Color _cardColor = Color(0xFFFDF7E7);
  static const Color _textColor = Color(0xFF2D2D2D);
  static const Color _blueColor = Color(0xFF2574B2);

  List<BoxShadow> get _cardShadow => [
        BoxShadow(
          color: _blueColor.withValues(alpha: 0.12),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ];

  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      _nameController.text = authState.user.name;
    }
    _nameController.addListener(_onNameChanged);
  }

  void _onNameChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _nameController.removeListener(_onNameChanged);
    _nameController.dispose();
    super.dispose();
  }

  UserModel? _getUserFromState(AuthState state) {
    if (state is Authenticated) return state.user;
    if (state is ProfileUpdateLoading) return state.user;
    if (state is ProfileUpdateSuccess) return state.user;
    if (state is ProfileUpdateFailure) return state.user;
    return null;
  }

  bool _canSave(String currentName, bool isLoading) {
    if (isLoading || _isUploadingPhoto) return false;
    final text = _nameController.text.trim();
    if (text.isEmpty) return false;
    if (text.length < _minNameLength) return false;
    if (text == currentName) return false;
    return true;
  }

  Future<void> _pickAndUploadPhoto() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 80,
    );

    if (image == null || !mounted) return;

    setState(() => _isUploadingPhoto = true);

    try {
      final repo = context.read<AuthBloc>().repository;
      final bytes = await image.readAsBytes();
      final updatedUser = await repo.uploadAvatar(bytes, image.name);
      if (!mounted) return;
      context.read<AuthBloc>().add(UserUpdated(updatedUser));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Foto berhasil diperbarui',
            style: GoogleFonts.poppins(fontSize: 13),
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      print('=== UPLOAD ERROR ===');
      print(e);
      print('====================');
      
      String errorMsg = e.toString();
      if (e is DioException && e.response != null) {
        errorMsg = 'PESAN DARI SERVER:\n\n${e.response?.data}';
      }
      
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Detail Error'),
          content: SingleChildScrollView(
            child: Text(errorMsg),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } finally {
      if (mounted) setState(() => _isUploadingPhoto = false);
    }
  }

  void _showAvatarOptions(BuildContext context, UserModel? user) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFFDF7E7),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Foto Profil',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: _textColor,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading:
                  const Icon(Icons.photo_library_outlined, color: _blueColor),
              title: Text('Pilih dari galeri',
                  style: GoogleFonts.poppins(fontSize: 14)),
              onTap: () {
                Navigator.pop(ctx);
                _pickAndUploadPhoto();
              },
            ),
            if (user?.avatar != null && user!.avatar!.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: Text('Hapus foto',
                    style: GoogleFonts.poppins(fontSize: 14)),
                onTap: () {
                  Navigator.pop(ctx);
                  context
                      .read<AuthBloc>()
                      .add(UpdateProfileRequested(avatarUrl: ''));
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          current is ProfileUpdateSuccess ||
          current is ProfileUpdateFailure ||
          current is Authenticated,
      listener: (context, state) {
        if (state is ProfileUpdateSuccess) {
          _nameController.text = state.user.name;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Profil berhasil disimpan',
                style: GoogleFonts.poppins(fontSize: 13),
              ),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );
          final navigator = Navigator.of(context);
          Future.delayed(const Duration(milliseconds: 400), () {
            navigator.pop();
          });
        } else if (state is ProfileUpdateFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Gagal menyimpan: ${state.error}',
                style: GoogleFonts.poppins(fontSize: 13),
              ),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      builder: (context, authState) {
        final user = _getUserFromState(authState);
        final currentName = user?.name ?? '';
        final userEmail = user?.email ?? '';
        
        // Perbaiki URL avatar jika backend hanya mengembalikan nama file/path relatif
        String? userAvatar = user?.avatar;
        if (userAvatar != null && userAvatar.isNotEmpty) {
          if (!userAvatar.startsWith('http')) {
            if (userAvatar.startsWith('/')) {
              userAvatar = 'http://fokusin.najlahaura.my.id$userAvatar';
            } else if (userAvatar.contains('storage/')) {
              userAvatar = 'http://fokusin.najlahaura.my.id/$userAvatar';
            } else {
              userAvatar = 'http://fokusin.najlahaura.my.id/storage/$userAvatar';
            }
          }
        }
        
        final bool isLoading = authState is ProfileUpdateLoading;
        final bool canSave = _canSave(currentName, isLoading);

        return Scaffold(
          backgroundColor: _bgColor,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: SvgPicture.asset(
                'assets/icons/arrow_back_blue.svg',
                width: 24,
                height: 24,
              ),
              onPressed: () => context.pop(),
            ),
            title: Text(
              'Profil',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: _textColor,
              ),
            ),
            centerTitle: false,
          ),
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 320,
                  width: double.infinity,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        top: 80,
                        left: 0,
                        right: 0,
                        child: ImageFiltered(
                          imageFilter: ImageFilter.blur(
                            sigmaX: 40,
                            sigmaY: 40,
                            tileMode: TileMode.decal,
                          ),
                          child: CustomPaint(
                            size: Size(
                                MediaQuery.of(context).size.width, 180),
                            painter: _AuraPainter(),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 60,
                        child: GestureDetector(
                          onTap: () => _showAvatarOptions(context, user),
                          child: SizedBox(
                            width: 140,
                            height: 140,
                            child: Stack(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: Colors.white, width: 3),
                                  ),
                                  child: CircleAvatar(
                                    radius: 66,
                                    backgroundImage: userAvatar != null &&
                                            userAvatar.isNotEmpty
                                        ? NetworkImage(userAvatar.contains('?') 
                                            ? '$userAvatar&v=${DateTime.now().millisecondsSinceEpoch}'
                                            : '$userAvatar?v=${DateTime.now().millisecondsSinceEpoch}')
                                            as ImageProvider
                                        : const AssetImage(
                                            'assets/images/profil.png'),
                                    onBackgroundImageError: (exception, stackTrace) {
                                      print('Gagal memuat foto dari URL: $userAvatar');
                                      print('Error: $exception');
                                    },
                                    child: (userAvatar == null || userAvatar.isEmpty) 
                                        ? null 
                                        : const SizedBox(), // Agar warna pink/background default tertutup
                                  ),
                                ),
                                if (_isUploadingPhoto)
                                  Positioned.fill(
                                    child: Container(
                                      decoration: const BoxDecoration(
                                        color: Colors.black26,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Center(
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                Positioned(
                                  bottom: 4,
                                  right: 4,
                                  child: Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: _blueColor,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                          color: Colors.white, width: 2),
                                    ),
                                    child: const Icon(
                                      Icons.camera_alt_outlined,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Row(
                    children: [
                      Image.asset(
                        'assets/images/gambar6.png',
                        width: 28,
                        height: 28,
                        errorBuilder: (context, error, stack) =>
                            const Icon(Icons.settings_outlined,
                                color: _blueColor, size: 24),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Edit Profil',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: _textColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: _cardColor,
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                        color: _blueColor.withValues(alpha: 0.25),
                        width: 1.2,
                      ),
                      boxShadow: _cardShadow,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 22.0, vertical: 14.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _nameController,
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: _textColor,
                              ),
                              maxLength: 50,
                              decoration: InputDecoration(
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                                border: InputBorder.none,
                                counterText: '',
                                hintText:
                                    'Minimal $_minNameLength karakter',
                                hintStyle: GoogleFonts.poppins(
                                  fontSize: 14,
                                  color: _textColor.withValues(alpha: 0.35),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          SvgPicture.asset(
                            'assets/icons/mingcute_pencil.svg',
                            width: 20,
                            height: 20,
                            colorFilter: const ColorFilter.mode(
                              _blueColor,
                              BlendMode.srcIn,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: _cardColor,
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                        color: _blueColor.withValues(alpha: 0.25),
                        width: 1.2,
                      ),
                      boxShadow: _cardShadow,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 22.0, vertical: 16.0),
                      child: Row(
                        children: [
                          const Icon(Icons.email_outlined,
                              color: Color(0xFF9E9E9E), size: 18),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              userEmail.isNotEmpty
                                  ? userEmail
                                  : 'email tidak tersedia',
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w400,
                                color: userEmail.isNotEmpty
                                    ? const Color(0xFF9E9E9E)
                                    : const Color(0xFFBDBDBD),
                                fontStyle: userEmail.isEmpty
                                    ? FontStyle.italic
                                    : FontStyle.normal,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: canSave
                            ? const Color(0xFF229EFF)
                            : const Color(0xFFB0B0B0),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(30),
                          onTap: (canSave && user != null)
                              ? () {
                                  final newName =
                                      _nameController.text.trim();
                                  context.read<AuthBloc>().add(
                                        UpdateProfileRequested(
                                            name: newName),
                                      );
                                }
                              : null,
                          child: Center(
                            child: isLoading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2.5,
                                    ),
                                  )
                                : Text(
                                    'Simpan',
                                    style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AuraPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF2574B2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 110
      ..strokeCap = StrokeCap.round;

    final path = Path();
    path.moveTo(-100, 20);
    path.quadraticBezierTo(
      size.width / 2,
      size.height * 1.8,
      size.width + 100,
      20,
    );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
