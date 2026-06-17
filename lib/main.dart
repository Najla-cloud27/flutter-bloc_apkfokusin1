import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fokusin_app1/blocs/auth/auth_bloc.dart';
import 'package:fokusin_app1/blocs/auth/auth_state.dart';
import 'package:fokusin_app1/blocs/kategori/kategori_bloc.dart';
import 'package:fokusin_app1/blocs/kategori/kategori_event.dart';
import 'package:fokusin_app1/blocs/progres/progres_bloc.dart';
import 'package:fokusin_app1/blocs/progres/progres_event.dart';
import 'package:fokusin_app1/blocs/timer_session/timer_session_cubit.dart';
import 'package:fokusin_app1/blocs/tugas/tugas_bloc.dart';
import 'package:fokusin_app1/blocs/tugas/tugas_event.dart';
import 'package:fokusin_app1/data/repositories/auth_repository.dart';
import 'package:fokusin_app1/data/repositories/kategori_repository.dart';
import 'package:fokusin_app1/data/repositories/progres_repository.dart';
import 'package:fokusin_app1/data/repositories/tugas_repository.dart';
import 'package:fokusin_app1/routes/app_routes.dart';
import 'package:fokusin_app1/services/notification_service.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.init();
  usePathUrlStrategy();
  runApp(const FokusinApp());
}

class FokusinApp extends StatelessWidget {
  const FokusinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthBloc(AuthRepository())),
        BlocProvider(create: (_) => KategoriBloc(KategoriRepository())),
        BlocProvider(create: (_) => TugasBloc(TugasRepository())),
        BlocProvider(create: (_) => ProgresBloc(ProgresRepository())),
        BlocProvider(create: (_) => TimerSessionCubit()),
      ],
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is Authenticated) {
            // Reload data saat user baru saja login
            context.read<KategoriBloc>().add(LoadKategori());
            context.read<TugasBloc>().add(LoadTugas());
            context.read<ProgresBloc>().add(LoadProgres());
          }
        },
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          routerConfig: appRouter,
          theme: ThemeData(fontFamily: 'Poppins'),
        ),
      ),
    );
  }
}
