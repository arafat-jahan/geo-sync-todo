import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geo_sync_todo/core/theme/app_theme.dart';
import 'package:geo_sync_todo/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:geo_sync_todo/features/auth/presentation/bloc/auth_event.dart';
import 'package:geo_sync_todo/features/auth/presentation/bloc/auth_state.dart';
import 'package:geo_sync_todo/features/auth/presentation/screens/login_screen.dart';
import 'package:geo_sync_todo/injection/injection.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<AuthBloc>()..add(AuthCheckStatus()),
      child: MaterialApp(
        title: 'FieldTrack',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthSuccess) {
          // TODO: Navigate to home screen when implemented
          return const Scaffold(
            body: Center(child: Text('Authenticated!')),
          );
        } else {
          return const LoginScreen();
        }
      },
    );
  }
}
