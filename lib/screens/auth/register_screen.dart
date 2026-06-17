import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fokusin_app1/blocs/auth/auth_bloc.dart';
import 'package:fokusin_app1/blocs/auth/auth_event.dart';
import 'package:fokusin_app1/blocs/auth/auth_state.dart';
import 'package:fokusin_app1/widgets/auth/auth_textfield.dart';
import 'package:fokusin_app1/widgets/auth/auth_button.dart';
import 'package:fokusin_app1/widgets/auth/google_button.dart';
import 'package:fokusin_app1/core/constants/asset_paths.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onRegister() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthBloc>().add(RegisterSubmitted(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
      ));
    }
  }

  void _onGoogleRegister() {
    context.read<AuthBloc>().add(GoogleLoginRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E4),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is RegistrationSuccess) {
            context.go('/login');
          }
          if (state is AuthFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.error, style: GoogleFonts.poppins(fontSize: 14)),
                backgroundColor: Colors.red,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Column(
                children: [
                  const _RegisterIllustrationHeader(),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const AuthHeader(
                            title: 'Daftar',
                            subtitle: 'Buat akun baru Anda',
                          ),
                          const SizedBox(height: 32),
                          AuthTextField(
                            controller: _nameController,
                            hintText: 'Nama Lengkap',
                            prefixIcon: Icons.person_outlined,
                          ),
                          const SizedBox(height: 16),
                          AuthTextField(
                            controller: _emailController,
                            hintText: 'Email',
                            prefixIcon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 16),
                          AuthTextField(
                            controller: _passwordController,
                            hintText: 'Password',
                            prefixIcon: Icons.lock_outlined,
                            obscureText: true,
                          ),
                          const SizedBox(height: 24),
                          AuthButton(
                            text: 'Daftar',
                            onPressed: _onRegister,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              const Expanded(child: Divider()),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: Text(
                                  'atau',
                                  style: GoogleFonts.poppins(
                                    color: Colors.grey,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              const Expanded(child: Divider()),
                            ],
                          ),
                          const SizedBox(height: 16),
                          GoogleButton(onPressed: _onGoogleRegister),
                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Sudah punya akun? ',
                                style: GoogleFonts.poppins(
                                  color: Colors.grey,
                                  fontSize: 14,
                                ),
                              ),
                              GestureDetector(
                                onTap: () => context.go('/login'),
                                child: Text(
                                  'Masuk',
                                  style: GoogleFonts.poppins(
                                    color: const Color(0xFF2574B2),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            BlocBuilder<AuthBloc, AuthState>(
              builder: (context, state) {
                if (state is AuthLoading || state is AuthGoogleLoading) {
                  return Container(
                    color: Colors.black26,
                    child: const Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const AuthHeader({super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2574B2),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: GoogleFonts.poppins(
            fontSize: 15,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}

class _RegisterIllustrationHeader extends StatelessWidget {
  const _RegisterIllustrationHeader();

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 450) screenWidth = 450;
    final double scale = screenWidth / 390;
    final double logoWidth = 285 * scale;
    final double logoHeight = 327 * scale;
    final double logoTop = 49 * scale;
    final double logoLeft = 56 * scale;
    final double cloud1Width = 250 * scale;
    final double cloud1Height = 250 * scale;
    final double cloud1Left = -43 * scale;
    final double cloud2Width = 250 * scale;
    final double cloud2Height = 250 * scale;
    final double cloud2Left = 101 * scale;
    final double cloud3Width = 175 * scale;
    final double cloud3Height = 175 * scale;
    final double cloud3Left = 283 * scale;
    final double cloud1Top = 192 * scale;
    final double cloud2Top = 182 * scale;
    final double cloud3Top = 220 * scale;
    final double headerHeight = 380 * scale;

    return Center(
      child: SizedBox(
        width: screenWidth,
        height: headerHeight,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: logoTop,
              left: logoLeft,
              child: Image.asset(
                AssetPaths.loginCharacter,
                width: logoWidth,
                height: logoHeight,
                fit: BoxFit.contain,
              ),
            ),
            Positioned(
              top: cloud1Top,
              left: cloud1Left,
              child: Opacity(
                opacity: 0.90,
                child: Image.asset(
                  AssetPaths.loginCloud1,
                  width: cloud1Width,
                  height: cloud1Height,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Positioned(
              top: cloud3Top,
              left: cloud3Left,
              child: Opacity(
                opacity: 0.90,
                child: Transform.rotate(
                  angle: -180 * math.pi / 180,
                  child: Image.asset(
                    AssetPaths.loginCloud3,
                    width: cloud3Width,
                    height: cloud3Height,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            Positioned(
              top: cloud2Top,
              left: cloud2Left,
              child: Opacity(
                opacity: 0.90,
                child: Image.asset(
                  AssetPaths.loginCloud2,
                  width: cloud2Width,
                  height: cloud2Height,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
