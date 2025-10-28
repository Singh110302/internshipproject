import '../../../core/services/api_service.dart';

class GameRepository {
  final ApiService apiService;

  GameRepository({required this.apiService});

  /// Fetches game event data. Currently returns mock data for development.
  /// When API is ready, will fetch from '/api/game/events' endpoint.
  Future<List<Map<String, dynamic>>> fetchGameEvents() async {
    // For development, return mock data
    final now = DateTime.now();
    return [
      {
        'id': '1',
        'match': 'IND vs AUS',
        'question': 'Will India win the match?',
        'priceYes': 7.5,
        'priceNo': 2.5,
        'traders': 100,
        'volume': 250,
        'startedAt': now.subtract(const Duration(hours: 1)).toIso8601String(),
        'endsAt': now.add(const Duration(hours: 5)).toIso8601String(),
        'icon': 'assets/icons/game_logo.png'
      },
      {
        'id': '2',
        'match': 'ENG vs NZ',
        'question': 'Which team will win the toss?',
        'priceYes': 5.0,
        'priceNo': 5.0,
        'traders': 75,
        'volume': 180,
        'startedAt': now.subtract(const Duration(minutes: 30)).toIso8601String(),
        'endsAt': now.add(const Duration(hours: 4)).toIso8601String(),
        'icon': 'assets/icons/game_logo.png'
      },
      {
        'id': '3',
        'match': 'SA vs PAK',
        'question': 'Will there be a century in the match?',
        'priceYes': 6.5,
        'priceNo': 3.5,
        'traders': 120,
        'volume': 300,
        'startedAt': now.toIso8601String(),
        'endsAt': now.add(const Duration(hours: 6)).toIso8601String(),
        'icon': 'assets/icons/game_logo.png'
      }
    ];

    // When API is ready, uncomment this code:
    /*
    try {
      final json = await apiService.get('/api/game/events');
      if (json == null) return [];

      final items = json is List ? json : (json['events'] ?? []);
      return (items as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (e) {
      print('Error fetching game events: $e');
      return [];
    }
    */
  }
}
