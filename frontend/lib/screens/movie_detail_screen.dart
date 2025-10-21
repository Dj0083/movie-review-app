import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../models/user.dart' show Movie, Review, ReviewUser;
import '../services/api_service.dart';

class MovieDetailScreen extends StatefulWidget {
  static const routeName = '/movie';
  const MovieDetailScreen({super.key});

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  late final String movieId;
  Movie? movie;
  List<Review> reviews = [];
  bool loading = true;
  int rating = 5;
  final _commentCtrl = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    movieId = ModalRoute.of(context)!.settings.arguments as String;
    _load();
  }

  Future<void> _load() async {
    setState(() => loading = true);
    final api = ApiService();
    final mRes = await api.getMovie(movieId);
    final rRes = await api.getReviews(movieId);
    setState(() {
      movie = Movie.fromJson(mRes['data'] as Map<String, dynamic>);
      reviews = ((rRes['data'] as List<dynamic>)
              .map((e) => Review.fromJson(e as Map<String, dynamic>))
              .toList())
          .cast<Review>();
      loading = false;
    });
  }

  Future<void> _addReview() async {
    final api = ApiService();
    final res = await api.addReview(movieId: movieId, rating: rating, comment: _commentCtrl.text.trim());
    if (res['success'] == true) {
      _commentCtrl.clear();
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Review added')));
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'] ?? 'Failed to add review')));
    }
  }

  Future<void> _react(String reviewId, {required bool like}) async {
    final api = ApiService();
    final res = like ? await api.likeReview(reviewId) : await api.dislikeReview(reviewId);
    if (res['success'] == true) {
      await _load();
    } else if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(res['message']?.toString() ?? 'Action failed')));
    }
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (loading || movie == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final m = movie!;
    return Scaffold(
      appBar: AppBar(title: Text(m.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 110,
                    height: 165,
                    child: m.poster.isNotEmpty
                        ? Image.network(
                            m.poster,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const ColoredBox(
                              color: Color(0x11000000),
                              child: Center(child: Icon(Icons.broken_image, size: 40)),
                            ),
                          )
                        : const ColoredBox(
                            color: Color(0x11000000),
                            child: Center(child: Icon(Icons.movie, size: 40)),
                          ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(m.title, style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 6),
                      Text(m.genreString),
                      const SizedBox(height: 6),
                      Text('${m.releaseYear} • ${m.durationString}'),
                      const SizedBox(height: 6),
                      Text('Rating: ${m.averageRating.toStringAsFixed(1)}★ (${m.totalReviews})'),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(m.description),
            const SizedBox(height: 24),
            Text('Reviews', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (reviews.isEmpty) const Text('No reviews yet'),
            for (final r in reviews)
              Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(child: Text(r.user.username.isNotEmpty ? r.user.username[0] : '?')),
                  title: Text('${r.rating}★  •  ${r.user.username}'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.comment),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Like',
                            icon: const Icon(Icons.thumb_up_alt_outlined),
                            onPressed: () => _react(r.id, like: true),
                          ),
                          Text('${r.likeCount}'),
                          const SizedBox(width: 8),
                          IconButton(
                            tooltip: 'Dislike',
                            icon: const Icon(Icons.thumb_down_alt_outlined),
                            onPressed: () => _react(r.id, like: false),
                          ),
                          Text('${r.dislikeCount}'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Text('Add a review', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('Your rating:'),
                const SizedBox(width: 8),
                for (int i = 1; i <= 5; i++)
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: Icon(
                      i <= rating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                    ),
                    onPressed: () => setState(() => rating = i),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _commentCtrl,
              decoration: const InputDecoration(
                hintText: 'Write your thoughts...',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: _addReview,
                icon: const Icon(Icons.send),
                label: const Text('Post review'),
              ),
            )
          ],
        ),
      ),
    );
  }
}
