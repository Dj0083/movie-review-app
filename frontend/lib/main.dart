import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/movies_screen.dart';
import 'screens/movie_detail_screen.dart';
import 'screens/admin_panel_screen.dart';

void main() {
  runApp(const CineScopeApp());
}

class CineScopeApp extends StatelessWidget {
  const CineScopeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..initialize()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'CineScope+',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.lightGreen, brightness: Brightness.light),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(centerTitle: true, backgroundColor: Colors.lightGreen, foregroundColor: Colors.white),
          textTheme: const TextTheme(
            titleLarge: TextStyle(color: Colors.green, fontWeight: FontWeight.w700),
            titleMedium: TextStyle(color: Colors.green),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.lightGreen, foregroundColor: Colors.white),
          ),
          cardTheme: CardTheme(
            color: Colors.white,
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          listTileTheme: const ListTileThemeData(contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 6)),
        ),
        initialRoute: '/',
        routes: {
          '/': (_) => const RootRouter(),
          LoginScreen.routeName: (_) => const LoginScreen(),
          RegisterScreen.routeName: (_) => const RegisterScreen(),
          MoviesScreen.routeName: (_) => const MoviesScreen(),
          MovieDetailScreen.routeName: (_) => const MovieDetailScreen(),
          AdminPanelScreen.routeName: (_) => const AdminPanelScreen(),
        },
      ),
    );
  }
}

class RootRouter extends StatelessWidget {
  const RootRouter({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        if (auth.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (auth.isAuthenticated) {
          return const MoviesScreen();
        }
        return const LoginScreen();
      },
    );
  }
}
