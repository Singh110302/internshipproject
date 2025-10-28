API Integration guide (Provider + ApiService)

Overview
--------
This project uses a lightweight `ApiService` wrapper around `package:http` and a `GameProvider` ChangeNotifier. The provider fetches game events via `GameRepository` and exposes them to widgets.

Files added
-----------
- `lib/core/services/api_service.dart` - small HTTP wrapper with `get` and `post` helpers.
- `lib/features/game/data/models/game_event_model.dart` - example model `GameEvent`.
- `lib/features/game/data/game_repository.dart` - repository that talks to the API via `ApiService`.
- `lib/features/game/presentation/providers/game_provider.dart` - `ChangeNotifier` that fetches events and exposes loading/error/data.

Quick usage
-----------
1. Update `ApiService` baseUrl or pass a custom `ApiService(baseUrl: 'https://your-api/')` when creating the `GameRepository` in `main.dart`.

2. Replace endpoint paths in `GameRepository.fetchGameEvents()` to match your API (e.g. `/v1/events`).

3. If your Postman export requires headers (auth token), pass headers when calling `ApiService.get` or set `defaultHeaders` when constructing `ApiService`.

Postman -> Flutter
------------------
If you have a Postman collection or example request, do the following:
- Copy the request URL and path. Put the base URL into `ApiService(baseUrl: 'https://api.example.com')` and the path into repository methods (e.g. `get('/game/events')`).
- If Postman uses headers (Authorization: Bearer <token>), either add the header through `ApiService(defaultHeaders: {...})` or pass per-request headers: `apiService.get('/path', headers: {'Authorization': 'Bearer ...'})`.
- For POST/PUT requests with JSON body, pass `body: {...}` to `apiService.post(...)` and the service will JSON-encode it.

Example: if Postman GET is `https://api.example.com/v1/game/events?limit=20`
- set `ApiService(baseUrl: 'https://api.example.com')`
- in repository call `apiService.get('/v1/game/events?limit=20')`

How to test locally
-------------------
- Run `flutter pub get`
- Run the app on a simulator/device
- `GameProvider` will attempt to fetch events on `GameDashboardScreen` after the first frame. You can also call `context.read<GameProvider>().fetchEvents()` manually (e.g. from a button).

If you want, paste a Postman request or a sample JSON response here and I will update `GameEvent.fromJson` and repository parsing to match it exactly.
