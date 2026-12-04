import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:proyekakhir_app/core/theme/app_theme.dart';
import 'package:proyekakhir_app/data/local/database_helper.dart';
import 'package:proyekakhir_app/presentation/blocs/auth/auth_bloc.dart';
import 'package:proyekakhir_app/presentation/blocs/auth/auth_event.dart';
import 'package:proyekakhir_app/presentation/blocs/transaction/transaction_bloc.dart';
import 'package:proyekakhir_app/presentation/screens/home_screen.dart';
import 'package:proyekakhir_app/presentation/screens/login_screen.dart';
import 'package:proyekakhir_app/presentation/screens/splash_screen.dart';
import 'package:proyekakhir_app/presentation/screens/transaction_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb) {
    try {
      await DatabaseHelper.instance.database;
    } catch (_) {
      // Fallback to WebLocalStore if SQLite cannot initialize on this platform.
    }
  }

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  ));
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (_) => AuthBloc()..add(CheckAuthStatus()),
        ),
        BlocProvider<TransactionBloc>(
          create: (_) => TransactionBloc(),
        ),
      ],
      child: MaterialApp(
        title: 'Salutna',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        routes: {
          '/login': (_) => const LoginScreen(),
          '/home': (_) => const HomeScreen(),
          '/transaction': (_) => const TransactionScreen(),
        },
        home: const SplashScreen(),
      ),
    );
  }
}
