import 'package:flutter/material.dart';
import 'package:flutter_auto_size_text/flutter_auto_size_text.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';

import 'utils.dart';

void main() {
  LeakTesting.settings =
      LeakTesting.settings.withIgnored(createdByTestHelpers: true);
  LeakTesting.enable();

  testWidgets('Only Text', (tester) async {
    await pump(
      tester: tester,
      widget: const AutoSizeText('Some Text'),
    );
  });

  testWidgets('Only text (rich)', (tester) async {
    await pump(
      tester: tester,
      widget: const AutoSizeText.rich(TextSpan(text: 'Some Text')),
    );
  });

  testWidgets('Uses style fontSize', (tester) async {
    await pumpAndExpectFontSize(
      tester: tester,
      expectedFontSize: 34,
      widget: const AutoSizeText(
        'Some Text',
        style: TextStyle(fontSize: 34),
      ),
    );
  });

  testWidgets('Uses style fontSize (rich)', (tester) async {
    await pumpAndExpectFontSize(
      tester: tester,
      expectedFontSize: 35,
      widget: const AutoSizeText.rich(
        TextSpan(text: 'Some Text'),
        style: TextStyle(fontSize: 35),
      ),
    );
  });

  testWidgets('Respects inherit style', (tester) async {
    const defaultStyle = TextStyle(
      fontSize: 20,
      color: Colors.yellow,
    );
    final text = await pumpAndGet<RichText>(
      tester: tester,
      widget: const DefaultTextStyle(
        style: defaultStyle,
        textAlign: TextAlign.right,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        maxLines: 17,
        child: AutoSizeText(
          'AutoSizeText Test',
        ),
      ),
    );
    expect(text.style, defaultStyle);
    expect(text.textAlign, TextAlign.right);
    expect(text.softWrap, false);
    expect(text.overflow, TextOverflow.ellipsis);
    expect(text.maxLines, 17);
  });

  testWidgets('Applies scale even if initial fontSize fits (#25)',
      (tester) async {
    await pumpAndExpectFontSize(
      tester: tester,
      expectedFontSize: 60,
      widget: const AutoSizeText(
        'Some Text',
        style: TextStyle(fontSize: 15),
        textScaleFactor: 4,
      ),
    );
  });

  testWidgets('Uses textKey', (tester) async {
    final textKey = GlobalKey();
    final text = await pumpAndGet<Text>(
      tester: tester,
      widget: AutoSizeText(
        'A text with key',
        textKey: textKey,
      ),
    );
    expect(text.key, textKey);
  });
  testWidgets('Uses placeholderDimensionsBuilder for WidgetSpans',
      (tester) async {
    final indexes = <int>[];
    final spans = <PlaceholderSpan>[];
    final fontSizes = <double>[];

    await pump(
      tester: tester,
      widget: SizedBox(
        width: 1000,
        height: 1000,
        child: AutoSizeText.rich(
          const TextSpan(
            children: [
              TextSpan(text: 'One '),
              WidgetSpan(child: SizedBox(width: 12, height: 12)),
              TextSpan(text: ' two '),
              WidgetSpan(child: SizedBox(width: 16, height: 16)),
            ],
          ),
          style: const TextStyle(fontSize: 20),
          placeholderDimensionsBuilder: (span, index, fontSize) {
            indexes.add(index);
            spans.add(span);
            fontSizes.add(fontSize);

            return PlaceholderDimensions(
              size: Size(fontSize, fontSize),
              alignment: span.alignment,
              baseline: span.baseline,
              baselineOffset: fontSize * 0.8,
            );
          },
        ),
      ),
    );

    expect(indexes, [0, 1]);
    expect(spans, everyElement(isA<WidgetSpan>()));
    expect(fontSizes, [20, 20]);
  });

  testWidgets('Uses font-size placeholder dimensions by default',
      (tester) async {
    await pump(
      tester: tester,
      widget: const AutoSizeText.rich(
        TextSpan(
          children: [
            TextSpan(text: 'Inline '),
            WidgetSpan(child: Icon(Icons.add, size: 14)),
          ],
        ),
        style: TextStyle(fontSize: 20),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('Uses default placeholder dimensions when builder returns null',
      (tester) async {
    final text = await pumpAndGet<RichText>(
      tester: tester,
      widget: SizedBox(
        width: 50,
        height: 100,
        child: AutoSizeText.rich(
          const TextSpan(
            children: [
              TextSpan(text: 'A'),
              WidgetSpan(child: SizedBox(width: 12, height: 12)),
            ],
          ),
          maxLines: 1,
          minFontSize: 10,
          style: const TextStyle(fontSize: 40),
          placeholderDimensionsBuilder: (span, index, fontSize) => null,
        ),
      ),
    );

    expect(effectiveFontSize(text), lessThan(40));
  });

  testWidgets('Placeholder dimensions influence font size', (tester) async {
    final text = await pumpAndGet<RichText>(
      tester: tester,
      widget: SizedBox(
        width: 130,
        height: 100,
        child: AutoSizeText.rich(
          const TextSpan(
            children: [
              TextSpan(text: 'A'),
              WidgetSpan(child: SizedBox(width: 12, height: 12)),
            ],
          ),
          maxLines: 1,
          minFontSize: 10,
          style: const TextStyle(fontSize: 40),
          placeholderDimensionsBuilder: (span, index, fontSize) {
            return PlaceholderDimensions(
              size: Size(120, fontSize),
              alignment: span.alignment,
              baseline: span.baseline,
              baselineOffset: fontSize * 0.8,
            );
          },
        ),
      ),
    );

    expect(effectiveFontSize(text), lessThan(40));
  });
}
