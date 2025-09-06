import 'package:flutter/material.dart';
import '../models/token.dart';
import '../screens/token_detail_screen.dart';

class TokenCard extends StatelessWidget {
  final Token token;
  const TokenCard({required this.token, super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      child: ListTile(
        leading: CircleAvatar(
            child: Text(
                token.symbol.isEmpty ? '?' : token.symbol.substring(0, 1))),
        title: Text(token.symbol.isEmpty ? token.name : token.symbol),
        subtitle: Text(token.name),
        trailing: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
                token.priceUsd != null
                    ? '\$${token.priceUsd!.toStringAsFixed(4)}'
                    : '—',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            if (token.change24h != null)
              Text('${token.change24h!.toStringAsFixed(2)}%',
                  style: TextStyle(
                      color:
                          (token.change24h! >= 0) ? Colors.green : Colors.red)),
          ],
        ),
        onTap: () {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => TokenDetailScreen(initialToken: token)));
        },
      ),
    );
  }
}
