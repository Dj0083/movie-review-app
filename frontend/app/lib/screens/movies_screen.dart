import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../models/user.dart' show Movie;
import '../providers/auth_provider.dart';
import '../services/api_service.dart';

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
          return ListView.separated(
            itemBuilder: (_, i) {
              final m = movies[i];
              return ListTile(
                leading: CircleAvatar(child: Text(m.title.isNotEmpty ? m.title[0] : '?')),
                title: Text(m.title),
                subtitle: Text(m.genreString),
                trailing: Text('${m.averageRating.toStringAsFixed(1)}★'),
              );
            },
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemCount: movies.length,
          );
        },
      ),
    );
  }
}
