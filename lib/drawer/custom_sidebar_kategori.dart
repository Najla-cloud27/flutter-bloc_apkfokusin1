import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:fokusin_app1/blocs/auth/auth_bloc.dart';
import 'package:fokusin_app1/blocs/auth/auth_event.dart';
import 'package:fokusin_app1/blocs/auth/auth_state.dart';

class CustomSidebarKategori extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;

  const CustomSidebarKategori({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  static const String _fallbackAvatar = 'assets/images/profil.png';

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFFFFF8E4),
      elevation: 0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 63),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) {
                    final String userName;
                    final String userEmail;
                    final String? avatarUrl;

                    if (state is Authenticated) {
                      userName = state.user.name;
                      userEmail = state.user.email;
                      avatarUrl = state.user.avatar;
                    } else if (state is ProfileUpdateLoading) {
                      userName = state.user.name;
                      userEmail = state.user.email;
                      avatarUrl = state.user.avatar;
                    } else if (state is ProfileUpdateSuccess) {
                      userName = state.user.name;
                      userEmail = state.user.email;
                      avatarUrl = state.user.avatar;
                    } else if (state is ProfileUpdateFailure) {
                      userName = state.user.name;
                      userEmail = state.user.email;
                      avatarUrl = state.user.avatar;
                    } else {
                      userName = 'Pengguna';
                      userEmail = '';
                      avatarUrl = null;
                    }

                    final ImageProvider avatarImage =
                        (avatarUrl != null && avatarUrl.isNotEmpty)
                        ? NetworkImage(avatarUrl) as ImageProvider
                        : const AssetImage(_fallbackAvatar) as ImageProvider;

                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        Navigator.pop(context);
                        context.push('/profile');
                      },
                      child: SizedBox(
                        height: 62,
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: Colors.grey,
                              backgroundImage: avatarImage,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    userName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF1A1A1A),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    userEmail.isNotEmpty
                                        ? userEmail
                                        : 'Profil Ku',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: Colors.grey,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            SvgPicture.asset(
                              'assets/icons/mingcute_pencil.svg',
                              width: 28,
                              height: 28,
                              colorFilter: const ColorFilter.mode(
                                Color(0xFF1B7ECC),
                                BlendMode.srcIn,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                const Divider(
                  color: Color(0xFF141414),
                  thickness: 1,
                  height: 1,
                ),
                const SizedBox(height: 17),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildMenuItem(
                      context,
                      index: 0,
                      iconPath: 'assets/icons/Vector.svg',
                      title: 'Pomodoro',
                      route: '/home',
                    ),
                    const SizedBox(height: 10),
                    _buildMenuItem(
                      context,
                      index: 1,
                      iconPath: 'assets/icons/list_star.svg',
                      title: 'List Kategori',
                      route: '/kategori',
                    ),
                    const SizedBox(height: 10),
                    _buildMenuItem(
                      context,
                      index: 2,
                      iconPath: 'assets/icons/typcn_chart-line.svg',
                      title: 'Progres Ku',
                      route: '/progress',
                    ),
                    const SizedBox(height: 10),
                    _buildMenuItem(
                      context,
                      index: 3,
                      iconPath: 'assets/icons/tabler_logout-2.svg',
                      title: 'Keluar',
                      isLogout: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Spacer(),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: Divider(color: Color(0xFF626262), thickness: 1),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 24, bottom: 24, top: 16),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () async {
                final uri = Uri.parse('http://fokusin.najlahaura.my.id/');
                try {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                } catch (_) {
                  await launchUrl(uri, mode: LaunchMode.platformDefault);
                }
              },
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(shape: BoxShape.circle),
                    child: SvgPicture.asset(
                      'assets/icons/logo_panah.svg',
                      width: 20,
                      height: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Tentang kami',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 28,
                      color: const Color(0xFFE32525),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Keluar dari Fokusin',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFFE32525),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(color: Color(0xFF929292), thickness: 1),
                const SizedBox(height: 16),
                Text(
                  'Apakah kamu yakin ingin keluar dari Fokusin?',
                  textAlign: TextAlign.left,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: const Color(0xFF141414),
                    fontWeight: FontWeight.w500,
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
                          context
                              .read<AuthBloc>()
                              .add(LogoutRequested());
                          context.go('/login');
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
                              'Keluar',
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

  Widget _buildMenuItem(
    BuildContext context, {
    required int index,
    required String iconPath,
    required String title,
    String? route,
    bool isLogout = false,
  }) {
    final isActive = selectedIndex == index;
    Color itemColor = isLogout
        ? const Color(0xFFE53935)
        : const Color(0xFF424242);
    if (isActive) itemColor = Colors.white;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (isLogout) {
          Navigator.pop(context);
          _showLogoutDialog(context);
        } else {
          Navigator.pop(context);
          Future.delayed(const Duration(milliseconds: 150), () {
            onItemSelected(index);
            if (route != null) {
              context.push(route);
            }
          });
        }
      },
      child: Container(
        width: double.infinity,
        height: 36,
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF1B7ECC) : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            SvgPicture.asset(
              iconPath,
              width: 20,
              height: 20,
              colorFilter: ColorFilter.mode(itemColor, BlendMode.srcIn),
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: GoogleFonts.poppins(
                color: itemColor,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
