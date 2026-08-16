import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../models/message_model.dart';
import '../models/post_model.dart';
import '../services/api_client.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/mohalla_background.dart';

class PostDetailScreen extends StatefulWidget {
  final int postId;
  final int currentUserId;

  const PostDetailScreen({
    super.key,
    required this.postId,
    required this.currentUserId,
  });

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  PostModel? _post;
  List<MessageModel> _messages = [];
  final _messageCtrl = TextEditingController();
  bool _loading = true;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final api = context.read<ApiClient>();
      final postJson = await api.get('/api/posts/${widget.postId}');
      final messagesJson =
          await api.get('/api/posts/${widget.postId}/messages') as List<dynamic>;
      setState(() {
        _post = PostModel.fromJson(Map<String, dynamic>.from(postJson as Map));
        _messages = messagesJson
            .map((e) => MessageModel.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      });
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(() => _error = 'Failed to load post');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _offerHelp() async {
    setState(() => _busy = true);
    try {
      final api = context.read<ApiClient>();
      await api.post('/api/posts/${widget.postId}/help', {'message': 'I can help!'});
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Offer sent', style: GoogleFonts.manrope()),
          backgroundColor: AppColors.forest,
        ),
      );
      await _load();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resolve() async {
    setState(() => _busy = true);
    try {
      final api = context.read<ApiClient>();
      await api.post('/api/posts/${widget.postId}/resolve', {});
      await _load();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _send() async {
    final text = _messageCtrl.text.trim();
    if (text.isEmpty) return;
    try {
      final api = context.read<ApiClient>();
      final data = await api.post('/api/posts/${widget.postId}/messages', {'text': text});
      final msg = MessageModel.fromJson(Map<String, dynamic>.from(data as Map));
      setState(() {
        _messages = [..._messages, msg];
        _messageCtrl.clear();
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.forest)),
      );
    }
    if (_error != null || _post == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(_error ?? 'Not found')),
      );
    }

    final post = _post!;
    final isAuthor = post.author.id == widget.currentUserId;

    return Scaffold(
      body: MohallaBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 16, 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                    ),
                    Expanded(
                      child: Text(
                        post.categoryLabel,
                        style: GoogleFonts.manrope(
                          fontWeight: FontWeight.w700,
                          color: AppColors.lanternSoft,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Text(
                  post.title,
                  style: AppTypography.pageTitle(color: Colors.white).copyWith(fontSize: 28),
                ),
              ),
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: AppColors.parchment,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                          children: [
                            Text(
                              post.description,
                              style: GoogleFonts.manrope(
                                fontSize: 15,
                                color: AppColors.ink,
                                height: 1.45,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              '${post.author.name} · ${post.neighborhoodName} · ${post.status}',
                              style: GoogleFonts.manrope(
                                fontSize: 13,
                                color: AppColors.muted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 18),
                            if (!isAuthor && post.status != 'RESOLVED')
                              FilledButton.icon(
                                onPressed: _busy ? null : _offerHelp,
                                icon: const Icon(Icons.handshake_rounded),
                                label: const Text('I Can Help'),
                              ),
                            if (isAuthor && post.status != 'RESOLVED')
                              OutlinedButton.icon(
                                onPressed: _busy ? null : _resolve,
                                icon: const Icon(Icons.check_circle_outline),
                                label: const Text('Mark as Resolved'),
                              ),
                            const SizedBox(height: 24),
                            Text(
                              'Chat',
                              style: AppTypography.sectionTitle(),
                            ),
                            const SizedBox(height: 10),
                            if (_messages.isEmpty)
                              Text(
                                'No messages yet — say salaam.',
                                style: GoogleFonts.manrope(color: AppColors.muted),
                              ),
                            ..._messages.map((m) {
                              final mine = m.sender.id == widget.currentUserId;
                              return Align(
                                alignment:
                                    mine ? Alignment.centerRight : Alignment.centerLeft,
                                child: Container(
                                  margin: const EdgeInsets.symmetric(vertical: 4),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                  constraints: const BoxConstraints(maxWidth: 280),
                                  decoration: BoxDecoration(
                                    color: mine ? AppColors.forest : AppColors.mist,
                                    borderRadius: BorderRadius.only(
                                      topLeft: const Radius.circular(16),
                                      topRight: const Radius.circular(16),
                                      bottomLeft: Radius.circular(mine ? 16 : 4),
                                      bottomRight: Radius.circular(mine ? 4 : 16),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        m.sender.name,
                                        style: GoogleFonts.manrope(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: mine
                                              ? AppColors.lanternSoft
                                              : AppColors.sage,
                                        ),
                                      ),
                                      Text(
                                        m.text,
                                        style: GoogleFonts.manrope(
                                          color: mine ? Colors.white : AppColors.ink,
                                          height: 1.35,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 10, 12, 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border(
                            top: BorderSide(color: AppColors.sage.withValues(alpha: 0.12)),
                          ),
                        ),
                        child: SafeArea(
                          top: false,
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _messageCtrl,
                                  decoration: const InputDecoration(
                                    hintText: 'Type a message…',
                                    isDense: true,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton.filled(
                                onPressed: _send,
                                style: IconButton.styleFrom(
                                  backgroundColor: AppColors.lantern,
                                  foregroundColor: AppColors.ink,
                                ),
                                icon: const Icon(Icons.send_rounded),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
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
