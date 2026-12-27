import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_info.dart';
import 'feedback/feedback_notes.dart' show feedbackRoutesProvider;
import 'feedback/feedback_ui.dart';
import 'providers/palette_provider.dart';
import 'providers/slow_frames_provider.dart';
import 'providers/theme_mode_provider.dart';
import 'screens/main_menu_screen.dart';
import 'theme/frame_style.dart';
import 'theme/stitched_ink.dart';
import 'widgets/slow_frames_overlay.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // The app's fonts are under the SIL Open Font License, which asks that
  // their licence travel with them: it shows in the app's licences.
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const [
      'Pixelify Sans',
    ], await rootBundle.loadString('assets/fonts/PixelifySans-OFL.txt'));
    yield LicenseEntryWithLineBreaks(const [
      'Spectral',
    ], await rootBundle.loadString('assets/fonts/Spectral-OFL.txt'));
    yield LicenseEntryWithLineBreaks(const [
      'IM FELL English SC',
    ], await rootBundle.loadString('assets/fonts/IMFellEnglishSC-OFL.txt'));
  });
  // The frames' pieces, small, loaded while the menu opens.
  FrameImages.preloadAll();
  runApp(const ProviderScope(child: MyApp()));
}

/// The widest the app draws; a larger window leaves margins either side.
const double _maxAppWidth = 1280;

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = ref.watch(appPaletteProvider);
    final themeMode = ref.watch(themeModeProvider);
    return MaterialApp(
      title: AppInfo.displayName,
      themeMode: themeMode,
      theme: buildAppTheme(palette.schemeFor(Brightness.light)),
      darkTheme: buildAppTheme(palette.schemeFor(Brightness.dark)),
      navigatorKey: ref.watch(feedbackNavigatorKeyProvider),
      navigatorObservers: [
        ref.watch(slowFrameRoutesProvider),
        ref.watch(feedbackRoutesProvider),
      ],
      builder: (context, child) => Stack(
        textDirection: TextDirection.ltr,
        fit: StackFit.expand,
        children: [
          SlowFramesOverlay(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                // On a big window the app keeps to a readable width, centred.
                child: LayoutBuilder(
                  builder: (context, box) {
                    final margin = math.max(
                      0.0,
                      (box.maxWidth - _maxAppWidth) / 2,
                    );
                    // Every page is told the room it really has: the screen
                    // less the phone's bars, the 12 dp kept at the foot and
                    // the side margins. A layout counted from
                    // MediaQuery.sizeOf is then the layout on the screen.
                    return Padding(
                      padding: EdgeInsets.symmetric(horizontal: margin),
                      child: MediaQuery(
                        data: MediaQuery.of(context).copyWith(
                          size: Size(box.maxWidth - 2 * margin, box.maxHeight),
                        ),
                        child: child ?? const SizedBox.shrink(),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          // Over every screen, in the corner (the status bar's strip).
          const FeedbackButton(),
        ],
      ),
      home: const MainMenuScreen(),
    );
  }
}
