class GameEvent {
  final String id;
  final String match;
  final String question;
  final double priceYes;
  final double priceNo;
  final int traders;
  final String logo;

  GameEvent({
    required this.id,
    required this.match,
    required this.question,
    required this.priceYes,
    required this.priceNo,
    required this.traders,
    required this.logo,
  });
}
