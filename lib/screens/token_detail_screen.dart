import 'package:flutter/material.dart';
import '../models/token.dart';
import '../providers/token_provider.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';

class TokenDetailScreen extends StatefulWidget {
  final Token initialToken;
  const TokenDetailScreen({required this.initialToken, super.key});

  @override
  State<TokenDetailScreen> createState() => _TokenDetailScreenState();
}

class _TokenDetailScreenState extends State<TokenDetailScreen> {
  Token? _token;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _token = widget.initialToken;
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    final prov = Provider.of<TokenProvider>(context, listen: false);
    final details = await prov.getTokenDetails(widget.initialToken.id);
    if (details != null) _token = details;
    setState(() => _loading = false);
  }

  List<FlSpot> _buildSpots() {
    final double base = _token?.priceUsd ?? 0.0005;
    final list =
        List<double>.generate(20, (i) => base + (i - 10) * (base * 0.001));
    return list
        .asMap()
        .entries
        .map((e) => FlSpot(e.key.toDouble(), e.value))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_token?.symbol ?? widget.initialToken.symbol)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ListTile(
                  leading: CircleAvatar(
                      child: Text(_token?.symbol.isEmpty ?? true
                          ? '?'
                          : _token!.symbol[0])),
                  title: Text(_token?.name ?? ''),
                  subtitle: Text('ID: ${_token?.id ?? ''}'),
                ),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            'Price: ${_token?.priceUsd != null ? '\$${_token!.priceUsd!.toStringAsFixed(6)}' : 'N/A'}',
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 140,
                          child: LineChart(LineChartData(
                            gridData: const FlGridData(show: false),
                            titlesData: const FlTitlesData(show: false),
                            borderData: FlBorderData(show: false),
                            lineBarsData: [
                              LineChartBarData(
                                  spots: _buildSpots(),
                                  isCurved: true,
                                  dotData: const FlDotData(show: false))
                            ],
                          )),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                    title: const Text('Total Supply'),
                    trailing:
                        Text('${_token?.totalSupply.toStringAsFixed(0)}')),
                ListTile(
                    title: const Text('Holders'),
                    trailing: Text('${_token?.holders ?? 0}')),
                ListTile(
                    title: const Text('Whale concentration'),
                    trailing: Text(
                        '${((_token?.whaleConcentration ?? 0) * 100).toStringAsFixed(2)}%')),
                const SizedBox(height: 12),
                ElevatedButton(
                    onPressed: _refresh, child: const Text('Refresh')),
              ],
            ),
    );
  }
}
