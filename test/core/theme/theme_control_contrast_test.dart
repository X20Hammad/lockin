// Theme-level light/dark contrast audit for shared Material controls.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lockin/core/theme/app_theme.dart';
import 'package:lockin/core/theme/lockin_colors.dart';
import 'package:lockin/core/widgets/lockin_components.dart';

const double _minContrast = 4.5;

double _contrast(Color foreground, Color background) {
  final first = foreground.computeLuminance();
  final second = background.computeLuminance();
  final lighter = first > second ? first : second;
  final darker = first > second ? second : first;
  return (lighter + 0.05) / (darker + 0.05);
}

void _expectContrast(String label, Color? foreground, Color? background) {
  expect(foreground, isNotNull, reason: '$label foreground missing');
  expect(background, isNotNull, reason: '$label background missing');
  final ratio = _contrast(foreground!, background!);
  expect(
    ratio,
    greaterThanOrEqualTo(_minContrast),
    reason:
        '$label contrast ${ratio.toStringAsFixed(2)}:1 is below '
        '${_minContrast.toStringAsFixed(1)}:1',
  );
}

Color? _resolveColor(
  WidgetStateProperty<Color?>? property,
  Set<WidgetState> states,
) => property?.resolve(states);

Color _renderedTextColor(WidgetTester tester, Finder finder) {
  final richText = tester.widget<RichText>(
    find.descendant(of: finder, matching: find.byType(RichText)).first,
  );
  final color = richText.text.style?.color;
  expect(color, isNotNull, reason: 'Missing rendered text color for $finder');
  return color!;
}

Widget _app(ThemeData theme, Widget home) => MaterialApp(
  theme: theme,
  debugShowCheckedModeBanner: false,
  home: Scaffold(body: home),
);

void main() {
  for (final entry in <String, ThemeData>{
    'light': AppTheme.lightTheme,
    'dark': AppTheme.darkTheme,
  }.entries) {
    final name = entry.key;
    final theme = entry.value;
    final colors = theme.extension<LockinColors>()!;

    group('$name theme control contrast', () {
      testWidgets('ChoiceChip and FilterChip labels stay readable', (
        tester,
      ) async {
        await tester.pumpWidget(
          _app(
            theme,
            Wrap(
              children: [
                ChoiceChip(
                  key: const ValueKey('choice-unselected'),
                  label: const Text('Choice off'),
                  selected: false,
                  onSelected: (_) {},
                ),
                ChoiceChip(
                  key: const ValueKey('choice-selected'),
                  label: const Text('Choice on'),
                  selected: true,
                  onSelected: (_) {},
                ),
                const ChoiceChip(
                  key: ValueKey('choice-disabled'),
                  label: Text('Choice disabled'),
                  selected: false,
                  onSelected: null,
                ),
                FilterChip(
                  key: const ValueKey('filter-unselected'),
                  label: const Text('Filter off'),
                  selected: false,
                  onSelected: (_) {},
                ),
                FilterChip(
                  key: const ValueKey('filter-selected'),
                  label: const Text('Filter on'),
                  selected: true,
                  onSelected: (_) {},
                ),
                Builder(
                  builder: (context) => lockinChoiceChip(
                    key: const ValueKey('lockin-choice'),
                    context: context,
                    label: 'Quiet chip',
                    selected: true,
                    onTap: () {},
                  ),
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        final chipTheme = theme.chipTheme;
        _expectContrast(
          '$name chip unselected',
          _renderedTextColor(
            tester,
            find.byKey(const ValueKey('choice-unselected')),
          ),
          chipTheme.backgroundColor,
        );
        _expectContrast(
          '$name chip selected',
          _renderedTextColor(
            tester,
            find.byKey(const ValueKey('choice-selected')),
          ),
          chipTheme.selectedColor,
        );
        _expectContrast(
          '$name chip disabled',
          _renderedTextColor(
            tester,
            find.byKey(const ValueKey('choice-disabled')),
          ),
          chipTheme.disabledColor,
        );
        _expectContrast(
          '$name filter unselected',
          _renderedTextColor(
            tester,
            find.byKey(const ValueKey('filter-unselected')),
          ),
          chipTheme.backgroundColor,
        );
        _expectContrast(
          '$name filter selected',
          _renderedTextColor(
            tester,
            find.byKey(const ValueKey('filter-selected')),
          ),
          chipTheme.selectedColor,
        );
        _expectContrast(
          '$name lockinChoiceChip selected',
          _renderedTextColor(
            tester,
            find.byKey(const ValueKey('lockin-choice')),
          ),
          colors.ink,
        );
        expect(theme.chipTheme.showCheckmark, isFalse);
      });

      testWidgets('SegmentedButton label states stay readable', (tester) async {
        await tester.pumpWidget(
          _app(
            theme,
            SegmentedButton<int>(
              key: const ValueKey('segments'),
              segments: const [
                ButtonSegment<int>(value: 1, label: Text('One')),
                ButtonSegment<int>(value: 2, label: Text('Two')),
              ],
              selected: const {1},
              onSelectionChanged: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        final style = theme.segmentedButtonTheme.style!;
        _expectContrast(
          '$name segment selected',
          _resolveColor(style.foregroundColor, {WidgetState.selected}),
          _resolveColor(style.backgroundColor, {WidgetState.selected}),
        );
        _expectContrast(
          '$name segment unselected',
          _resolveColor(style.foregroundColor, {}),
          _resolveColor(style.backgroundColor, {}),
        );
        _expectContrast(
          '$name segment disabled',
          _resolveColor(style.foregroundColor, {WidgetState.disabled}),
          _resolveColor(style.backgroundColor, {WidgetState.disabled}),
        );
        final renderedSelected = _renderedTextColor(tester, find.text('One'));
        _expectContrast(
          '$name segment rendered selected label',
          renderedSelected,
          _resolveColor(style.backgroundColor, {WidgetState.selected}),
        );
      });

      testWidgets('DropdownButton and DropdownMenu labels stay readable', (
        tester,
      ) async {
        await tester.pumpWidget(
          _app(
            theme,
            Column(
              children: [
                DropdownButtonFormField<String>(
                  key: const ValueKey('dropdown-button'),
                  initialValue: 'one',
                  items: const [
                    DropdownMenuItem<String>(
                      value: 'one',
                      child: Text('Dropdown one'),
                    ),
                    DropdownMenuItem<String>(
                      value: 'two',
                      child: Text('Dropdown two'),
                    ),
                  ],
                  onChanged: (_) {},
                ),
                const SizedBox(height: 16),
                const DropdownMenu<String>(
                  key: ValueKey('dropdown-menu'),
                  initialSelection: 'alpha',
                  dropdownMenuEntries: [
                    DropdownMenuEntry<String>(
                      value: 'alpha',
                      label: 'Dropdown alpha',
                    ),
                    DropdownMenuEntry<String>(
                      value: 'beta',
                      label: 'Dropdown beta',
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        final dropdownText = _renderedTextColor(
          tester,
          find.text('Dropdown one'),
        );
        _expectContrast(
          '$name DropdownButton label',
          dropdownText,
          theme.inputDecorationTheme.fillColor,
        );
        final dropdownMenuStyle = theme.dropdownMenuTheme;
        _expectContrast(
          '$name DropdownMenu text',
          dropdownMenuStyle.textStyle?.color,
          dropdownMenuStyle.menuStyle?.backgroundColor?.resolve({}),
        );
        final menuLabel = _renderedTextColor(
          tester,
          find.text('Dropdown alpha'),
        );
        _expectContrast(
          '$name DropdownMenu rendered label',
          menuLabel,
          dropdownMenuStyle.menuStyle?.backgroundColor?.resolve({}),
        );
        final menuBackground = theme.menuTheme.style?.backgroundColor?.resolve(
          {},
        );
        _expectContrast(
          '$name Menu background label',
          dropdownText,
          menuBackground,
        );
        await tester.tap(find.byKey(const ValueKey('dropdown-button')));
        await tester.pumpAndSettle();
        final menuItem = _renderedTextColor(tester, find.text('Dropdown two'));
        _expectContrast(
          '$name DropdownButton menu item',
          menuItem,
          menuBackground,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('DatePicker and TimePicker resolve legible controls', (
        tester,
      ) async {
        await tester.pumpWidget(
          _app(
            theme,
            Builder(
              builder: (context) => Column(
                children: [
                  TextButton(
                    key: const ValueKey('open-date'),
                    onPressed: () => showDatePicker(
                      context: context,
                      initialDate: DateTime(2026, 12, 26),
                      firstDate: DateTime(2025),
                      lastDate: DateTime(2030),
                    ),
                    child: const Text('Open date'),
                  ),
                  TextButton(
                    key: const ValueKey('open-time'),
                    onPressed: () => showTimePicker(
                      context: context,
                      initialTime: const TimeOfDay(hour: 16, minute: 48),
                    ),
                    child: const Text('Open time'),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('open-date')));
        await tester.pumpAndSettle();
        final dateTheme = theme.datePickerTheme;
        _expectContrast(
          '$name date day label',
          _resolveColor(dateTheme.dayForegroundColor, {}),
          dateTheme.backgroundColor,
        );
        _expectContrast(
          '$name date selected day label',
          _resolveColor(dateTheme.dayForegroundColor, {WidgetState.selected}),
          _resolveColor(dateTheme.dayBackgroundColor, {WidgetState.selected}),
        );
        _expectContrast(
          '$name date today label',
          _resolveColor(dateTheme.todayForegroundColor, {}),
          dateTheme.backgroundColor,
        );
        _expectContrast(
          '$name date selected today label',
          _resolveColor(dateTheme.todayForegroundColor, {WidgetState.selected}),
          _resolveColor(dateTheme.todayBackgroundColor, {WidgetState.selected}),
        );
        expect(
          _resolveColor(dateTheme.todayBackgroundColor, {WidgetState.selected}),
          colors.ink,
        );
        _expectContrast(
          '$name date header label',
          dateTheme.headerForegroundColor,
          dateTheme.headerBackgroundColor,
        );
        _expectContrast(
          '$name date confirm button',
          dateTheme.confirmButtonStyle?.foregroundColor?.resolve({}),
          dateTheme.backgroundColor,
        );
        _expectContrast(
          '$name date cancel button',
          dateTheme.cancelButtonStyle?.foregroundColor?.resolve({}),
          dateTheme.backgroundColor,
        );
        expect(
          _resolveColor(dateTheme.dayBackgroundColor, {WidgetState.selected}),
          colors.ink,
        );
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('open-time')));
        await tester.pumpAndSettle();
        final timeTheme = theme.timePickerTheme;
        _expectContrast(
          '$name time hour/minute label',
          timeTheme.hourMinuteTextColor,
          timeTheme.hourMinuteColor,
        );
        _expectContrast(
          '$name time dial label',
          timeTheme.dialTextColor,
          timeTheme.dialBackgroundColor,
        );
        _expectContrast(
          '$name time confirm button',
          timeTheme.confirmButtonStyle?.foregroundColor?.resolve({}),
          timeTheme.backgroundColor,
        );
        _expectContrast(
          '$name time cancel button',
          timeTheme.cancelButtonStyle?.foregroundColor?.resolve({}),
          timeTheme.backgroundColor,
        );
        expect(
          _renderedTextColor(tester, find.text('48')),
          (timeTheme.hourMinuteTextColor as WidgetStateColor?)?.resolve({}) ??
              timeTheme.hourMinuteTextColor,
        );
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('AlertDialog buttons and text stay readable', (tester) async {
        await tester.pumpWidget(
          _app(
            theme,
            AlertDialog(
              key: const ValueKey('dialog'),
              title: const Text('Dialog title'),
              content: const Text('Dialog body copy'),
              actions: [
                TextButton(onPressed: () {}, child: const Text('Cancel')),
                FilledButton(onPressed: () {}, child: const Text('Confirm')),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();
        final dialogTheme = theme.dialogTheme;
        expect(dialogTheme.backgroundColor, colors.surfaceElevated);
        _expectContrast(
          '$name dialog title',
          _renderedTextColor(tester, find.text('Dialog title')),
          dialogTheme.backgroundColor,
        );
        _expectContrast(
          '$name dialog body',
          _renderedTextColor(tester, find.text('Dialog body copy')),
          dialogTheme.backgroundColor,
        );
        final textButtonStyle = theme.textButtonTheme.style!;
        _expectContrast(
          '$name dialog text button',
          _resolveColor(textButtonStyle.foregroundColor, {}),
          dialogTheme.backgroundColor,
        );
        final filledButtonStyle = theme.filledButtonTheme.style!;
        _expectContrast(
          '$name dialog filled button',
          _resolveColor(filledButtonStyle.foregroundColor, {}),
          _resolveColor(filledButtonStyle.backgroundColor, {}),
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('SnackBar content and action stay readable', (tester) async {
        await tester.pumpWidget(
          _app(
            theme,
            Builder(
              builder: (context) => TextButton(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Snack body'),
                    action: SnackBarAction(label: 'Undo', onPressed: () {}),
                  ),
                ),
                child: const Text('Show snack'),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Show snack'));
        await tester.pumpAndSettle();
        final snackTheme = theme.snackBarTheme;
        _expectContrast(
          '$name snack content',
          _renderedTextColor(tester, find.text('Snack body')),
          snackTheme.backgroundColor,
        );
        _expectContrast(
          '$name snack action',
          snackTheme.actionTextColor,
          snackTheme.backgroundColor,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('PopupMenuButton items stay readable', (tester) async {
        await tester.pumpWidget(
          _app(
            theme,
            PopupMenuButton<String>(
              key: const ValueKey('popup'),
              tooltip: 'Open menu',
              itemBuilder: (_) => const [
                PopupMenuItem<String>(value: 'one', child: Text('Menu one')),
              ],
              onSelected: (_) {},
            ),
          ),
        );
        await tester.tap(find.byKey(const ValueKey('popup')));
        await tester.pumpAndSettle();
        final popupTheme = theme.popupMenuTheme;
        _expectContrast(
          '$name popup item',
          _renderedTextColor(tester, find.text('Menu one')),
          popupTheme.color,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('Switch, Slider, and Tooltip use readable resolved colors', (
        tester,
      ) async {
        await tester.pumpWidget(
          _app(
            theme,
            Column(
              children: [
                Switch(value: true, onChanged: (_) {}),
                Slider(value: 0.5, onChanged: (_) {}),
                const Tooltip(
                  message: 'Helpful tip',
                  triggerMode: TooltipTriggerMode.tap,
                  child: Icon(Icons.info_outline),
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        final switchTheme = theme.switchTheme;
        _expectContrast(
          '$name switch selected thumb',
          _resolveColor(switchTheme.thumbColor, {WidgetState.selected}),
          _resolveColor(switchTheme.trackColor, {WidgetState.selected}),
        );
        _expectContrast(
          '$name switch unselected thumb',
          _resolveColor(switchTheme.thumbColor, {}),
          _resolveColor(switchTheme.trackColor, {}),
        );
        final sliderTheme = theme.sliderTheme;
        _expectContrast(
          '$name slider thumb on canvas',
          sliderTheme.thumbColor,
          colors.canvas,
        );
        _expectContrast(
          '$name slider active track on canvas',
          sliderTheme.activeTrackColor,
          colors.canvas,
        );
        expect(sliderTheme.valueIndicatorTextStyle?.color, isNotNull);

        await tester.tap(find.byIcon(Icons.info_outline));
        await tester.pump(const Duration(milliseconds: 200));
        await tester.pumpAndSettle();
        final tooltipTheme = theme.tooltipTheme;
        final decoration = tooltipTheme.decoration! as BoxDecoration;
        _expectContrast(
          '$name tooltip text',
          tooltipTheme.textStyle?.color,
          decoration.color,
        );
        expect(tester.takeException(), isNull);
      });
    });
  }
}
