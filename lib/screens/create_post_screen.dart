import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../models/neighborhood_model.dart';
import '../services/api_client.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/mohalla_background.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  String _category = 'PLUMBER';
  NeighborhoodModel? _neighborhood;
  List<NeighborhoodModel> _mohallas = [];
  bool _loading = true;
  bool _busy = false;
  String? _error;

  static const categories = {
    'PLUMBER': '🔧 Plumber',
    'ELECTRICIAN': '⚡ Electrician',
    'TOOL_BORROW': '🪛 Tool borrow',
    'CAR_HELP': '🚗 Car help',
    'MOVING_HELP': '📦 Moving help',
    'LOST_FOUND': '🔍 Lost & found',
    'FREE_GIVEAWAY': '🛒 Free / giveaway',
    'OTHER': '🤝 Other',
  };

  @override
  void initState() {
    super.initState();
    _loadMohallas();
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _loadMohallas() async {
    try {
      final api = context.read<ApiClient>();
      final data = await api.get('/api/neighborhoods/mine') as List<dynamic>;
      final list = data
          .map((e) => NeighborhoodModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      setState(() {
        _mohallas = list;
        _neighborhood = list.isNotEmpty ? list.first : null;
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _loading = false;
        _error = 'Join a mohalla first';
      });
    }
  }

  Future<void> _submit() async {
    if (_neighborhood == null) {
      setState(() => _error = 'Join a mohalla first');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final api = context.read<ApiClient>();
      await api.post('/api/posts', {
        'neighborhoodId': _neighborhood!.id,
        'category': _category,
        'title': _title.text.trim(),
        'description': _description.text.trim(),
      });
      if (!mounted) return;
      Navigator.of(context).pop();
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(() => _error = 'Could not create post');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MohallaBackground(
        child: SafeArea(
          bottom: false,
          child: _loading
              ? const Center(child: CircularProgressIndicator(color: AppColors.lantern))
              : MohallaSheetLayout(
                  headerPadding: const EdgeInsets.fromLTRB(12, 4, 20, 0),
                  header: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded, color: Colors.white),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Ask the\nmohalla',
                              style: AppTypography.pageTitle(color: Colors.white),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Neighbors nearby will see this in their feed.',
                              style: GoogleFonts.manrope(
                                color: Colors.white.withValues(alpha: 0.78),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  body: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DropdownButtonFormField<NeighborhoodModel>(
                        initialValue: _neighborhood,
                        items: _mohallas
                            .map((n) => DropdownMenuItem(value: n, child: Text(n.name)))
                            .toList(),
                        onChanged: (v) => setState(() => _neighborhood = v),
                        decoration: const InputDecoration(labelText: 'Mohalla'),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'What do you need?',
                        style: GoogleFonts.manrope(
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: categories.entries.map((e) {
                          final selected = _category == e.key;
                          return ChoiceChip(
                            label: Text(e.value),
                            selected: selected,
                            onSelected: (_) => setState(() => _category = e.key),
                            selectedColor: AppColors.forest,
                            labelStyle: GoogleFonts.manrope(
                              fontWeight: FontWeight.w600,
                              color: selected ? Colors.white : AppColors.forest,
                              fontSize: 13,
                            ),
                            backgroundColor: Colors.white,
                            side: BorderSide(
                              color: selected
                                  ? AppColors.forest
                                  : AppColors.sage.withValues(alpha: 0.2),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _title,
                        decoration: const InputDecoration(
                          labelText: 'Short title',
                          hintText: 'Need jump start near gate 3',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _description,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Details',
                          alignLabelWithHint: true,
                        ),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(_error!, style: GoogleFonts.manrope(color: AppColors.danger)),
                      ],
                      const Spacer(),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: _busy ? null : _submit,
                        child: _busy
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Post to mohalla'),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
