import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../models/user.dart' show Movie;
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import 'movie_detail_screen.dart';

class MoviesScreen extends StatefulWidget {
  static const routeName = '/movies';
  const MoviesScreen({super.key});

  @override
  State<MoviesScreen> createState() => _MoviesScreenState();
}

class _MoviesScreenState extends State<MoviesScreen> {
  late Future<List<Movie>> _future;

  Future<List<Movie>> _load() async {
    final uri = Uri.parse('${ApiService.baseUrl}/api/movies');
    final res = await http.get(uri);
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final list = (data['data'] as List<dynamic>? ?? [])
        .map((e) => Movie.fromJson(e as Map<String, dynamic>))
        .toList();
    return list;
  }

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('CineScope+ Movies'),
        actions: [
          if (auth.isAuthenticated && auth.isAdmin)
            IconButton(
              tooltip: 'Admin',
              onPressed: () => Navigator.of(context).pushNamed('/admin'),
              icon: const Icon(Icons.admin_panel_settings),
            ),
          IconButton(
            onPressed: () async {
              await auth.logout();
              if (!mounted) return;
              Navigator.of(context).pushReplacementNamed('/');
            },
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          )
        ],
      ),
      body: FutureBuilder<List<Movie>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final movies = snapshot.data ?? [];
          if (movies.isEmpty) {
            return const Center(child: Text('No movies yet'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: movies.length,
            itemBuilder: (_, i) {
              final m = movies[i];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  onTap: () => Navigator.of(context).pushNamed(
                    MovieDetailScreen.routeName,
                    arguments: m.id,
                  ),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      width: 56,
                      height: 56,
                      child: m.poster.isNotEmpty
                          ? Image.network(
                              m.poster,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const ColoredBox(
                                color: Colors.black12,
                                child: Icon(Icons.broken_image),
                              ),
                            )
                          : const ColoredBox(
                              color: Colors.black12,
                              child: Icon(Icons.movie),
                            ),
                    ),
                  ),
                  title: Text(m.title),
                  subtitle: Text(m.genreString),
                  trailing: Text('${m.averageRating.toStringAsFixed(1)}★'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
