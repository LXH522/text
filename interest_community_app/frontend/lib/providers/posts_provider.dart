import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/post.dart';
import '../models/comment.dart';
import '../services/api_service.dart';

final postsProvider = StateNotifierProvider<PostsNotifier, AsyncValue<List<Post>>>((ref) {
  return PostsNotifier();
});

class PostsNotifier extends StateNotifier<AsyncValue<List<Post>>> {
  PostsNotifier() : super(const AsyncValue.loading()) {
    loadPosts();
  }

  Future<void> loadPosts() async {
    try {
      final response = await ApiService.get('/posts');
      final posts = (response as List).map((p) => Post.fromJson(p)).toList();
      state = AsyncValue.data(posts);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> createPost(String content, {int? circleId}) async {
    try {
      final response = await ApiService.post('/posts', {
        'content': content,
        if (circleId != null) 'circle_id': circleId,
      });
      final newPost = Post.fromJson(response);
      final currentPosts = state.value ?? [];
      state = AsyncValue.data([newPost, ...currentPosts]);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> likePost(int postId) async {
    try {
      await ApiService.post('/posts/$postId/like', {});
      await loadPosts();
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> unlikePost(int postId) async {
    try {
      await ApiService.delete('/posts/$postId/like');
      await loadPosts();
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> deletePost(int postId) async {
    try {
      await ApiService.delete('/posts/$postId');
      final currentPosts = state.value ?? [];
      state = AsyncValue.data(currentPosts.where((p) => p.id != postId).toList());
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<List<Comment>> getComments(int postId) async {
    try {
      final response = await ApiService.get('/posts/$postId/comments');
      return (response as List).map((c) => Comment.fromJson(c)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> addComment(int postId, String content) async {
    try {
      await ApiService.post('/posts/$postId/comments', {'content': content});
      await loadPosts();
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}
