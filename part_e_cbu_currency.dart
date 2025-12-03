// Lecture 7 — Part E: Currency API (CBU.uz) (Task 11)
//
// Simple UI:
//  - TextField for date (YYYY-MM-DD)
//  - TextField for currency code (USD, RUB, or "all")
//  - "Fetch Rates" button
// Makes GET request to appropriate endpoint and shows results in ListView.

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const PartECbuCurrencyApp());
}

class PartECbuCurrencyApp extends StatelessWidget {
  const PartECbuCurrencyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: CbuCurrencyScreen(),
    );
  }
}

class CbuCurrencyScreen extends StatefulWidget {
  const CbuCurrencyScreen({super.key});

  @override
  State<CbuCurrencyScreen> createState() => _CbuCurrencyScreenState();
}

class _CbuCurrencyScreenState extends State<CbuCurrencyScreen> {
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  bool _isLoading = false;
  String? _error;
  List<dynamic> _currencies = [];

  @override
  void dispose() {
    _dateController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _fetchRates() async {
    final date = _dateController.text.trim();
    final code = _codeController.text.trim().toUpperCase();

    String path;

    if (date.isEmpty && (code.isEmpty || code == 'ALL')) {
      // all currencies for today
      path = '';
    } else if (date.isNotEmpty && (code.isEmpty || code == 'ALL')) {
      // all for specific date
      path = 'all/$date/';
    } else if (date.isNotEmpty && code.isNotEmpty) {
      // one currency for specific date
      path = '$code/$date/';
    } else {
      setState(() {
        _error = 'Please enter either date + code, or just date, or nothing.';
      });
      return;
    }

    final url = Uri.parse(
        'https://cbu.uz/ru/arkhiv-kursov-valyut/json/$path');

    setState(() {
      _isLoading = true;
      _error = null;
      _currencies = [];
    });

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // API returns a list even for a single currency.
        setState(() {
          _currencies = data;
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'Error: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CBU Currency Rates')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _dateController,
              decoration: const InputDecoration(
                labelText: 'Date (YYYY-MM-DD)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _codeController,
              decoration: const InputDecoration(
                labelText: 'Currency code (USD, RUB, or ALL)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _isLoading ? null : _fetchRates,
              child: const Text('Fetch Rates'),
            ),
            const SizedBox(height: 16),
            if (_isLoading) const CircularProgressIndicator(),
            if (_error != null) Text(_error!),
            if (!_isLoading && _error == null)
              Expanded(
                child: ListView.builder(
                  itemCount: _currencies.length,
                  itemBuilder: (context, index) {
                    final item = _currencies[index];
                    final code = item['Ccy'] ?? '';
                    final name = item['CcyNm_RU'] ?? '';
                    final rate = item['Rate'] ?? '';
                    return ListTile(
                      title: Text('$code — $name'),
                      subtitle: Text('Rate: $rate UZS'),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
