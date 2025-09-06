import 'token.dart';

enum AlertType { priceAbove, priceBelow, whaleConcentration }

class AlertRule {
  final String tokenId;
  final AlertType type;
  final double threshold;

  AlertRule({
    required this.tokenId,
    required this.type,
    required this.threshold,
  });

  bool shouldTrigger(Token token) {
    switch (type) {
      case AlertType.priceAbove:
        return (token.priceUsd ?? 0) > threshold;
      case AlertType.priceBelow:
        return (token.priceUsd ?? 0) < threshold;
      case AlertType.whaleConcentration:
        return (token.whaleConcentration) > threshold;
    }
  }

  String buildMessage(Token token) {
    switch (type) {
      case AlertType.priceAbove:
        return '${token.symbol} price is above $threshold USD';
      case AlertType.priceBelow:
        return '${token.symbol} price is below $threshold USD';
      case AlertType.whaleConcentration:
        return '${token.symbol} whale concentration exceeds ${(threshold * 100).toStringAsFixed(1)}%';
    }
  }
}
