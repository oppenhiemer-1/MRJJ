// Walks the rep's main screens in the real app on an iOS simulator, signed in against a local
// server with demo data, and asks the host to take full-screen simulator screenshots: each shot
// drops a `.request` file in SHOTS_DIR, which .github/workflows/ios-simulator.yml turns into a PNG.
// Once the app is up it drops `video.start` and the host records the screen from then on; HOLD_MS
// keeps each shown screen still for a moment so the recording is easy to follow.
//
// flutter test integration_test/iphone_tour_test.dart -d <simulator> --dart-define=API_BASE=...
//   --dart-define=SHOTS_DIR=... --dart-define=TOUR_PASSWORD=... --dart-define=TOUR_STORE=...
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart' show Icons;
import 'package:mrj/core/l10n/app_localizations.dart';
import 'package:mrj/main.dart' as app;

const _shots = String.fromEnvironment('SHOTS_DIR');
const _user = String.fromEnvironment('TOUR_USER', defaultValue: 'rep01');
const _password = String.fromEnvironment('TOUR_PASSWORD');
const _store = String.fromEnvironment('TOUR_STORE');
const _hold = int.fromEnvironment('HOLD_MS');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final l = lookupL10n(const Locale('ar'));

  testWidgets('iPhone tour', (t) async {
    var count = 0;

    // Real time passes in an integration test; pump so the frames keep up.
    Future<void> settle([int ms = 800]) async {
      final end = DateTime.now().add(Duration(milliseconds: ms));
      while (DateTime.now().isBefore(end)) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
        await t.pump();
      }
    }

    Future<void> until(Finder f, {int seconds = 30}) async {
      final end = DateTime.now().add(Duration(seconds: seconds));
      while (f.evaluate().isEmpty) {
        if (DateTime.now().isAfter(end)) throw TestFailure('Timed out after ${seconds}s waiting for $f');
        await Future<void>.delayed(const Duration(milliseconds: 200));
        await t.pump();
      }
    }

    Future<void> shot(String name) async {
      await settle();
      if (_shots.isEmpty) return;
      final request = File('$_shots/${(++count).toString().padLeft(2, '0')}_$name.request')..writeAsStringSync('');
      for (var i = 0; i < 100 && request.existsSync(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      if (_hold > 0) await settle(_hold);
    }

    Future<void> startVideo() async {
      if (_shots.isEmpty) return;
      final start = File('$_shots/video.start')..writeAsStringSync('');
      for (var i = 0; i < 100 && start.existsSync(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
    }

    Future<void> tap(Finder f, {int seconds = 30}) async {
      await until(f, seconds: seconds);
      await t.tap(f.first, warnIfMissed: false);
      await settle(600);
    }

    bool shows(String text) => find.text(text).evaluate().isNotEmpty;

    try {
      app.main(const []);
      await until(find.text(l.signIn), seconds: 60);
      await startVideo();
      await shot('login');

      await t.enterText(find.byType(EditableText).at(0), _user);
      await t.enterText(find.byType(EditableText).at(1), _password);
      FocusManager.instance.primaryFocus?.unfocus();
      await tap(find.text(l.signIn));
      await until(find.text(l.repStartShift), seconds: 60);
      await settle(4000); // first sync
      await shot('home');

      await tap(find.text(l.repStartShift));
      await until(find.text(l.trackingContinue));
      await shot('tracking_disclosure');
      await tap(find.text(l.trackingContinue));
      await settle(3000);
      if (shows(l.trackingAllowAlways)) {
        await shot('tracking_always');
        await tap(find.text(l.trackingAllowAlways));
        await settle(3000);
      }
      await until(find.text(l.repEndShift));
      await shot('home_shift_active');

      await tap(find.text(l.repTabStores));
      await settle(2000);
      await shot('stores');

      await t.enterText(find.byType(EditableText).first, _store);
      FocusManager.instance.primaryFocus?.unfocus();
      // The list row, not the search field holding the same text.
      await tap(find.byWidgetPredicate((w) => w is Text && w.data == _store), seconds: 60);
      await until(find.byWidgetPredicate((w) => w is Text && (w.data == l.repCheckIn || w.data == l.repContinueVisit)));
      await shot('store_detail');

      await tap(find.text(shows(l.repCheckIn) ? l.repCheckIn : l.repContinueVisit));
      await settle(3000);
      if (shows(l.repContinueAnyway)) {
        await shot('check_in_warning');
        await tap(find.text(l.repContinueAnyway));
      }
      await until(find.text(l.repCheckOut));
      await shot('visit');

      await tap(find.text('٤'));
      await t.enterText(find.byType(EditableText).last, 'Fridge restocked, all flavours on the shelf.');
      FocusManager.instance.primaryFocus?.unfocus();
      await shot('visit_filled');

      await tap(find.text(l.repCheckOut));
      await until(find.text(l.repCheckIn));
      await shot('store_after_visit');

      await Navigator.of(t.element(find.text(l.repCheckIn))).maybePop();
      await settle(1500);
      await tap(find.text(l.repTabTasks));
      await shot('tasks');
      await tap(find.text(l.repTabSync));
      await shot('sync');

      await tap(find.text(l.repTabStores));
      await tap(find.text(l.repMap));
      await settle(6000); // map tiles
      await shot('map');

      // Last: the store page's location line hands over to Waze, or to Apple Maps when Waze is
      // missing (the simulator has no App Store, so Maps). The app goes to the background and draws
      // no frames, so the test stops pumping; the host shoots a few seconds later, then brings the
      // app back so the test can finish.
      await t.binding.handlePopRoute();
      await settle(1500);
      await t.enterText(find.byType(EditableText).first, _store);
      await settle(1500);
      await tap(find.byWidgetPredicate((w) => w is Text && w.data == _store), seconds: 60);
      await until(find.byIcon(Icons.directions));
      await shot('store_location');
      if (_shots.isNotEmpty) File('$_shots/${(++count).toString().padLeft(2, '0')}_location_tapped.delayed').writeAsStringSync('');
      await t.tap(find.byIcon(Icons.directions).first, warnIfMissed: false);
      await Future<void>.delayed(const Duration(seconds: 2));
    } catch (_) {
      await shot('failure');
      rethrow;
    }
  });
}
