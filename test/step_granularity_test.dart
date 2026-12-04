import 'package:flutter/material.dart';
import 'package:flutter_auto_size_text/flutter_auto_size_text.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';

import 'utils.dart';

void main() {
  LeakTesting.settings =
      LeakTesting.settings.withIgnored(createdByTestHelpers: true);
  LeakTesting.enable();

  testWidgets('Accepts fractional font sizes that are exact step multiples',
      (tester) async {
    await pumpAndExpectFontSize(
      tester: tester,
      expectedFontSize: 53.8,
      widget: const AutoSizeText(
        'AutoSizeText Test',
        style: TextStyle(fontSize: 53.8),
        minFontSize: 53.8,
        maxFontSize: 53.8,
        stepGranularity: 0.1,
      ),
    );

    await pumpAndExpectFontSize(
      tester: tester,
      expectedFontSize: 53.8,
      widget: const AutoSizeText(
        'AutoSizeText Test',
        style: TextStyle(fontSize: 53.8),
        minFontSize: 53.8,
        stepGranularity: 0.1,
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('Accepts 3 as minFontSize or maxFontSize with 0.1 steps',
      (tester) async {
    await pumpAndExpectFontSize(
      tester: tester,
      expectedFontSize: 3,
      widget: const AutoSizeText(
        'AutoSizeText Test',
        style: TextStyle(fontSize: 3),
        minFontSize: 3,
        stepGranularity: 0.1,
      ),
    );

    await pumpAndExpectFontSize(
      tester: tester,
      expectedFontSize: 3,
      widget: const AutoSizeText(
        'AutoSizeText Test',
        style: TextStyle(fontSize: 3),
        maxFontSize: 3,
        stepGranularity: 0.1,
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('Accepts every one-decimal font size affected by 0.1 artifacts',
      (tester) async {
    final values = <double>[
      for (var i = 1; i <= 200; i++) i / 10,
      53.8,
    ];
    final affected = values
        .where((value) => value / 0.1 % 1 != 0 || value % 0.1 != 0)
        .toList();

    expect(affected, containsAll([0.3, 0.6, 0.7, 1.1, 2.9, 53.8]));

    for (final value in affected) {
      await pumpAndExpectFontSize(
        tester: tester,
        expectedFontSize: value,
        widget: AutoSizeText(
          'AutoSizeText Test',
          style: TextStyle(fontSize: value),
          minFontSize: value,
          maxFontSize: value,
          stepGranularity: 0.1,
        ),
      );
    }

    expect(tester.takeException(), isNull);
  });

  testWidgets('Rejects fractional font sizes that are not step multiples',
      (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: AutoSizeText(
          'AutoSizeText Test',
          style: TextStyle(fontSize: 53.8),
          minFontSize: 53.85,
          stepGranularity: 0.1,
        ),
      ),
    );
    expect(tester.takeException(), isAssertionError);

    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: AutoSizeText(
          'AutoSizeText Test',
          style: TextStyle(fontSize: 53.8),
          maxFontSize: 53.85,
          stepGranularity: 0.1,
        ),
      ),
    );
    expect(tester.takeException(), isAssertionError);
  });

  testWidgets('Shrinks to the exact fractional minFontSize', (tester) async {
    for (final steps in [3, 29, 538]) {
      final minFontSize = steps / 10;
      final maxFontSize = (steps + 1) / 10;
      final text = await pumpAndGet<RichText>(
        tester: tester,
        widget: SizedBox(
          width: 1,
          height: 1,
          child: AutoSizeText(
            'AutoSizeText',
            style: TextStyle(fontSize: maxFontSize),
            minFontSize: minFontSize,
            maxFontSize: maxFontSize,
            stepGranularity: 0.1,
          ),
        ),
      );

      expect(effectiveFontSize(text), closeTo(minFontSize, 1e-9));
    }

    expect(tester.takeException(), isNull);
  });
}
