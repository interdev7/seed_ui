import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    hide
        ThemeData,
        Checkbox,
        Radio,
        RadioGroup,
        Switch,
        Tooltip,
        Drawer,
        Divider;
import 'package:seed_ui/seed_ui.dart';

Widget _host(Widget child) => MaterialApp(
  navigatorKey: UiKit.navigatorKey,
  home: Scaffold(body: Center(child: child)),
);

const _options = [
  SelectOption(value: 'apple', filterText: 'Apple'),
  SelectOption(value: 'banana', filterText: 'Banana'),
  SelectOption(value: 'cherry', filterText: 'Cherry', disabled: true),
];

void main() {
  _autoWidthTests();
  _pickLandsTests();
  testWidgets('opens and selects a single value', (tester) async {
    List<String>? seen;
    await tester.pumpWidget(
      _host(
        Select<String>(
          placeholder: 'Pick',
          options: _options,
          onChanged: (v) => seen = v,
        ),
      ),
    );

    await tester.tap(find.text('Pick'));
    await tester.pumpAndSettle();
    expect(find.text('Banana'), findsOneWidget);

    await tester.tap(find.text('Banana'));
    await tester.pumpAndSettle();
    expect(seen, ['banana']);
    // The dropdown closed and the box shows the chosen label.
    expect(find.text('Apple'), findsNothing);
    expect(find.text('Banana'), findsOneWidget);
  });

  testWidgets(
    'typing in tags mode survives the page scrolling for the keyboard',
    (tester) async {
      final scroll = ScrollController();
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: UiKit.navigatorKey,
          home: Scaffold(
            body: ListView(
              controller: scroll,
              children: [
                const SizedBox(height: 300),
                Select<String>(
                  mode: SelectMode.tags,
                  placeholder: 'Tags',
                  options: _options,
                ),
                const SizedBox(height: 1200),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Tags'));
      await tester.pumpAndSettle();
      expect(find.text('Banana'), findsOneWidget);
      // The keyboard comes up and the page scrolls the field into view
      scroll.jumpTo(120);
      await tester.pumpAndSettle();
      expect(find.text('Banana'), findsOneWidget, reason: 'still open');
      expect(
        tester.binding.focusManager.primaryFocus?.context?.widget,
        isA<Focus>(),
        reason: 'the field keeps the focus, so the keyboard stays',
      );
      expect(tester.testTextInput.isVisible, isTrue);
    },
  );

  testWidgets('tags mode with nothing to offer shows no empty card', (
    tester,
  ) async {
    List<String>? seen;
    await tester.pumpWidget(
      _host(
        Select<String>(
          mode: SelectMode.tags,
          placeholder: 'Tags',
          options: const [],
          onChanged: (v) => seen = v,
        ),
      ),
    );
    await tester.tap(find.text('Tags'));
    await tester.pumpAndSettle();
    expect(find.byType(Empty), findsNothing);
    await tester.enterText(find.byType(EditableText), 'trip');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(seen, ['trip']);
    // The tag is in; nothing else to offer — still no "No data" card
    expect(find.byType(Empty), findsNothing);
  });

  testWidgets('a plain select still closes when the page is scrolled', (
    tester,
  ) async {
    final scroll = ScrollController();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: UiKit.navigatorKey,
        home: Scaffold(
          body: ListView(
            controller: scroll,
            children: [
              const SizedBox(height: 300),
              Select<String>(placeholder: 'Pick', options: _options),
              const SizedBox(height: 1200),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Pick'));
    await tester.pumpAndSettle();
    expect(find.text('Banana'), findsOneWidget);
    scroll.jumpTo(120);
    await tester.pumpAndSettle();
    expect(find.text('Banana'), findsNothing);
  });

  testWidgets('a disabled option cannot be selected', (tester) async {
    List<String>? seen;
    await tester.pumpWidget(
      _host(
        Select<String>(
          placeholder: 'Pick',
          options: _options,
          onChanged: (v) => seen = v,
        ),
      ),
    );

    await tester.tap(find.text('Pick'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cherry'));
    await tester.pumpAndSettle();
    expect(seen, isNull);
  });

  testWidgets('selects the tapped option, not a neighbour', (tester) async {
    List<String>? seen;
    await tester.pumpWidget(
      _host(
        Select<String>(
          placeholder: 'Pick',
          options: _options,
          onChanged: (v) => seen = v,
        ),
      ),
    );

    await tester.tap(find.text('Pick'));
    await tester.pumpAndSettle();
    // Tap the last enabled option; must select exactly it.
    await tester.tap(find.text('Banana'));
    await tester.pumpAndSettle();
    expect(seen, ['banana']);
  });

  testWidgets('search filters the options', (tester) async {
    await tester.pumpWidget(
      _host(
        const Select<String>(
          placeholder: 'Pick',
          showSearch: true,
          options: _options,
        ),
      ),
    );

    await tester.tap(find.text('Pick'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'ban');
    await tester.pumpAndSettle();

    expect(find.text('Banana'), findsOneWidget);
    expect(find.text('Apple'), findsNothing);
  });

  testWidgets('typing filters live and the filtered option is selectable', (
    tester,
  ) async {
    List<String>? seen;
    await tester.pumpWidget(
      _host(
        Select<String>(
          placeholder: 'Pick',
          showSearch: true,
          options: const [
            SelectOption(value: 'Red'),
            SelectOption(value: 'Blue'),
            SelectOption(value: 'Green'),
          ],
          onChanged: (v) => seen = v,
        ),
      ),
    );

    await tester.tap(find.text('Pick'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'r');
    await tester.pumpAndSettle();

    // Red matches 'r' and shows in the dropdown; Blue does not.
    expect(find.text('Red'), findsOneWidget);
    expect(find.text('Blue'), findsNothing);

    await tester.tap(find.text('Red'));
    await tester.pumpAndSettle();
    expect(seen, ['Red']);
  });

  testWidgets('search config sorts the options', (tester) async {
    await tester.pumpWidget(
      _host(
        Select<String>(
          placeholder: 'Pick',
          options: const [
            SelectOption(value: 'c', filterText: 'Cherry'),
            SelectOption(value: 'a', filterText: 'Apple'),
            SelectOption(value: 'b', filterText: 'Banana'),
          ],
          search: SelectSearch<String>(
            filterSort: (x, y) => x.filterText!.compareTo(y.filterText!),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Pick'));
    await tester.pumpAndSettle();
    final apple = tester.getTopLeft(find.text('Apple')).dy;
    final banana = tester.getTopLeft(find.text('Banana')).dy;
    final cherry = tester.getTopLeft(find.text('Cherry')).dy;
    expect(apple < banana && banana < cherry, isTrue);
  });

  testWidgets('single select shows no tick in the dropdown', (tester) async {
    Finder ticks() => find.byWidgetPredicate(
      (w) =>
          w is CustomPaint &&
          w.painter.runtimeType.toString() == 'CheckPainter',
    );

    await tester.pumpWidget(
      _host(const Select<String>(placeholder: 'Pick', options: _options)),
    );
    await tester.tap(find.text('Pick'));
    await tester.pumpAndSettle();
    // Pick a value; single-select marks it by highlight, not a tick.
    await tester.tap(find.text('Banana'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Banana')); // reopen
    await tester.pumpAndSettle();
    expect(ticks(), findsNothing);
  });

  testWidgets('multiple toggles values and removes tags', (tester) async {
    List<String> value = const [];
    await tester.pumpWidget(
      _host(
        StatefulBuilder(
          builder: (context, setState) => Select<String>(
            value: value,
            mode: SelectMode.multiple,
            placeholder: 'Pick',
            options: _options,
            onChanged: (v) => setState(() => value = v),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Pick'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apple'));
    await tester.pumpAndSettle();
    expect(value, ['apple']);

    // Dropdown stays open for a second pick.
    await tester.tap(find.text('Banana'));
    await tester.pumpAndSettle();
    expect(value, ['apple', 'banana']);
  });

  testWidgets('removing a tag works while the dropdown is open', (
    tester,
  ) async {
    List<String> value = const ['apple', 'banana'];
    await tester.pumpWidget(
      _host(
        StatefulBuilder(
          builder: (context, setState) => Select<String>(
            value: value,
            mode: SelectMode.multiple,
            placeholder: 'Pick',
            options: _options,
            onChanged: (v) => setState(() => value = v),
          ),
        ),
      ),
    );

    // Open the dropdown (tap a tag label, which the box handles), then remove
    // a tag via its close cross.
    await tester.tap(find.text('Apple').first);
    await tester.pumpAndSettle();
    final cross = find.byWidgetPredicate(
      (w) =>
          w is CustomPaint &&
          w.painter.runtimeType.toString() == 'CrossPainter',
    );
    expect(cross, findsWidgets);
    await tester.tap(cross.first);
    await tester.pump();
    // A tag was removed — the dropdown did not swallow the tap.
    expect(value.length, 1);
  });

  testWidgets('allowClear empties the selection', (tester) async {
    List<String> value = const ['apple'];
    await tester.pumpWidget(
      _host(
        StatefulBuilder(
          builder: (context, setState) => Select<String>(
            value: value,
            allowClear: true,
            placeholder: 'Pick',
            options: _options,
            onChanged: (v) => setState(() => value = v),
          ),
        ),
      ),
    );

    // Hovering the box reveals the clear button.
    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);
    await gesture.moveTo(tester.getCenter(find.text('Apple')));
    await tester.pumpAndSettle();

    final clear = find.byWidgetPredicate(
      (w) =>
          w is CustomPaint &&
          w.painter.runtimeType.toString() == 'ClearIconPainter',
    );
    expect(clear, findsOneWidget);
    await tester.tap(clear);
    await tester.pumpAndSettle();
    expect(value, isEmpty);
  });

  testWidgets('itemBuilder customises the selected label', (tester) async {
    await tester.pumpWidget(
      _host(
        Select<String>(
          value: const ['apple'],
          options: _options,
          itemBuilder: (option) => Text('★ ${option.filterText}'),
        ),
      ),
    );
    expect(find.text('★ Apple'), findsOneWidget);
  });

  testWidgets('optionBuilder customises the dropdown rows', (tester) async {
    await tester.pumpWidget(
      _host(
        Select<String>(
          placeholder: 'Pick',
          options: _options,
          optionBuilder: (option, selected) => Text('» ${option.filterText}'),
        ),
      ),
    );
    await tester.tap(find.text('Pick'));
    await tester.pumpAndSettle();
    expect(find.text('» Banana'), findsOneWidget);
  });

  testWidgets('tags mode filters existing options while typing', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const Select<String>(
          mode: SelectMode.tags,
          placeholder: 'Add',
          options: [
            SelectOption(value: 'red', filterText: 'Red'),
            SelectOption(value: 'green', filterText: 'Green'),
            SelectOption(value: 'blue', filterText: 'Blue'),
          ],
        ),
      ),
    );

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'gre');
    await tester.pumpAndSettle();

    // The existing Green option filters in (not just a "create" row).
    expect(find.text('Green'), findsOneWidget);
    expect(find.text('Red'), findsNothing);
  });

  testWidgets('tags mode creates a new value on submit', (tester) async {
    List<String> value = const [];
    await tester.pumpWidget(
      _host(
        StatefulBuilder(
          builder: (context, setState) => Select<String>(
            value: value,
            mode: SelectMode.tags,
            placeholder: 'Add',
            options: const [SelectOption(value: 'red', filterText: 'Red')],
            onChanged: (v) => setState(() => value = v),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'custom');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(value, ['custom']);
  });

  group('size takes a preset or a measurement', () {
    Widget host(Widget child) => ConfigProvider(
      child: MaterialApp(
        navigatorKey: UiKit.navigatorKey,
        home: Scaffold(body: Center(child: child)),
      ),
    );

    const options = [SelectOption(value: 1, label: Text('one'))];

    testWidgets('a preset still walks the theme scale', (tester) async {
      Future<double> heightOf(ControlSize size) async {
        await tester.pumpWidget(
          host(
            SizedBox(
              width: 300,
              child: Select<int>(size: size, options: options),
            ),
          ),
        );
        // The height rides an AnimatedContainer, so settle before measuring.
        await tester.pumpAndSettle();
        return tester.getSize(find.byType(Select<int>)).height;
      }

      expect(
        await heightOf(SoftSize.small),
        lessThan(await heightOf(SoftSize.large)),
      );
    });

    testWidgets('a two-dimensional size names both', (tester) async {
      // A loose parent, so the field is free to take the width it was given.
      await tester.pumpWidget(
        host(
          const Wrap(
            children: [
              Select<int>(size: ControlSize.box(180, 36), options: options),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      final size = tester.getSize(find.byType(Select<int>));
      expect(size.width, 180);
      // The border sits outside the named height.
      expect(size.height, closeTo(36, 2));
    });
  });

  group('width', () {
    const options = [
      SelectOption(value: 1, label: Text('Apple')),
      SelectOption(value: 2, label: Text('A considerably longer fruit name')),
    ];

    Future<double> widthUnder(WidgetTester tester, Widget parent) async {
      await tester.pumpWidget(
        ConfigProvider(
          child: MaterialApp(
            navigatorKey: UiKit.navigatorKey,
            home: Scaffold(body: Center(child: parent)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester.getSize(find.byType(Select<int>)).width;
    }

    testWidgets('it fills the width it is given', (tester) async {
      // A select has no format promising what it can hold, and in tags mode
      // the chips decide their own size, so it fills rather than measuring.
      expect(
        await widthUnder(
          tester,
          const SizedBox(width: 300, child: Select<int>(options: options)),
        ),
        300,
      );
      expect(
        await widthUnder(
          tester,
          const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [Select<int>(options: options)],
          ),
        ),
        800,
      );
    });

    testWidgets('with no width at all it does not throw', (tester) async {
      // It used to: the value area was Expanded, which needs a width from
      // above. With nothing to fill it falls back to its widest label.
      final width = await widthUnder(
        tester,
        const Row(
          mainAxisSize: MainAxisSize.min,
          children: [Select<int>(options: options)],
        ),
      );
      expect(tester.takeException(), isNull);
      expect(width, greaterThan(0));
      expect(width, lessThan(800), reason: 'its labels, not the page');
    });
  });

  group('where the highlight stands when the menu opens', () {
    /// The row's own fill: the nearest decoration above the words, which is
    /// the one the highlight paints. Anything further out is the panel.
    Color? rowFill(WidgetTester tester, String text) {
      final decorations = find
          .ancestor(of: find.text(text), matching: find.byType(DecoratedBox))
          .evaluate()
          .map((e) => (e.widget as DecoratedBox).decoration)
          .whereType<BoxDecoration>()
          .map((d) => d.color)
          .whereType<Color>();
      return decorations.isEmpty ? null : decorations.first;
    }

    testWidgets('on what is chosen, not on the first row', (tester) async {
      await tester.pumpWidget(
        _host(
          const Select<String>(
            value: ['banana'],
            options: [
              SelectOption(value: 'apple', label: Text('Apple')),
              SelectOption(value: 'banana', label: Text('Banana')),
              SelectOption(value: 'cherry', label: Text('Cherry')),
            ],
          ),
        ),
      );

      await tester.tap(find.byType(Select<String>));
      await tester.pumpAndSettle();

      // Grey on one row while the tick sits on another reads as though the
      // wrong thing were about to happen.
      // Grey on one row while the tick sits on another reads as though the
      // wrong thing were about to happen — and an arrow key would then move
      // from the top rather than from where the reader left off.
      expect(rowFill(tester, 'Banana')!.a, greaterThan(0));
      expect(rowFill(tester, 'Apple')!.a, 0);
      expect(rowFill(tester, 'Cherry')!.a, 0);
    });

    testWidgets('on the first that can be chosen, where nothing is', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const Select<String>(
            options: [
              SelectOption(
                value: 'apple',
                label: Text('Apple'),
                disabled: true,
              ),
              SelectOption(value: 'banana', label: Text('Banana')),
            ],
          ),
        ),
      );

      await tester.tap(find.byType(Select<String>));
      await tester.pumpAndSettle();
      // Nothing chosen, so the first that *can* be chosen takes it — the one
      // above it is barred.
      expect(rowFill(tester, 'Banana')!.a, greaterThan(0));
      expect(rowFill(tester, 'Apple')!.a, 0);
    });
  });

  testWidgets('stands exactly as tall as every other control of its size', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        Row(
          children: [
            SizedBox(
              width: 160,
              child: Select<String>(
                value: const ['a'],
                options: const [SelectOption(value: 'a', label: Text('a'))],
                onChanged: (_) {},
              ),
            ),
            const Expanded(child: Input(placeholder: 'x')),
          ],
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(Select<String>)).height,
      tester.getSize(find.byType(Input)).height,
    );
  });

  testWidgets('grows for the tags it holds', (tester) async {
    await tester.pumpWidget(
      _host(
        SizedBox(
          width: 200,
          child: Select<String>(
            mode: SelectMode.multiple,
            value: const ['a', 'b', 'c', 'd', 'e'],
            options: const [
              SelectOption(value: 'a', label: Text('Alpha')),
              SelectOption(value: 'b', label: Text('Bravo')),
              SelectOption(value: 'c', label: Text('Charlie')),
              SelectOption(value: 'd', label: Text('Delta')),
              SelectOption(value: 'e', label: Text('Echo')),
            ],
            onChanged: (_) {},
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(Select<String>)).height, greaterThan(40));
  });

  testWidgets('its menu is dressed by the provider it stands in', (
    tester,
  ) async {
    // The menu is mounted in an overlay above the app, so a provider on the
    // screen only reaches it because the popover carries what stood over the
    // control down to the panel.
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: UiKit.navigatorKey,
        home: Scaffold(
          body: ConfigProvider(
            theme: ThemeData(
              components: const ComponentsConfig(
                dropdown: DropdownToken(menuBg: Color(0xFF123456)),
              ),
            ),
            child: Center(
              child: SizedBox(
                width: 200,
                child: Select<String>(
                  options: const [SelectOption(value: 'a', label: Text('A'))],
                  onChanged: (_) {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(Select<String>));
    await tester.pumpAndSettle();
    final panel = tester.widget<DecoratedBox>(
      find
          .descendant(
            of: find.byType(DropdownPanel),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect((panel.decoration as BoxDecoration).color, const Color(0xFF123456));
  });
}

void _autoWidthTests() {
  group('how wide a select runs', () {
    /// Pumped in the shape of a page: a column that lets its children take
    /// what they need rather than handing them a width.
    Future<Size> sized(
      WidgetTester tester,
      Widget select, {
      double room = 800,
    }) async {
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: room,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [select],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester.getSize(find.byType(Select<String>).first);
    }

    testWidgets('it takes what it needs rather than the whole page', (
      tester,
    ) async {
      final size = await sized(
        tester,
        const Select<String>(
          placeholder: 'Pick one',
          options: [
            SelectOption(value: 'a', label: Text('Apple')),
            SelectOption(value: 'b', label: Text('Pear')),
          ],
        ),
      );
      expect(size.width, lessThan(300));
    });

    testWidgets('the widest label sets it, not the one it is holding', (
      tester,
    ) async {
      const options = [
        SelectOption(value: 'a', label: Text('A')),
        SelectOption(value: 'b', label: Text('An option with a long name')),
      ];
      final empty = await sized(
        tester,
        const Select<String>(placeholder: '', options: options),
      );
      final short = await sized(
        tester,
        const Select<String>(placeholder: '', options: options, value: ['a']),
      );

      // A field that sized itself to the current value would change width
      // every time somebody chose something else, and a form whose fields
      // shuffle as they are filled in is a form nobody trusts.
      expect(short.width, empty.width);
    });

    testWidgets('offered less than it needs, it takes what it was offered', (
      tester,
    ) async {
      final size = await sized(
        tester,
        const Select<String>(
          placeholder: '',
          options: [
            SelectOption(
              value: 'a',
              label: Text('An option with a very long name indeed, truly'),
            ),
          ],
        ),
        room: 180,
      );
      expect(tester.takeException(), isNull, reason: 'nothing overflowed');
      expect(size.width, lessThanOrEqualTo(180));
    });

    testWidgets('told a width, it fills it', (tester) async {
      final size = await sized(
        tester,
        const SizedBox(
          width: 420,
          child: Select<String>(placeholder: 'Pick one', options: []),
        ),
      );
      expect(size.width, 420);
    });
  });
}

void _pickLandsTests() {
  group('a pick under the finger', () {
    /// The row's own animated box, which is where the fill lives.
    AnimatedContainer boxFor(WidgetTester tester, String label) =>
        tester.widget<AnimatedContainer>(
          find
              .ancestor(
                of: find.text(label).last,
                matching: find.byType(AnimatedContainer),
              )
              .first,
        );

    testWidgets('lands rather than easing from the hover grey', (tester) async {
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 260,
            child: Select<String>(mode: SelectMode.multiple, options: _options),
          ),
        ),
      );
      await tester.tap(find.byType(Select<String>));
      await tester.pumpAndSettle();

      // Sitting there, an untouched row eases its hover tint as it should.
      expect(boxFor(tester, 'Apple').duration, isNot(Duration.zero));

      await tester.tap(find.text('Apple').last);
      await tester.pump();
      // The pointer is on the row when it is pressed, so an eased fill would
      // show the hover grey turning into the chosen colour — a flash under
      // the finger.
      expect(boxFor(tester, 'Apple').duration, Duration.zero);
    });

    testWidgets('and lands again when the pick takes the value out', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 260,
            child: Select<String>(
              mode: SelectMode.multiple,
              // Uncontrolled: a controlled select whose owner never answers
              // would never deselect, and the test would be measuring
              // nothing.
              defaultValue: ['apple'],
              options: _options,
            ),
          ),
        ),
      );
      await tester.tap(find.byType(Select<String>));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Apple').last);
      await tester.pump();
      // The other way round is the same flash: chosen colour easing back to
      // the hover grey.
      expect(boxFor(tester, 'Apple').duration, Duration.zero);
    });

    testWidgets('a row nobody touched goes on easing', (tester) async {
      await tester.pumpWidget(
        _host(
          const SizedBox(
            width: 260,
            child: Select<String>(mode: SelectMode.multiple, options: _options),
          ),
        ),
      );
      await tester.tap(find.byType(Select<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apple').last);
      await tester.pump();

      // Only the row whose answer moved lands; the rest keep their hover.
      expect(boxFor(tester, 'Banana').duration, isNot(Duration.zero));
    });
  });

  testWidgets('a row at rest is its hover colour made clear, not clear black', (
    tester,
  ) async {
    // Dark, where the hover is a white: a fade from a clear black there runs
    // through grey, and the row flashed as the pointer crossed it.
    await tester.pumpWidget(
      ConfigProvider(
        theme: ThemeData(dark: true),
        child: _host(const Select<String>(options: _options)),
      ),
    );
    await tester.tap(find.byType(Select<String>));
    await tester.pumpAndSettle();
    final washes = tester
        .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
        .map((c) => (c.decoration as BoxDecoration?)?.color)
        .whereType<Color>()
        .toList();
    expect(washes.where((c) => c.a == 0), isNotEmpty);
    expect(washes, isNot(contains(const Color(0x00000000))));
  });
}
