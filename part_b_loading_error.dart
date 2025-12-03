// Lecture 7 — Part B: Loading & Error Handling (Tasks 5–6)
//
// Shows:
//  - CircularProgressIndicator while loading
//  - error message + Retry button on failure

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const PartBLoadingErrorApp());
}

class PartBLoadingErrorApp extends StatelessWidget {
  const PartBLoadingErrorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: PostsWithLoadingErrorScreen(),
    );
  }
}

class PostsWithLoadingErrorScreen extends StatefulWidget {
  const PostsWithLoadingErrorScreen({super.key});

  @override
  State<PostsWithLoadingErrorScreen> createState() =>
      _PostsWithLoadingErrorScreenState();
}

class _PostsWithLoadingErrorScreenState
    extends State<PostsWithLoadingErrorScreen> {
  List<dynamic> _posts = [];
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchPosts();
  }

  Future<void> _fetchPosts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final url = Uri.parse('https://jsonplaceholder.typicode.com/posts');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _posts = data;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Request failed: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget body;

    if (_isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (_errorMessage != null) {
      body = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_errorMessage!),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _fetchPosts,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    } else {
      body = ListView.builder(
        itemCount: _posts.length,
        itemBuilder: (context, index) {
          final post = _posts[index];
          return ListTile(
            title: Text(post['title']),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Posts (Loading & Error)')),
      body: body,
    );
  }
}
