import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:fokusin_app1/blocs/timer_session/timer_session_cubit.dart';
import 'package:fokusin_app1/blocs/tugas/tugas_bloc.dart';
import 'package:fokusin_app1/blocs/tugas/tugas_event.dart';
import 'package:fokusin_app1/core/theme/app_colors.dart';
import 'package:fokusin_app1/drawer/custom_sidebar_kategori.dart';
import 'package:fokusin_app1/services/notification_service.dart';
import 'package:fokusin_app1/screens/kategori/kelola_kategori_page.dart';
import 'package:fokusin_app1/screens/progress/progress_screen.dart';
import 'package:fokusin_app1/services/lock_service.dart';
import 'package:fokusin_app1/widgets/stop_session_dialog.dart';
import 'package:fokusin_app1/screens/kategori/list_kategori.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Background
  bool _isImageBg = true;
  String _currentBgPath = 'assets/images/background_1.png';
  Color _currentBgColor = const Color(0xFFFFCA28);
  final Color _drawerBgColor = const Color(0xFFFDF6E3);

  // Lock task monitoring
  Timer? _lockCheckTimer;

  StreamSubscription? _phoneStateSub;

  int _lastRemaining = -1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _setupPhoneStateListener();
    _autoStartIfTaskSet();
    _lastRemaining = context.read<TimerSessionCubit>().state.remainingSeconds;
  }

  void _autoStartIfTaskSet() {
    final cubit = context.read<TimerSessionCubit>();
    final session = cubit.state;
    if (session.taskName != null && session.remainingSeconds > 0) {
      if (!session.isRunning) {
        cubit.togglePause();
      }
      _applyLock();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _lockCheckTimer?.cancel();
    _phoneStateSub?.cancel();
    WakelockPlus.disable();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      final session = context.read<TimerSessionCubit>().state;
      if (session.isRunning) {
        _pauseByBackground();
      }
    }
  }

  void _setupPhoneStateListener() {
    _phoneStateSub = LockService.phoneStateStream.listen((callState) {
      final session = context.read<TimerSessionCubit>().state;
      if (callState == 'incoming_call' && session.isRunning) {
        _pauseByBackground();
      }
    });
  }

  void _pauseByBackground() {
    LockService.stopLockTask();
    WakelockPlus.disable();
    if (mounted) {
      context.read<TimerSessionCubit>().pauseByCall();
      _showCallPausedSnackBar();
    }
  }

  void _showCallPausedSnackBar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Sesi dijeda karena ada panggilan masuk',
          style: GoogleFonts.poppins(fontSize: 14),
        ),
        backgroundColor: const Color(0xFF2574B2),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  String _formatTime(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _showSessionComplete(int? taskId) {
    _releaseLock();
    if (taskId != null) {
      final session = context.read<TimerSessionCubit>().state;
      context.read<TugasBloc>().add(ToggleTugasSelesai(taskId));
      NotificationService.instance.showTaskCompleted(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        kategori: session.categoryName ?? 'Fokusin',
        namaTugas: session.taskName ?? 'Tugas',
      );
    }
    // Frame 416 — sesi berhasil
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => SessionCompleteDialog(
        onLanjutkan: () {
          // Frame 417 — pilih aksi berikutnya
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => NextActionDialog(
              onIstirahat: () {
                // Bersihkan sesi, tetap di home
                context.read<TimerSessionCubit>().clearTask();
              },
              onPilihTugas: () {
                // Navigasi ke halaman kategori
                context.read<TimerSessionCubit>().clearTask();
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const KelolaKategoriPage(),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  void _applyLock() {
    WakelockPlus.enable();
    LockService.startLockTask();
    _startLockCheck();
  }

  void _releaseLock() {
    _lockCheckTimer?.cancel();
    WakelockPlus.disable();
    LockService.stopLockTask();
  }

  void _startLockCheck() {
    _lockCheckTimer?.cancel();
    _lockCheckTimer = Timer.periodic(const Duration(seconds: 2), (_) async {
      final session = context.read<TimerSessionCubit>().state;
      if (!session.isRunning) {
        _lockCheckTimer?.cancel();
        return;
      }
      final active = await LockService.isLockTaskActive();
      if (!active && mounted) {
        WakelockPlus.disable();
        context.read<TimerSessionCubit>().lockReleased();
      }
    });
  }

  void _resetTimer() {
    final session = context.read<TimerSessionCubit>().state;
    if (!session.isRunning) {
      _resetDirect();
      return;
    }
    showDialog(
      context: context,
      builder: (_) => StopSessionDialog(
        taskName: session.taskName ?? 'Tanpa Nama',
        onConfirm: () {
          _resetDirect();
        },
      ),
    );
  }

  void _resetDirect() {
    _releaseLock();
    context.read<TimerSessionCubit>().clearTask();
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<TimerSessionCubit>().state;
    final hasTask = session.taskName != null;
    final isRunning = session.isRunning;

    final cur = session.remainingSeconds;
    if (_lastRemaining > 0 && cur == 0 && hasTask) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _showSessionComplete(session.taskId);
        }
      });
    }
    _lastRemaining = cur;

    return PopScope(
      canPop: !isRunning,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && isRunning) {
          _showBlockedBackDialog();
        }
      },
      child: Scaffold(
        key: _scaffoldKey,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          title: Text(
            'Pomodoro',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          leading: IconButton(
            icon: SvgPicture.asset(
              'assets/icons/logo_white.svg',
              width: 28,
              height: 28,
            ),
            onPressed: isRunning ? null : () {
              _scaffoldKey.currentState?.openDrawer();
            },
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.more_vert, color: Colors.white, size: 28),
              onPressed: isRunning ? null : () {
                _scaffoldKey.currentState?.openEndDrawer();
              },
            ),
            const SizedBox(width: 8),
          ],
        ),
        drawer: isRunning ? null : CustomSidebarKategori(
          selectedIndex: 0,
          onItemSelected: (index) {
            if (index == 0) {
            } else if (index == 1) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const KelolaKategoriPage(),
                ),
              );
            } else if (index == 2) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const ProgressScreen(),
                ),
              );
            } else if (index == 3) {
            }
          },
        ),
        endDrawer: isRunning ? null : Drawer(
          backgroundColor: _drawerBgColor,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SvgPicture.asset(
                        'assets/icons/Vector_latarBelakang.svg',
                        width: 26,
                        height: 26,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Latar Belakang',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  const Divider(color: Colors.black12, thickness: 1),
                  const SizedBox(height: 15),
                  Text(
                    'Pilih latar belakang bawaan',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      color: Colors.black54,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildImageOption('assets/images/background_1.png'),
                  const SizedBox(height: 15),
                  _buildImageOption('assets/images/background_2.png'),
                  const SizedBox(height: 25),
                  Text(
                    'Atau gunakan warna solid',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      color: Colors.black54,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Column(
                    children: [
                      _buildColorOption(const Color(0xFFFFCB33)),
                      const SizedBox(height: 12),
                      _buildColorOption(const Color(0xFFFFF8E4)),
                      const SizedBox(height: 12),
                      _buildColorOption(const Color(0xFFEC8DBE)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            color: _isImageBg ? null : _currentBgColor,
            image: _isImageBg
                ? DecorationImage(
                    image: AssetImage(_currentBgPath),
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (hasTask)
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Text(
                    '${session.taskName} • ${session.categoryName}',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              GestureDetector(
                child: Container(
                  width: 250,
                  height: 250,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Container(
                          color: AppColors.primary,
                        ),
                      ),
                      if (hasTask && session.durationSeconds > 0)
                        CustomPaint(
                          size: const Size(250, 250),
                          painter: _TimerArcPainter(
                            progress: session.remainingSeconds / session.durationSeconds,
                          ),
                        ),
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _formatTime(session.remainingSeconds),
                              style: GoogleFonts.poppins(
                                fontSize: 64,
                                color: Colors.white,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            if (session.isPausedByCall)
                              Text(
                                'Terjeda karena panggilan',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: Colors.white70,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),
              Container(
                width: 171,
                height: 59,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(45),
                  border: Border.all(
                    color: hasTask
                        ? const Color(0xFFFFCB33)
                        : const Color(0xFFC3C3C3),
                    width: 1,
                  ),
                ),
                child: ElevatedButton(
                  onPressed: hasTask ? _resetTimer : () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: hasTask
                        ? const Color(0xFFFFCB33)
                        : const Color(0xFF626262),
                    foregroundColor: hasTask
                        ? Colors.black
                        : const Color(0xFFC3C3C3),
                    elevation: 0,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(45),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset(
                        'assets/icons/cancel_white.svg',
                        width: 16,
                        height: 16,
                        colorFilter: ColorFilter.mode(
                          hasTask ? Colors.black : const Color(0xFFC3C3C3),
                          BlendMode.srcIn,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Batalkan',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showBlockedBackDialog() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Selesaikan sesi terlebih dahulu sebelum keluar',
          style: GoogleFonts.poppins(fontSize: 14),
        ),
        backgroundColor: const Color(0xFFE32525),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Widget _buildImageOption(String assetPath) {
    bool isCurrent = _isImageBg && _currentBgPath == assetPath;

    return GestureDetector(
      onTap: () {
        setState(() {
          _isImageBg = true;
          _currentBgPath = assetPath;
        });
      },
      child: Container(
        height: 75,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isCurrent ? Colors.blue : Colors.black12,
            width: isCurrent ? 3 : 1,
          ),
          image: DecorationImage(
            image: AssetImage(assetPath),
            fit: BoxFit.cover,
          ),
        ),
        child: isCurrent
            ? const Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: EdgeInsets.all(4.0),
                  child: CircleAvatar(
                    backgroundColor: Colors.blue,
                    radius: 10,
                    child: Icon(Icons.check, size: 12, color: Colors.white),
                  ),
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildColorOption(Color color) {
    bool isCurrent = !_isImageBg && _currentBgColor == color;

    return GestureDetector(
      onTap: () {
        setState(() {
          _isImageBg = false;
          _currentBgColor = color;
        });
      },
      child: Container(
        height: 52,
        width: double.infinity,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isCurrent ? const Color(0xFF229EFF) : Colors.black12,
            width: isCurrent ? 3 : 1,
          ),
        ),
        child: isCurrent
            ? const Center(
                child: Icon(
                  Icons.check,
                  size: 24,
                  color: Colors.black54,
                ),
              )
            : null,
      ),
    );
  }
}

class _TimerArcPainter extends CustomPainter {
  final double progress;

  _TimerArcPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFFCB33)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromLTWH(19.94, 19.94, 212.12657165527344, 212.12657165527344),
      -1.5708,
      6.2832 * progress,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_TimerArcPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
