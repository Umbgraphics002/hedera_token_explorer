import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/token_provider.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<TokenProvider>(context);
    // simple alert conditions: whale concentration > 0.5 or missing price
    final alerts = prov.tokens
        .where((t) => (t.whaleConcentration > 0.5) || t.priceUsd == null)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Alerts')),
      body: alerts.isEmpty
          ? const Center(child: Text('No alerts'))
          : ListView.builder(
              itemCount: alerts.length,
              itemBuilder: (context, i) {
                final t = alerts[i];
                return ListTile(
                  leading: const Icon(Icons.warning, color: Colors.orange),
                  title: Text(t.symbol.isEmpty ? t.id : t.symbol),
                  subtitle: Text(t.name),
                  trailing: t.whaleConcentration > 0.5
                      ? Text(
                          'Whale ${(t.whaleConcentration * 100).toStringAsFixed(1)}%')
                      : const Text('Check price'),
                );
              },
            ),
    );
  }
}
