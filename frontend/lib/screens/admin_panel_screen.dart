import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';

import '../providers/auth_provider.dart';
import '../services/api_service.dart';

class AdminPanelScreen extends StatefulWidget {
  static const routeName = '/admin';
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final ApiService _api = ApiService();
  Future<List<Map<String, dynamic>>>? _usersFuture;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _usersFuture = _api.getUsers();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.isAuthenticated || !auth.isAdmin) {
      return const Scaffold(
        body: Center(child: Text('Not authorized. Admins only.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(icon: Icon(Icons.movie), text: 'Movies'),
            Tab(icon: Icon(Icons.people), text: 'Users'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Movies tab (placeholder for CRUD)
          _MoviesAdminTab(),
          // Users tab
          _UsersAdminTab(usersFuture: _usersFuture!),
        ],
      ),
    );
  }
}

class _MoviesAdminTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _MoviesAdminView();
  }
}

class _MoviesAdminView extends StatefulWidget {
  @override
  State<_MoviesAdminView> createState() => _MoviesAdminViewState();
}

class _MoviesAdminViewState extends State<_MoviesAdminView> {
  final ApiService _api = ApiService();
  late Future<List<Map<String, dynamic>>> _future;

  String? _req(String? v) => (v == null || v.trim().isEmpty) ? 'Required' : null;

  @override
  void initState() {
    super.initState();
    _future = _api.listMoviesRaw();
  }

  void _refresh() {
    setState(() {
      _future = _api.listMoviesRaw();
    });
  }

  Future<void> _openMovieForm({Map<String, dynamic>? movie}) async {
    final formKey = GlobalKey<FormState>();
    final title = TextEditingController(text: movie?['title'] ?? '');
    final description = TextEditingController(text: movie?['description'] ?? '');
    final genre = TextEditingController(text: (movie?['genre'] as List?)?.join(', ') ?? '');
    final year = TextEditingController(text: movie?['releaseYear']?.toString() ?? '');
    final director = TextEditingController(text: movie?['director'] ?? '');
    final cast = TextEditingController(text: (movie?['cast'] as List?)?.join(', ') ?? '');
    final duration = TextEditingController(text: movie?['duration']?.toString() ?? '');
    String? posterPath;

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(movie == null ? 'Add Movie' : 'Edit Movie'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(controller: title, decoration: const InputDecoration(labelText: 'Title'), validator: _req),
                TextFormField(controller: description, decoration: const InputDecoration(labelText: 'Description'), maxLines: 3, validator: _req),
                TextFormField(controller: genre, decoration: const InputDecoration(labelText: 'Genres (comma separated)'), validator: _req),
                TextFormField(controller: year, decoration: const InputDecoration(labelText: 'Release Year'), keyboardType: TextInputType.number, validator: _req),
                TextFormField(controller: director, decoration: const InputDecoration(labelText: 'Director'), validator: _req),
                TextFormField(controller: cast, decoration: const InputDecoration(labelText: 'Cast (comma separated)'), validator: _req),
                TextFormField(controller: duration, decoration: const InputDecoration(labelText: 'Duration (mins)'), keyboardType: TextInputType.number, validator: _req),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final result = await FilePicker.platform.pickFiles(type: FileType.image);
                      if (result != null && result.files.single.path != null) {
                        posterPath = result.files.single.path;
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Poster selected')));
                      }
                    },
                    icon: const Icon(Icons.image),
                    label: const Text('Select Poster (optional)'),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final t = title.text.trim();
              final d = description.text.trim();
              final g = genre.text.trim();
              final ry = int.tryParse(year.text.trim()) ?? 0;
              final dir = director.text.trim();
              final c = cast.text.trim();
              final dur = int.tryParse(duration.text.trim()) ?? 0;
              Map<String, dynamic> res;
              if (movie == null) {
                res = await _api.createMovie(
                  title: t,
                  description: d,
                  genreCsv: g,
                  releaseYear: ry,
                  director: dir,
                  castCsv: c,
                  duration: dur,
                  posterPath: posterPath,
                );
              } else {
                final id = (movie['_id'] ?? movie['id']).toString();
                res = await _api.updateMovie(
                  id: id,
                  title: t,
                  description: d,
                  genreCsv: g,
                  releaseYear: ry,
                  director: dir,
                  castCsv: c,
                  duration: dur,
                  posterPath: posterPath,
                );
              }
              if (!mounted) return;
              if (res['success'] == true) {
                Navigator.pop(context);
                _refresh();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(movie == null ? 'Movie created' : 'Movie updated')),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(res['message']?.toString() ?? 'Operation failed')),
                );
              }
            },
            child: Text(movie == null ? 'Create' : 'Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(Map<String, dynamic> movie) async {
    final id = (movie['_id'] ?? movie['id']).toString();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Movie'),
        content: Text('Are you sure you want to delete "${movie['title']}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) {
      final res = await _api.deleteMovie(id);
      if (!mounted) return;
      if (res['success'] == true) {
        _refresh();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Movie deleted')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['message']?.toString() ?? 'Delete failed')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openMovieForm(),
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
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
            return const Center(child: Text('No movies'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: movies.length,
            itemBuilder: (_, i) {
              final m = movies[i];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.movie),
                  title: Text(m['title']?.toString() ?? ''),
                  subtitle: Text((m['genre'] as List?)?.join(', ') ?? ''),
                  trailing: Wrap(
                    spacing: 8,
                    children: [
                      IconButton(
                        tooltip: 'Edit',
                        icon: const Icon(Icons.edit),
                        onPressed: () => _openMovieForm(movie: m),
                      ),
                      IconButton(
                        tooltip: 'Delete',
                        icon: const Icon(Icons.delete),
                        onPressed: () => _confirmDelete(m),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _UsersAdminTab extends StatefulWidget {
  final Future<List<Map<String, dynamic>>> usersFuture;
  const _UsersAdminTab({required this.usersFuture});

  @override
  State<_UsersAdminTab> createState() => _UsersAdminTabState();
}

class _UsersAdminTabState extends State<_UsersAdminTab> {
  final ApiService _api = ApiService();
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.usersFuture;
  }

  Future<void> _changeRole(String userId, String role) async {
    final res = await _api.updateUserRole(userId: userId, role: role);
    if (!mounted) return;
    if (res['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Role updated')),
      );
      setState(() {
        _future = _api.getUsers();
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res['message']?.toString() ?? 'Failed to update role')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        final users = snapshot.data ?? [];
        if (users.isEmpty) {
          return const Center(child: Text('No users found'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: users.length,
          itemBuilder: (_, i) {
            final u = users[i];
            final id = (u['_id'] ?? u['id']).toString();
            final currentRole = (u['role'] ?? 'user').toString();
            return Card(
              child: ListTile(
                leading: CircleAvatar(child: Text((u['username'] ?? '?').toString().substring(0, 1).toUpperCase())),
                title: Text(u['username'] ?? ''),
                subtitle: Text(u['email'] ?? ''),
                trailing: DropdownButton<String>(
                  value: currentRole,
                  items: const [
                    DropdownMenuItem(value: 'user', child: Text('user')),
                    DropdownMenuItem(value: 'admin', child: Text('admin')),
                  ],
                  onChanged: (v) {
                    if (v != null && v != currentRole) {
                      _changeRole(id, v);
                    }
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }
}
