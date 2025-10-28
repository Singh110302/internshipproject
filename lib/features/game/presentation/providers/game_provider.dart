import 'package:flutter/foundation.dart';
import '../../../../core/models/game_event.dart';

import '../../data/game_repository.dart';

class GameProvider extends ChangeNotifier {
  final GameRepository repository;
  final List<GameEvent> _events = [];

  GameProvider({required this.repository});

  List<GameEvent> get events => List.unmodifiable(_events);

  Future<void> fetchEvents() async {
    try {
      final eventData = await repository.fetchGameEvents();
      _events.clear();
      
      for (final data in eventData) {
        try {
          final event = GameEvent.fromJson(data);
          _events.add(event);
        } catch (e) {
          print('Error parsing event data: $e');
          // Skip invalid events
        }
      }
      
      notifyListeners();
    } catch (e) {
      print('Error in GameProvider.fetchEvents: $e');
      // Handle error as needed
    }
  }
}