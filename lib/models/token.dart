class Token {
  final String id;
  final String symbol;
  final String name;
  final int decimals;
  final double totalSupply;
  final double? priceUsd;
  final double? change24h;
  final int holders;
  final double whaleConcentration;
  final int riskScore;
  final DateTime createdAt;

  Token({
    required this.id,
    required this.symbol,
    required this.name,
    required this.decimals,
    required this.totalSupply,
    this.priceUsd,
    this.change24h,
    required this.holders,
    required this.whaleConcentration,
    required this.riskScore,
    required this.createdAt,
  });

  factory Token.fromJson(Map<String, dynamic> json) {
    // tolerant parsing
    final createdRaw = json['created_timestamp']?.toString() ??
        json['createdAt']?.toString() ??
        '';
    DateTime createdAt;
    if (createdRaw.contains('T')) {
      createdAt = DateTime.tryParse(createdRaw) ?? DateTime.now();
    } else {
      final numVal = double.tryParse(createdRaw) ?? 0.0;
      createdAt = DateTime.fromMillisecondsSinceEpoch((numVal * 1000).toInt());
    }

    double? parseDouble(dynamic v) {
      if (v == null) return null;
      if (v is double) return v;
      if (v is int) return v.toDouble();
      return double.tryParse(v.toString());
    }

    int parseInt(dynamic v, [int fallback = 0]) {
      if (v == null) return fallback;
      if (v is int) return v;
      return int.tryParse(v.toString()) ?? fallback;
    }

    return Token(
      id: json['token_id'] ?? json['id'] ?? '',
      symbol: json['symbol'] ?? '',
      name: json['name'] ?? '',
      decimals: parseInt(json['decimals'], 0),
      totalSupply: double.tryParse(
              '${json['total_supply'] ?? json['totalSupply'] ?? 0}') ??
          0.0,
      priceUsd: parseDouble(json['priceUsd'] ?? json['price_usd']),
      change24h: parseDouble(json['change24h'] ??
          json['priceChange24h'] ??
          json['price_change_24h']),
      holders: parseInt(json['holders'], 0),
      whaleConcentration: parseDouble(
              json['whaleConcentration'] ?? json['whale_concentration']) ??
          0.0,
      riskScore: parseInt(json['riskScore'], 0),
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'token_id': id,
      'symbol': symbol,
      'name': name,
      'decimals': decimals,
      'total_supply': totalSupply,
      'priceUsd': priceUsd,
      'change24h': change24h,
      'holders': holders,
      'whaleConcentration': whaleConcentration,
      'riskScore': riskScore,
      'created_timestamp': createdAt.toIso8601String(),
    };
  }
}
