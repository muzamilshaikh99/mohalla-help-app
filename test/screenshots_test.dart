import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mohalla_help_app/models/neighborhood_model.dart';
import 'package:mohalla_help_app/theme/app_colors.dart';
import 'package:mohalla_help_app/widgets/mohalla_background.dart';

/// Portfolio screenshots — navy header + bottom-pinned sheet (no empty bottom).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const size = Size(390, 844);
  const font = 'ScreenshotSans';
  final dha = NeighborhoodModel(
    id: 13,
    name: 'DHA Phase 7',
    inviteCode: 'DHA-PHASE-7',
    city: 'Karachi',
  );

  setUpAll(() async {
    await _loadFonts(font);
  });

  const pageTitleLight = TextStyle(
    fontFamily: font,
    fontSize: 34,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.8,
    height: 1.02,
    color: Colors.white,
  );

  ThemeData theme() {
    return ThemeData(
      useMaterial3: true,
      fontFamily: font,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        onPrimary: Colors.white,
        secondary: AppColors.lantern,
        surface: Colors.white,
        onSurface: AppColors.ink,
      ),
      scaffoldBackgroundColor: AppColors.primaryDeep,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(
            fontFamily: font,
            fontWeight: FontWeight.w800,
            fontSize: 15,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: const Size.fromHeight(52),
          side: const BorderSide(color: AppColors.primary),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        labelStyle: const TextStyle(fontFamily: font, color: AppColors.muted),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.secondary.withValues(alpha: 0.25)),
        ),
      ),
    );
  }

  Future<void> snap(WidgetTester tester, String name, Widget child) async {
    await tester.binding.setSurfaceSize(size);
    tester.view.devicePixelRatio = 3;
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme(),
        home: SizedBox(width: size.width, height: size.height, child: child),
      ),
    );
    await tester.pump();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../screenshots/$name.png'),
    );
  }

  Widget brand({bool compact = false}) {
    return Row(
      children: [
        Container(
          width: compact ? 36 : 44,
          height: compact ? 36 : 44,
          decoration: BoxDecoration(
            color: AppColors.lantern,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.diversity_3_rounded,
            color: AppColors.primaryDeep,
            size: compact ? 20 : 24,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'Mohalla',
                  style: TextStyle(
                    fontFamily: font,
                    fontSize: compact ? 20 : 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    color: Colors.white,
                  ),
                ),
                TextSpan(
                  text: ' Help',
                  style: TextStyle(
                    fontFamily: font,
                    fontSize: compact ? 20 : 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                    color: AppColors.lanternSoft,
                  ),
                ),
              ],
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  testWidgets('01_login', (tester) async {
    await snap(
      tester,
      '01_login',
      Scaffold(
        body: MohallaBackground(
          child: SafeArea(
            bottom: false,
            child: MohallaSheetLayout(
              headerPadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              header: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  brand(),
                  const SizedBox(height: 28),
                  const Text('Need a hand\non your street?', style: pageTitleLight),
                  const SizedBox(height: 10),
                  Text(
                    'Neighbors are waiting.',
                    style: TextStyle(
                      fontFamily: font,
                      fontSize: 15,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
              body: Column(
                children: [
                  TextFormField(
                    initialValue: '03009876543',
                    style: const TextStyle(fontFamily: font),
                    decoration: const InputDecoration(labelText: 'Phone'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    initialValue: 'muzammil1',
                    obscureText: true,
                    style: const TextStyle(fontFamily: font),
                    decoration: const InputDecoration(labelText: 'Password'),
                  ),
                  const Spacer(),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {},
                      child: const Text('Enter mohalla'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  });

  testWidgets('02_register', (tester) async {
    await snap(
      tester,
      '02_register',
      Scaffold(
        body: MohallaBackground(
          child: SafeArea(
            bottom: false,
            child: MohallaSheetLayout(
              header: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Join your\nmohalla', style: pageTitleLight),
                  const SizedBox(height: 8),
                  Text(
                    'One account — then unlock your street with an invite code.',
                    style: TextStyle(
                      fontFamily: font,
                      color: Colors.white.withValues(alpha: 0.78),
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
              body: Column(
                children: [
                  TextFormField(
                    initialValue: 'Muzammil',
                    style: const TextStyle(fontFamily: font),
                    decoration: const InputDecoration(labelText: 'Your name'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    initialValue: '03009876543',
                    style: const TextStyle(fontFamily: font),
                    decoration: const InputDecoration(labelText: 'Phone'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    initialValue: 'muzammil1',
                    obscureText: true,
                    style: const TextStyle(fontFamily: font),
                    decoration: const InputDecoration(labelText: 'Password'),
                  ),
                  const Spacer(),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {},
                      child: const Text('Create account'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  });

  testWidgets('03_join_mohalla', (tester) async {
    await snap(
      tester,
      '03_join_mohalla',
      Scaffold(
        body: MohallaBackground(
          child: SafeArea(
            bottom: false,
            child: MohallaSheetLayout(
              header: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Verify your\nmohalla', style: pageTitleLight),
                  const SizedBox(height: 8),
                  Text(
                    'Enter the invite code for your street.',
                    style: TextStyle(
                      fontFamily: font,
                      color: Colors.white.withValues(alpha: 0.78),
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    initialValue: 'DHA-PHASE-7',
                    style: const TextStyle(fontFamily: font),
                    decoration: const InputDecoration(labelText: 'Invite code'),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.mist,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.check_circle, color: AppColors.open),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'You are in DHA Phase 7 · Karachi',
                            style: TextStyle(
                              fontFamily: font,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {},
                      child: const Text('Join this mohalla'),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Areas from API',
                    style: TextStyle(fontFamily: font, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  _tile(dha),
                  _tile(
                    NeighborhoodModel(
                      id: 1,
                      name: 'Gulshan Block 7',
                      inviteCode: 'GULSHAN-BLOCK-7-TNZ4',
                      city: 'Karachi',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  });

  testWidgets('04_feed', (tester) async {
    await snap(
      tester,
      '04_feed',
      Scaffold(
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: AppColors.lantern,
          foregroundColor: AppColors.ink,
          onPressed: () {},
          icon: const Icon(Icons.add_rounded),
          label: const Text(
            'Ask for help',
            style: TextStyle(fontFamily: font, fontWeight: FontWeight.w800),
          ),
        ),
        body: MohallaBackground(
          child: SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: brand(compact: true),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 4, 16, 0),
                  child: Text(
                    'Assalamualaikum, Muzammil',
                    style: TextStyle(
                      fontFamily: font,
                      fontWeight: FontWeight.w600,
                      color: AppColors.lanternSoft,
                      fontSize: 14,
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: Text('Neighborhood\nneeds', style: pageTitleLight),
                ),
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      color: AppColors.parchment,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                    ),
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
                    child: ListView(
                      children: [
                        _postCard(
                          'Electrician',
                          'Need electrician near gate 4',
                          'Power trip in kitchen since evening. Looking for a trusted neighbor electrician.',
                          'Muzammil · DHA Phase 7',
                        ),
                        const SizedBox(height: 12),
                        _postCard(
                          'Tool borrow',
                          'Anyone have a drill?',
                          'Need a drill for 1 hour to hang shelves.',
                          'Muzammil · DHA Phase 7',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  });

  testWidgets('05_create_post', (tester) async {
    await snap(
      tester,
      '05_create_post',
      Scaffold(
        body: MohallaBackground(
          child: SafeArea(
            bottom: false,
            child: MohallaSheetLayout(
              header: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Ask the\nmohalla', style: pageTitleLight),
                  const SizedBox(height: 8),
                  Text(
                    'Tell neighbors what you need.',
                    style: TextStyle(
                      fontFamily: font,
                      color: Colors.white.withValues(alpha: 0.78),
                    ),
                  ),
                ],
              ),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const InputDecorator(
                    decoration: InputDecoration(labelText: 'Mohalla'),
                    child: Text('DHA Phase 7', style: TextStyle(fontFamily: font)),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'What do you need?',
                    style: TextStyle(fontFamily: font, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: [
                      Chip(
                        label: const Text('Electrician', style: TextStyle(fontFamily: font)),
                        backgroundColor: AppColors.primary,
                        labelStyle: const TextStyle(fontFamily: font, color: Colors.white),
                      ),
                      const Chip(
                        label: Text('Plumber', style: TextStyle(fontFamily: font)),
                      ),
                      const Chip(
                        label: Text('Tool borrow', style: TextStyle(fontFamily: font)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    initialValue: 'Need electrician near gate 4',
                    style: const TextStyle(fontFamily: font),
                    decoration: const InputDecoration(labelText: 'Short title'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    initialValue: 'Power trip in kitchen since evening.',
                    maxLines: 3,
                    style: const TextStyle(fontFamily: font),
                    decoration: const InputDecoration(labelText: 'Details'),
                  ),
                  const Spacer(),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {},
                      child: const Text('Post to mohalla'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  });

  testWidgets('06_post_detail', (tester) async {
    await snap(
      tester,
      '06_post_detail',
      Scaffold(
        body: MohallaBackground(
          child: SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 12, 20, 8),
                  child: Text(
                    'Electrician',
                    style: TextStyle(
                      fontFamily: font,
                      fontWeight: FontWeight.w700,
                      color: AppColors.lanternSoft,
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: Text(
                    'Need electrician near gate 4',
                    style: TextStyle(
                      fontFamily: font,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                      height: 1.1,
                      color: Colors.white,
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      color: AppColors.parchment,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                    ),
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Power trip in kitchen since evening. Looking for a trusted neighbor electrician.',
                          style: TextStyle(fontFamily: font, fontSize: 15, height: 1.4),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Muzammil · DHA Phase 7 · OPEN',
                          style: TextStyle(
                            fontFamily: font,
                            fontSize: 13,
                            color: AppColors.muted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 18),
                        OutlinedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.check_circle_outline),
                          label: const Text('Mark as Resolved'),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Chat',
                          style: TextStyle(
                            fontFamily: font,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: AppColors.mist,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Ali Neighbor',
                                  style: TextStyle(
                                    fontFamily: font,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.secondary,
                                  ),
                                ),
                                Text(
                                  'I can come in 20 mins — near gate 4.',
                                  style: TextStyle(fontFamily: font),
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
      ),
    );
  });
}

Future<void> _loadFonts(String family) async {
  final regular = File('/System/Library/Fonts/Supplemental/Arial.ttf');
  final bold = File('/System/Library/Fonts/Supplemental/Arial Bold.ttf');
  final loader = FontLoader(family);
  loader.addFont(Future.value(ByteData.sublistView(await regular.readAsBytes())));
  loader.addFont(Future.value(ByteData.sublistView(await bold.readAsBytes())));
  await loader.load();
}

Widget _postCard(String category, String title, String body, String meta) {
  const font = 'ScreenshotSans';
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.mist,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            category,
            style: const TextStyle(
              fontFamily: font,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          title,
          style: const TextStyle(
            fontFamily: font,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          body,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontFamily: font, color: AppColors.muted),
        ),
        const SizedBox(height: 12),
        Text(
          meta,
          style: const TextStyle(
            fontFamily: font,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.secondary,
          ),
        ),
      ],
    ),
  );
}

Widget _tile(NeighborhoodModel area) {
  const font = 'ScreenshotSans';
  return Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.secondary.withValues(alpha: 0.15)),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(area.name, style: const TextStyle(fontFamily: font, fontWeight: FontWeight.w800)),
              Text(
                '${area.city} · ${area.inviteCode}',
                style: const TextStyle(
                  fontFamily: font,
                  fontSize: 12,
                  color: AppColors.secondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const Icon(Icons.login_rounded, color: AppColors.lantern),
      ],
    ),
  );
}
