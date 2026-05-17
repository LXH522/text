import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/circles_provider.dart';
import '../providers/posts_provider.dart';
import '../models/post.dart';
import '../services/api_service.dart';

class CircleDetailScreen extends ConsumerStatefulWidget {
  final int circleId;

  const CircleDetailScreen({super.key, required this.circleId});

  @override
  ConsumerState<CircleDetailScreen> createState() => _CircleDetailScreenState();
}

class _CircleDetailScreenState extends ConsumerState<CircleDetailScreen> {
  List<Post> _circlePosts = [];
  bool _isLoading = true;
  bool _isJoined = false;

  @override
  void initState() {
    super.initState();
    _loadCirclePosts();
    _checkMembership();
  }

  Future<void> _loadCirclePosts() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.get('/circles/${widget.circleId}/posts');
      final posts = (response as List).map((p) => Post.fromJson(p)).toList();
      setState(() {
        _circlePosts = posts;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _checkMembership() async {
    try {
      final response = await ApiService.get('/circles/${widget.circleId}');
      setState(() {
        _isJoined = true;
      });
    } catch (e) {
      setState(() {
        _isJoined = false;
      });
    }
  }

  Future<void> _joinCircle() async {
    await ref.read(circlesProvider.notifier).joinCircle(widget.circleId);
    setState(() => _isJoined = true);
  }

  Future<void> _leaveCircle() async {
    await ref.read(circlesProvider.notifier).leaveCircle(widget.circleId);
    setState(() => _isJoined = false);
  }

  @override
  Widget build(BuildContext context) {
    final circlesState = ref.watch(circlesProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Circle'),
      ),
      body: circlesState.when(
        data: (circles) {
          final circle = circles.firstWhere(
            (c) => c.id == widget.circleId,
            orElse: () => throw Exception('Circle not found'),
          );

          return Column(
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                ),
                child: Column(
                  children: [
                    Text(
                      circle.name,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (circle.description != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        circle.description!,
                        textAlign: TextAlign.center,
                      ),
                    ],
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.people, size: 20),
                        const SizedBox(width: 4),
                        Text('${circle.memberCount} members'),
                        if (circle.category != null) ...[
                          const SizedBox(width: 16),
                          Chip(label: Text(circle.category!)),
                        ],
                      ],
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _isJoined ? _leaveCircle : _joinCircle,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isJoined ? Colors.red : Theme.of(context).primaryColor,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(_isJoined ? 'Leave Circle' : 'Join Circle'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : RefreshIndicator(
                        onRefresh: _loadCirclePosts,
                        child: _circlePosts.isEmpty
                            ? const Center(child: Text('No posts in this circle'))
                            : ListView.builder(
                                padding: const EdgeInsets.all(16),
                                itemCount: _circlePosts.length,
                                itemBuilder: (context, index) {
                                  return Card(
                                    margin: const EdgeInsets.only(bottom: 16),
                                    child: Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              CircleAvatar(
                                                backgroundColor: Theme.of(context).primaryColor,
                                                child: Text(
                                                  _circlePosts[index].username?[0].toUpperCase() ?? 'U',
                                                  style: const TextStyle(color: Colors.white),
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Text(
                                                _circlePosts[index].username ?? 'Unknown',
                                                style: const TextStyle(fontWeight: FontWeight.bold),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 12),
                                          Text(_circlePosts[index].content),
                                          const SizedBox(height: 12),
                                          Row(
                                            children: [
                                              Icon(Icons.favorite, size: 20, color: Colors.grey[600]),
                                              const SizedBox(width: 4),
                                              Text('${_circlePosts[index].likeCount}'),
                                              const SizedBox(width: 16),
                                              Icon(Icons.comment, size: 20, color: Colors.grey[600]),
                                              const SizedBox(width: 4),
                                              Text('${_circlePosts[index].commentCount}'),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
      ),
    );
  }
}
