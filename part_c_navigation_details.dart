// Lecture 7 — Part C: Navigation & Details (Tasks 7–8)
//
// Tapping on a post title navigates to DetailsScreen with title & body.

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const PartCNavigationApp());
}

class PartCNavigationApp extends StatelessWidget {
  const PartCNavigationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: PostsNavigationScreen(),
    );
  }
}

class PostsNavigationScreen extends StatefulWidget {
  const PostsNavigationScreen({super.key});

  @override
  State<PostsNavigationScreen> createState() =>
      _PostsNavigationScreenState();
}

class _PostsNavigationScreenState extends State<PostsNavigationScreen> {
  List<dynamic> _posts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchPosts();
  }

  Future<void> _fetchPosts() async {
    final url = Uri.parse('https://jsonplaceholder.typicode.com/posts');
    final response = await http.get(url);
    final data = jsonDecode(response.body);
    setState(() {
      _posts = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Posts (Navigation)')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _posts.length,
              itemBuilder: (context, index) {
                final post = _posts[index];
                return ListTile(
                  title: Text(post['title']),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PostDetailsScreen(
                          title: post['title'],
                          body: post['body'],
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

class PostDetailsScreen extends StatelessWidget {
  final String title;
  final String body;

  const PostDetailsScreen({
    super.key,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Post Details'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Text(body),
          ],
        ),
      ),
    );
  }
}
