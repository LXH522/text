import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/circle.dart';
import '../services/api_service.dart';

final circlesProvider = StateNotifierProvider<CirclesNotifier, AsyncValue<List<Circle>>>((ref) {
  return CirclesNotifier();
});

class CirclesNotifier extends StateNotifier<AsyncValue<List<Circle>>> {
  CirclesNotifier() : super(const AsyncValue.loading()) {
    loadCircles();
  }

  Future<void> loadCircles() async {
    try {
      final response = await ApiService.get('/circles');
      final circles = (response as List).map((c) => Circle.fromJson(c)).toList();
      state = AsyncValue.data(circles);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> createCircle(String name, String description, String category) async {
    try {
      final response = await ApiService.post('/circles', {
        'name': name,
        'description': description,
        'category': category,
      });
      final newCircle = Circle.fromJson(response);
      final currentCircles = state.value ?? [];
      state = AsyncValue.data([newCircle, ...currentCircles]);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> joinCircle(int circleId) async {
    try {
      await ApiService.post('/circles/$circleId/join', {});
      await loadCircles();
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> leaveCircle(int circleId) async {
    try {
      await ApiService.post('/circles/$circleId/leave', {});
      await loadCircles();
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}
