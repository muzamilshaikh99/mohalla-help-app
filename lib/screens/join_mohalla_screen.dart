import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../models/neighborhood_model.dart';
import '../providers/auth_provider.dart';
import '../services/api_client.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/app_loader.dart';
import '../widgets/mohalla_background.dart';

class JoinMohallaScreen extends StatefulWidget {
  const JoinMohallaScreen({super.key});

  @override
  State<JoinMohallaScreen> createState() => _JoinMohallaScreenState();
}

class _JoinMohallaScreenState extends State<JoinMohallaScreen> {
  final _code = TextEditingController();
  List<NeighborhoodModel> _areas = [];
  bool _loadingAreas = true;
  bool _busy = false;
  String? _error;
  String? _areasError;
  NeighborhoodModel? _joined;
  String _cityFilter = 'Karachi';

  @override
  void initState() {
    super.initState();
    _loadAreas();
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _loadAreas() async {
    setState(() {
      _loadingAreas = true;
      _areasError = null;
    });
    try {
      final api = context.read<ApiClient>();
      final path = _cityFilter.isEmpty
          ? '/api/neighborhoods'
          : '/api/neighborhoods?city=${Uri.encodeQueryComponent(_cityFilter)}';
      final data = await api.get(path) as List<dynamic>;
      setState(() {
        _areas = data
            .map((e) => NeighborhoodModel.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      });
    } on ApiException catch (e) {
      setState(() => _areasError = e.message);
    } catch (_) {
      setState(() => _areasError = 'Could not load areas');
    } finally {
      if (mounted) setState(() => _loadingAreas = false);
    }
  }

  Future<void> _join([String? code]) async {
    final invite = (code ?? _code.text).trim();
    if (invite.isEmpty) {
      setState(() => _error = 'Enter or select an invite code');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _code.text = invite;
    });
    try {
      final api = context.read<ApiClient>();
      final data = await api.post('/api/neighborhoods/join', {
        'inviteCode': invite,
      });
      setState(() {
        _joined = NeighborhoodModel.fromJson(Map<String, dynamic>.from(data as Map));
      });
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(() => _error = 'Could not join mohalla');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MohallaBackground(
        child: Stack(
          fit: StackFit.expand,
          children: [
            SafeArea(
              bottom: false,
              child: MohallaSheetLayout(
                headerPadding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                header: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: _busy
                              ? null
                              : () async {
                                  await context.read<AuthProvider>().logout();
                                },
                          child: Text(
                            'Logout',
                            style: GoogleFonts.manrope(
                              color: AppColors.lanternSoft,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Verify your\nmohalla',
                            style: AppTypography.pageTitle(color: Colors.white),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Pick your area from the list, or paste a code.',
                            style: GoogleFonts.manrope(
                              fontSize: 15,
                              color: Colors.white.withValues(alpha: 0.78),
                              height: 1.45,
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
                    TextField(
                      controller: _code,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        labelText: 'Invite code',
                        hintText: 'Select an area below',
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(_error!, style: GoogleFonts.manrope(color: AppColors.danger)),
                    ],
                    if (_joined != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.mist,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle, color: AppColors.open),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'You’re in ${_joined!.name}'
                                '${_joined!.city != null ? ' · ${_joined!.city}' : ''}',
                                style: GoogleFonts.manrope(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _busy ? null : () => _join(),
                      child: _busy
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Join this mohalla'),
                    ),
                    const SizedBox(height: 28),
                    Row(
                      children: [
                        Text(
                          'Areas from API',
                          style: GoogleFonts.manrope(
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                        const Spacer(),
                        DropdownButton<String>(
                          value: _cityFilter,
                          underline: const SizedBox.shrink(),
                          items: const [
                            DropdownMenuItem(value: 'Karachi', child: Text('Karachi')),
                            DropdownMenuItem(value: 'Lahore', child: Text('Lahore')),
                            DropdownMenuItem(value: '', child: Text('All')),
                          ],
                          onChanged: (v) {
                            setState(() => _cityFilter = v ?? 'Karachi');
                            _loadAreas();
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (_loadingAreas)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
                      )
                    else if (_areasError != null)
                      Text(_areasError!, style: GoogleFonts.manrope(color: AppColors.danger))
                    else if (_areas.isEmpty)
                      Text('No areas yet', style: GoogleFonts.manrope(color: AppColors.muted))
                    else
                      ..._areas.map(
                        (area) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: InkWell(
                            onTap: _busy ? null : () => _join(area.inviteCode),
                            borderRadius: BorderRadius.circular(14),
                            child: Ink(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppColors.sage.withValues(alpha: 0.15),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          area.name,
                                          style: GoogleFonts.manrope(
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.ink,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${area.city ?? ''} · ${area.inviteCode}',
                                          style: GoogleFonts.manrope(
                                            fontSize: 12,
                                            color: AppColors.sage,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.login_rounded, color: AppColors.lantern),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (_busy) const AppLoaderOverlay(message: 'Joining mohalla…'),
          ],
        ),
      ),
    );
  }
}
