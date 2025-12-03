// Lecture 7 — Part A: Basic API Requests (Tasks 1–4)
//
// pubspec.yaml:
// dependencies:
//   flutter:
//     sdk: flutter
//   http: ^1.1.0
//
// This file shows:
//  - sending GET request to jsonplaceholder
//  - printing response
//  - decoding JSON
//  - displaying titles in a ListView

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const PartABasicApiApp());
}

class PartABasicApiApp extends StatelessWidget {
  const PartABasicApiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: PostsListScreen(),
    );
  }
}

class PostsListScreen extends StatefulWidget {
  const PostsListScreen({super.key});

  @override
  State<PostsListScreen> createState() => _PostsListScreenState();
}

class _PostsListScreenState extends State<PostsListScreen> {
  List<dynamic> _posts = [];

  @override
  void initState() {
    super.initState();
    _fetchPosts();
  }

  Future<void> _fetchPosts() async {
    final url = Uri.parse('https://jsonplaceholder.typicode.com/posts');
    final response = await http.get(url);

    // Task 2: print response body
    debugPrint('Response body: ${response.body.substring(0, 200)}...');

    // Task 3: decode JSON and print first title
    final data = jsonDecode(response.body);
    debugPrint('First post title: ${data[0]['title']}');

    setState(() {
      _posts = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Posts (Part A)')),
      body: ListView.builder(
        itemCount: _posts.length,
        itemBuilder: (context, index) {
          final post = _posts[index];
          return ListTile(
            title: Text(post['title']),
          );
        },
      ),
    );
  }
}
