import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../models/post_model.dart';
import '../providers/auth_provider.dart';
import '../services/api_client.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/brand_mark.dart';
import '../widgets/help_post_card.dart';
import '../widgets/mohalla_background.dart';
import 'create_post_screen.dart';
import 'join_mohalla_screen.dart';
import 'post_detail_screen.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  List<PostModel> _posts = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final api = context.read<ApiClient>();
      final data = await api.get('/api/posts') as List<dynamic>;
      setState(() {
        _posts = data
            .map((e) => PostModel.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      });
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(() => _error = 'Failed to load feed');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CreatePostScreen()),
          );
          _load();
        },
        icon: const Icon(Icons.add_rounded),
        label: Text(
          'Ask for help',
          style: GoogleFonts.manrope(fontWeight: FontWeight.w800),
        ),
      ),
      body: MohallaBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
                child: Row(
                  children: [
                    const Expanded(child: BrandMark(compact: true, light: true)),
                    IconButton(
                      tooltip: 'Join mohalla',
                      onPressed: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const JoinMohallaScreen()),
                        );
                        _load();
                      },
                      icon: Icon(
                        Icons.home_work_outlined,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Logout',
                      onPressed: () async {
                        await context.read<AuthProvider>().logout();
                      },
                      icon: Icon(
                        Icons.logout_rounded,
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Assalamualaikum${user != null ? ', ${user.name.split(' ').first}' : ''}',
                      style: GoogleFonts.manrope(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.lanternSoft,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Neighborhood\nneeds',
                      style: AppTypography.pageTitle(color: Colors.white),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: AppColors.parchment,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                    child: RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: _load,
                      child: _loading
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: const [
                                SizedBox(height: 120),
                                Center(
                                  child: CircularProgressIndicator(color: AppColors.primary),
                                ),
                              ],
                            )
                          : _error != null
                              ? ListView(
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  children: [
                                    _EmptyState(
                                      title: 'Couldn’t load posts',
                                      subtitle: _error!,
                                      actionLabel: 'Retry',
                                      onAction: _load,
                                    ),
                                  ],
                                )
                              : _posts.isEmpty
                                  ? ListView(
                                      physics: const AlwaysScrollableScrollPhysics(),
                                      children: [
                                        _EmptyState(
                                          title: 'Quiet street tonight',
                                          subtitle:
                                              'Join a mohalla, then post the first help request.',
                                          actionLabel: 'Join mohalla',
                                          onAction: () async {
                                            await Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (_) => const JoinMohallaScreen(),
                                              ),
                                            );
                                            _load();
                                          },
                                        ),
                                      ],
                                    )
                                  : ListView.separated(
                                      physics: const AlwaysScrollableScrollPhysics(),
                                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
                                      itemCount: _posts.length,
                                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                                      itemBuilder: (context, index) {
                                        final post = _posts[index];
                                        return HelpPostCard(
                                          post: post,
                                          onTap: () async {
                                            await Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (_) => PostDetailScreen(
                                                  postId: post.id,
                                                  currentUserId: user!.id,
                                                ),
                                              ),
                                            );
                                            _load();
                                          },
                                        );
                                      },
                                    ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onAction;

  const _EmptyState({
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 48, 32, 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.mist,
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Icon(Icons.nightlight_round, color: AppColors.sage, size: 34),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.sectionTitle(),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: GoogleFonts.manrope(color: AppColors.muted, height: 1.4),
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: onAction, child: Text(actionLabel)),
        ],
      ),
    );
  }
}
