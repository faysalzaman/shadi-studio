// Measures how smoothly the home screen scrolls and switches occasions.
// Run it in profile mode: see test_driver/perf_driver.dart.
import 'dart:ui';

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaadi_studio/main.dart';

Map<String, Object> summary(List<FrameTiming> frames) {
  double ms(Duration d) => d.inMicroseconds / 1000;
  List<double> sorted(Iterable<double> v) => v.toList()..sort();
  final build = sorted(frames.map((f) => ms(f.buildDuration)));
  final raster = sorted(frames.map((f) => ms(f.rasterDuration)));
  double p(List<double> v, double q) => v[((v.length - 1) * q).round()];
  String f(double v) => v.toStringAsFixed(1);
  return {
    'frames': frames.length,
    'build ms avg/p90/worst':
        '${f(build.reduce((a, b) => a + b) / build.length)} / ${f(p(build, .9))} / ${f(build.last)}',
    'raster ms avg/p90/worst':
        '${f(raster.reduce((a, b) => a + b) / raster.length)} / ${f(p(raster, .9))} / ${f(raster.last)}',
    'frames over 16 ms': frames
        .where((t) => ms(t.buildDuration) > 16 || ms(t.rasterDuration) > 16)
        .length,
  };
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('Home screen frame timings', (tester) async {
    final results = <String, Object>{};
    Future<void> measure(String name, Future<void> Function() action) async {
      final frames = <FrameTiming>[];
      void collect(List<FrameTiming> t) => frames.addAll(t);
      SchedulerBinding.instance.addTimingsCallback(collect);
      await action();
      // Timings arrive in batches; wait for the last one.
      await tester.pump(const Duration(seconds: 1));
      SchedulerBinding.instance.removeTimingsCallback(collect);
      results[name] = summary(frames);
    }

    await measure('launch', () async {
      await tester.pumpWidget(const ProviderScope(child: StudioApp()));
      await tester.pumpAndSettle();
    });
    final list = find.byType(Scrollable).first;
    await measure('scroll', () async {
      for (var i = 0; i < 3; i++) {
        await tester.fling(list, const Offset(0, -900), 2500);
        await tester.pumpAndSettle();
        await tester.fling(list, const Offset(0, -900), 2500);
        await tester.pumpAndSettle();
        await tester.fling(list, const Offset(0, 1800), 4000);
        await tester.pumpAndSettle();
      }
    });
    await measure('occasions', () async {
      for (final name in ['Nikah', 'Mehndi', 'Walima', 'Wedding']) {
        await tester.tap(find.widgetWithText(ChoiceChip, name));
        await tester.pumpAndSettle();
      }
    });
    for (final MapEntry(:key, :value) in results.entries) {
      debugPrint('PERF $key $value');
    }
    binding.reportData = results;
  });
}
