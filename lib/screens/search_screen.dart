import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/token.dart';
import 'token_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _ctrl = TextEditingController();
  final ApiService _api = ApiService();
  Token? _result;
  bool _loading = false;
  String? _error;

  Future<void> _search() async {
    final q = _ctrl.text.trim();
    if (q.isEmpty) return;
    setState(() {
      _loading = true;
      _error = null;
      _result = null;
    });
    try {
      // try fetching by token id
      final t = await _api.fetchTokenById(q);
      setState(() => _result = t);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(children: [
              Expanded(
                  child: TextField(
                      controller: _ctrl,
                      decoration: const InputDecoration(
                          hintText: 'Enter token ID (e.g. 0.0.12345)'))),
              IconButton(icon: const Icon(Icons.search), onPressed: _search),
            ]),
          ),
          if (_loading) const LinearProgressIndicator(),
          if (_error != null)
            Padding(
                padding: const EdgeInsets.all(8),
                child: Text('Error: $_error')),
          if (_result != null)
            ListTile(
              title: Text(
                  _result!.symbol.isEmpty ? _result!.name : _result!.symbol),
              subtitle: Text(_result!.name),
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          TokenDetailScreen(initialToken: _result!))),
            ),
        ],
      ),
    );
  }
}
