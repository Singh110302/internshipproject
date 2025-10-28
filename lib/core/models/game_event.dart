class GameEvent {
  const GameEvent({
    required this.id,
    required this.match,
    required this.question,
    required this.traders,
    required this.volume,
    required this.startedAt,
    required this.endsAt,
    required this.priceYes,
    required this.priceNo,
    this.icon,
  });

  final String id;
  final String match;
  final String question;
  final int traders;
  final int volume;
  final DateTime startedAt;
  final DateTime endsAt;
  final double priceYes;
  final double priceNo;
  final String? icon;

  factory GameEvent.fromJson(Map<String, dynamic> json) {
    return GameEvent(
      id: json['id']?.toString() ?? '',
      match: json['match']?.toString() ?? '',
      question: json['question']?.toString() ?? '',
      traders: (json['traders'] is num) ? (json['traders'] as num).toInt() : 0,
      volume: (json['volume'] is num) ? (json['volume'] as num).toInt() : 0,
      startedAt: DateTime.tryParse(json['startedAt']?.toString() ?? '') ?? DateTime.now(),
      endsAt: DateTime.tryParse(json['endsAt']?.toString() ?? '') ?? DateTime.now().add(const Duration(hours: 1)),
      priceYes: (json['priceYes'] is num) ? (json['priceYes'] as num).toDouble() : 0.0,
      priceNo: (json['priceNo'] is num) ? (json['priceNo'] as num).toDouble() : 0.0,
      icon: json['icon']?.toString(),
    );
  }
}
