import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/token.dart';
import '../models/alert_rule.dart';

class ApiService {
  static const String mirrorBase =
      'https://testnet.mirrornode.hedera.com/api/v1';
  static const String saucerBase = 'https://api.saucerswap.finance/tokens';

  /// ===========================
  ///  TOKENS
  /// ===========================

  /// Fetch latest tokens from Hedera mirror node
  Future<List<Token>> fetchLatestTokens({int limit = 20}) async {
    final url = Uri.parse('$mirrorBase/tokens?order=desc&limit=$limit');
    final res = await http.get(url);
    if (res.statusCode != 200) {
      throw Exception('MirrorNode tokens request failed: ${res.statusCode}');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final tokens = (data['tokens'] as List<dynamic>?) ?? [];

    return Future.wait(tokens.map((t) async {
      final tokenId = t['token_id'] ?? '';

      DateTime createdAt;
      try {
        final createdRaw = t['created_timestamp']?.toString() ?? '';
        if (createdRaw.contains('T')) {
          createdAt = DateTime.parse(createdRaw);
        } else {
          createdAt = DateTime.fromMillisecondsSinceEpoch(
            (double.tryParse(createdRaw) ?? 0 * 1000).toInt(),
          );
        }
      } catch (_) {
        createdAt = DateTime.now();
      }

      // Fetch price safely
      double? priceUsd;
      double? change24h;
      try {
        final pd = await fetchTokenPrice(tokenId);
        priceUsd = pd?['priceUsd'];
        change24h = pd?['change24h'];
      } catch (_) {}

      return Token(
        id: tokenId,
        symbol: t['symbol'] ?? '',
        name: t['name'] ?? '',
        decimals: (t['decimals'] is int)
            ? t['decimals'] as int
            : int.tryParse('${t['decimals']}') ?? 0,
        totalSupply: double.tryParse('${t['total_supply'] ?? 0}') ?? 0.0,
        priceUsd: priceUsd,
        change24h: change24h,
        holders: 0,
        whaleConcentration: 0.0,
        riskScore: 0,
        createdAt: createdAt,
      );
    }).toList());
  }

  /// Fetch a token by ID
  Future<Token> fetchTokenById(String id) async {
    final url = Uri.parse('$mirrorBase/tokens/$id');
    final res = await http.get(url);
    if (res.statusCode != 200) {
      throw Exception('MirrorNode token fetch failed: ${res.statusCode}');
    }
    final t = jsonDecode(res.body) as Map<String, dynamic>;

    DateTime createdAt;
    try {
      final createdRaw = t['created_timestamp']?.toString() ?? '';
      if (createdRaw.contains('T')) {
        createdAt = DateTime.parse(createdRaw);
      } else {
        createdAt = DateTime.fromMillisecondsSinceEpoch(
          (double.tryParse(createdRaw) ?? 0 * 1000).toInt(),
        );
      }
    } catch (_) {
      createdAt = DateTime.now();
    }

    // holders + whale data
    final holderStats = await fetchTokenHolders(id);

    // price
    double? priceUsd;
    double? change24h;
    try {
      final pd = await fetchTokenPrice(id);
      priceUsd = pd?['priceUsd'];
      change24h = pd?['change24h'];
    } catch (_) {}

    return Token(
      id: t['token_id'] ?? id,
      symbol: t['symbol'] ?? '',
      name: t['name'] ?? '',
      decimals: (t['decimals'] is int)
          ? t['decimals'] as int
          : int.tryParse('${t['decimals']}') ?? 0,
      totalSupply: double.tryParse('${t['total_supply'] ?? 0}') ?? 0.0,
      priceUsd: priceUsd,
      change24h: change24h,
      holders: holderStats['holders'] as int? ?? 0,
      whaleConcentration: holderStats['whaleConcentration'] as double? ?? 0.0,
      riskScore: 0,
      createdAt: createdAt,
    );
  }

  /// Token holders and whale concentration
  Future<Map<String, dynamic>> fetchTokenHolders(
    String tokenId, {
    int limit = 50,
  }) async {
    final url = Uri.parse('$mirrorBase/tokens/$tokenId/balances?limit=$limit');
    final res = await http.get(url);
    if (res.statusCode != 200) {
      return {
        'holders': 0,
        'topHolders': <String>[],
        'whaleConcentration': 0.0,
      };
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final balances = (data['balances'] as List<dynamic>?) ?? [];

    final parsed = balances.map((b) {
      final account = b['account']?.toString() ?? '';
      final balStr = b['balance']?.toString() ?? '0';
      BigInt bal = BigInt.zero;
      try {
        bal = BigInt.parse(balStr);
      } catch (_) {}
      return {'account': account, 'balance': bal};
    }).toList();

    if (parsed.isEmpty) {
      return {
        'holders': 0,
        'topHolders': <String>[],
        'whaleConcentration': 0.0,
      };
    }

    parsed.sort(
      (a, b) => (b['balance'] as BigInt).compareTo(a['balance'] as BigInt),
    );

    final topN = parsed.take(3).toList();
    BigInt topSum = BigInt.zero;
    BigInt totalSum = BigInt.zero;

    for (final p in parsed) {
      totalSum += p['balance'] as BigInt;
    }
    for (final p in topN) {
      topSum += p['balance'] as BigInt;
    }

    double whaleConcentration = 0.0;
    if (totalSum != BigInt.zero) {
      whaleConcentration =
          double.parse(topSum.toString()) / double.parse(totalSum.toString());
    }

    final topAccounts = topN.map((e) => e['account'] as String).toList();
    return {
      'holders': parsed.length,
      'topHolders': topAccounts,
      'whaleConcentration': whaleConcentration,
    };
  }

  /// Try to fetch price from SaucerSwap
  Future<Map<String, dynamic>?> fetchTokenPrice(String tokenId) async {
    try {
      final url = Uri.parse('$saucerBase/$tokenId');
      final res = await http.get(url);
      if (res.statusCode != 200) return null;
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return {
        'priceUsd': data['priceUsd'] == null
            ? null
            : double.tryParse('${data['priceUsd']}'),
        'change24h': data['priceChange24h'] == null
            ? null
            : double.tryParse('${data['priceChange24h']}'),
      };
    } catch (_) {
      return null;
    }
  }

  /// ===========================
  ///  ALERT RULES
  /// ===========================

  final List<AlertRule> _rules = [];

  List<AlertRule> getRules() => List.unmodifiable(_rules);

  void addRule(AlertRule rule) {
    _rules.add(rule);
  }

  void removeRule(AlertRule rule) {
    _rules.remove(rule);
  }

  /// Run through rules and evaluate them
  Future<void> evaluateRules() async {
    for (final rule in _rules) {
      final token = await fetchTokenById(rule.tokenId);
      if (rule.shouldTrigger(token)) {
        await sendPushNotification(
          'Alert for ${token.symbol}',
          rule.buildMessage(token),
        );
      }
    }
  }

  /// ===========================
  ///  PUSH NOTIFICATIONS (stub)
  /// ===========================

  Future<void> sendPushNotification(String title, String body) async {
    // 🚨 Replace with Firebase Cloud Messaging integration
  }

  Future fetchTokensPage({required int limit, required int page}) async {}
}
