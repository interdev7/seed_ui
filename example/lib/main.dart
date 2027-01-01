import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' as material show Divider;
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
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:go_router/go_router.dart';

import 'version.dart';
import 'components/localization_demo.dart';
import 'components/feedback/alert_demo.dart';
import 'components/data_display/avatar_demo.dart';
import 'components/data_display/badge_demo.dart';
import 'components/general/button_demo.dart';
import 'components/general/compact_demo.dart';
import 'components/general/divider_demo.dart';
import 'components/general/float_button_demo.dart';
import 'components/data_display/card_demo.dart';
import 'components/data_entry/slider_demo.dart';
import 'components/data_entry/date_picker_demo.dart';
import 'components/data_entry/date_range_picker_demo.dart';
import 'components/data_entry/time_picker_demo.dart';
import 'components/data_display/collapse_demo.dart';
import 'components/data_display/countdown_demo.dart';
import 'components/data_display/tree_demo.dart';
import 'components/data_display/listy_demo.dart';
import 'components/data_display/reorderable_list_demo.dart';
import 'components/data_display/timeline_demo.dart';
import 'components/data_display/tour_demo.dart';
import 'components/data_display/popover_demo.dart';
import 'components/data_entry/auto_complete_demo.dart';
import 'components/data_entry/checkbox_demo.dart';
import 'components/data_entry/color_picker_demo.dart';
import 'components/feedback/drawer_demo.dart';
import 'components/data_display/empty_demo.dart';
import 'components/navigation/breadcrumb_demo.dart';
import 'components/navigation/dropdown_demo.dart';
import 'components/navigation/menu_demo.dart';
import 'components/data_entry/form_demo.dart';
import 'components/data_entry/input_demo.dart';
import 'components/data_entry/input_number_demo.dart';
import 'components/data_entry/input_otp_demo.dart';
import 'components/feedback/message_demo.dart';
import 'components/feedback/modal_demo.dart';
import 'components/feedback/notification_demo.dart';
import 'components/navigation/pagination_demo.dart';
import 'components/feedback/popconfirm_demo.dart';
import 'components/feedback/progress_demo.dart';
import 'components/data_entry/radio_demo.dart';
import 'components/data_entry/rate_demo.dart';
import 'components/feedback/result_demo.dart';
import 'components/feedback/skeleton_demo.dart';
import 'components/feedback/spin_demo.dart';
import 'components/data_display/segmented_demo.dart';
import 'components/data_display/steps_demo.dart';
import 'components/data_entry/select_demo.dart';
import 'components/data_entry/switch_demo.dart';
import 'components/data_entry/upload_demo.dart';
import 'components/data_display/table_demo.dart';
import 'components/data_display/table_server_demo.dart';
import 'components/data_display/table_two_d_demo.dart';
import 'components/data_display/tabs_demo.dart';
import 'components/data_display/tag_demo.dart';
import 'components/data_display/tooltip_demo.dart';
import 'components/general/new_year_demo.dart';
import 'theme/new_year_theme.dart';

void main() => runApp(const DemoApp());

enum ThemeModeOption { light, dark, newYear, newYearNight }

class ThemeController extends InheritedWidget {
  const ThemeController({
    super.key,
    required this.mode,
    required this.setTheme,
    required super.child,
  });

  final ThemeModeOption mode;
  final ValueChanged<ThemeModeOption> setTheme;

  static ThemeController of(BuildContext context) {
    final result = context
        .dependOnInheritedWidgetOfExactType<ThemeController>();
    assert(result != null, 'No ThemeController found in context');
    return result!;
  }

  @override
  bool updateShouldNotify(ThemeController oldWidget) => mode != oldWidget.mode;
}

/// The language the gallery is in, so the kit's own words can be seen
/// changing. Beside [ThemeController] rather than folded into it: a language
/// and a theme are two unrelated choices.
class LocaleController extends InheritedWidget {
  const LocaleController({
    super.key,
    required this.locale,
    required this.setLocale,
    required super.child,
  });

  final Locale locale;
  final ValueChanged<Locale> setLocale;

  static LocaleController of(BuildContext context) {
    final result = context
        .dependOnInheritedWidgetOfExactType<LocaleController>();
    assert(result != null, 'No LocaleController found in context');
    return result!;
  }

  @override
  bool updateShouldNotify(LocaleController old) => locale != old.locale;
}

/// The languages the kit ships, with something readable to show for each.
const Map<String, String> demoLanguages = {
  'en': 'English',
  'ru': 'Русский',
  'tk': 'Türkmen',
  'de': 'Deutsch',
  'fr': 'Français',
  'es': 'Español',
  'zh': '中文',
  'ja': '日本語',
  'tr': 'Türkçe',
  'pt': 'Português',
  'ar': 'العربية',
  'he': 'עברית',
};

class DemoApp extends StatefulWidget {
  const DemoApp({super.key, this.initialLocation = '/'});

  /// Where the app opens. Only a test names one — it stands in for a deep
  /// link, which is the case a pushed route could not give a way back from.
  final String initialLocation;

  @override
  State<DemoApp> createState() => _DemoAppState();
}

class _DemoAppState extends State<DemoApp> {
  ThemeModeOption _mode = ThemeModeOption.light;
  Locale _locale = const Locale('en');

  ThemeData _getTheme() {
    switch (_mode) {
      case ThemeModeOption.dark:
        return ThemeData.dark;
      case ThemeModeOption.newYear:
        return newYearTheme();
      case ThemeModeOption.newYearNight:
        return newYearTheme(dark: true);
      case ThemeModeOption.light:
        return ThemeData.light;
    }
  }

  late final GoRouter _router = GoRouter(
    navigatorKey: UiKit.navigatorKey,
    initialLocation: widget.initialLocation,
    routes: [
      ShellRoute(
        builder: (context, state, child) {
          return MainLayout(child: child);
        },
        routes: [
          // The demo pages are children of the home route, not its siblings.
          // `go` builds the whole branch, so a demo always has home beneath
          // it and Back returns there instead of leaving the app — including
          // when the demo is opened cold from a link, which `push` could not
          // give. The URLs are unchanged: a relative path resolves to
          // /demo/:id either way.
          GoRoute(
            path: '/',
            builder: (context, state) => const HomePage(),
            routes: [
              GoRoute(
                path: 'demo/:id',
                // A mistyped link goes to the list, not to whichever demo
                // happens to be first in it.
                redirect: (context, state) =>
                    demos.any((d) => d.id == state.pathParameters['id'])
                    ? null
                    : '/',
                builder: (context, state) {
                  final id = state.pathParameters['id'];
                  final demo = demos.firstWhere((d) => d.id == id);
                  return DemoPage(demo: demo);
                },
              ),
            ],
          ),
        ],
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final kit = _getTheme();
    return ThemeController(
      mode: _mode,
      setTheme: (mode) => setState(() => _mode = mode),
      child: LocaleController(
        locale: _locale,
        setLocale: (l) => setState(() => _locale = l),
        // Above MaterialApp, as the kit's docs place it: overlays draw into
        // the navigator, above anything put inside `home`.
        // The kit's theme and Material's, from one source. Without the
        // second, a page transition paints its backdrop in Material's light
        // default and every navigation in a dark theme flashes white.
        child: ConfigProvider(
          theme: kit,
          child: MaterialApp.router(
            title: 'seed_ui',
            debugShowCheckedModeBanner: false,
            locale: _locale,
            theme: kit.materialTheme,
            // The kit's delegate is one more in the list, not a scheme of its
            // own. The global ones are Flutter's requirement: MaterialApp
            // refuses a non-English locale without them.
            localizationsDelegates: const [
              SeedLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: SeedLocalizations.supportedLocales,
            routerConfig: _router,
          ),
        ),
      ),
    );
  }
}

class MainLayout extends StatelessWidget {
  const MainLayout({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final token = context.softToken;
    final themeController = ThemeController.of(context);
    final localeController = LocaleController.of(context);
    final themeLabel = switch (themeController.mode) {
      ThemeModeOption.light => 'Light ☀️',
      ThemeModeOption.dark => 'Dark 🌙',
      ThemeModeOption.newYear => 'New Year 🎄',
      ThemeModeOption.newYearNight => 'New Year night 🌙🎄',
    };
    final themeIcon = switch (themeController.mode) {
      ThemeModeOption.light => Icons.light_mode,
      ThemeModeOption.dark => Icons.dark_mode,
      ThemeModeOption.newYear => Icons.park,
      ThemeModeOption.newYearNight => Icons.nights_stay,
    };

    return Scaffold(
      backgroundColor: token.colorBgLayout,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              color: token.colorBgContainer,
              padding: EdgeInsets.symmetric(
                horizontal: token.sizeLG,
                vertical: token.sizeSM,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () => context.go('/'),
                      behavior: HitTestBehavior.opaque,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            'assets/images/logo.png',
                            width: 50,
                            height: 50,
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'seed_ui',
                                style: TextStyle(
                                  fontSize: token.fontSizeXL,
                                  color: token.colorText,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              // Which version this gallery was built against, so a
                              // screenshot or a deployed page says what it is.
                              // The constant is generated from pubspec.yaml by
                              // tool/sync_version.sh.
                              const Tag(
                                color: TagColor.processing,
                                child: Text('v$seedUiVersion'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Grouped, and allowed to shrink: the row is spaceBetween,
                  // so loose children would spread across it, and on a narrow
                  // screen two dropdowns side by side overflow.
                  Flexible(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Dropdown(
                          trigger: const [DropdownTrigger.tap],
                          menu: const [
                            DropdownItem(
                              value: ThemeModeOption.light,
                              label: 'Light ☀️',
                              icon: Icon(Icons.light_mode),
                            ),
                            DropdownItem(
                              value: ThemeModeOption.dark,
                              label: 'Dark 🌙',
                              icon: Icon(Icons.dark_mode),
                            ),
                            DropdownItem(
                              value: ThemeModeOption.newYear,
                              label: 'New Year 🎄',
                              icon: Icon(Icons.park),
                            ),
                            DropdownItem(
                              value: ThemeModeOption.newYearNight,
                              label: 'New Year night 🌙🎄',
                              icon: Icon(Icons.nights_stay),
                            ),
                          ],
                          onItemTap: (mode) {
                            if (mode != null) themeController.setTheme(mode);
                          },
                          child: Button(
                            onPressed: () {},
                            icon: Icon(themeIcon),
                            child: Text(themeLabel),
                          ),
                        ),
                        SizedBox(width: token.sizeSM),
                        Dropdown(
                          trigger: const [DropdownTrigger.tap],
                          menu: [
                            for (final e in demoLanguages.entries)
                              DropdownItem(value: e.key, label: e.value),
                          ],
                          onItemTap: (code) {
                            if (code != null) {
                              localeController.setLocale(Locale(code));
                            }
                          },
                          child: Button(
                            onPressed: () {},
                            icon: const Icon(Icons.translate),
                            child: Text(
                              demoLanguages[localeController
                                      .locale
                                      .languageCode] ??
                                  'English',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            material.Divider(height: 1, color: token.colorBorderSecondary),
            Expanded(
              child: DefaultTextStyle(
                style: TextStyle(
                  fontSize: token.fontSize,
                  color: token.colorText,
                  fontFamily: token.fontFamily,
                  fontFamilyFallback: token.fontFamilyFallback,
                  decoration: TextDecoration.none,
                ),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Demo {
  const Demo(this.id, this.title, this.builder, {this.isNew = false});
  final String id;
  final String title;
  final WidgetBuilder builder;
  final bool isNew;
}

final List<Demo> demos = [
  Demo('new_year', 'New Year Theme 🎄', (_) => const NewYearDemo()),
  Demo('localization', 'Localization 🌍', (_) => const LocalizationDemo()),
  Demo('avatar', 'Avatar', (_) => const AvatarDemo()),
  Demo('badge', 'Badge', (_) => const BadgeDemo()),
  Demo('slider', 'Slider', (_) => const SliderDemo()),
  Demo('date-picker', 'DatePicker', (_) => const DatePickerDemo()),
  Demo(
    'date-range-picker',
    'DateRangePicker',
    (_) => const DateRangePickerDemo(),
  ),
  Demo('time-picker', 'TimePicker', (_) => const TimePickerDemo()),
  Demo('countdown', 'Countdown', (_) => const CountdownDemo()),
  Demo('button', 'Button', (_) => const ButtonDemo()),
  Demo('compact', 'Compact', (_) => const CompactDemo()),
  Demo('divider', 'Divider', (_) => const DividerDemo(), isNew: true),
  Demo('float-button', 'FloatButton', (_) => const FloatButtonDemo()),
  Demo('message', 'message', (_) => const MessageDemo()),
  Demo('notification', 'notification', (_) => const NotificationDemo()),
  Demo('modal', 'Modal', (_) => const ModalDemo()),
  Demo('drawer', 'Drawer', (_) => const DrawerDemo()),
  Demo('popconfirm', 'Popconfirm', (_) => const PopconfirmDemo()),
  Demo('tooltip', 'Tooltip', (_) => const TooltipDemo()),
  Demo('popover', 'Popover', (_) => const PopoverDemo()),
  Demo('alert', 'Alert', (_) => const AlertDemo()),
  Demo('progress', 'Progress', (_) => const ProgressDemo()),
  Demo('result', 'Result', (_) => const ResultDemo()),
  Demo('skeleton', 'Skeleton', (_) => const SkeletonDemo(), isNew: true),
  Demo('spin', 'Spin', (_) => const SpinDemo()),
  Demo('form', 'Form', (_) => const FormDemo()),
  Demo(
    'autocomplete',
    'AutoComplete',
    (_) => const AutoCompleteDemo(),
    isNew: true,
  ),
  Demo('input', 'Input', (_) => const InputDemo()),
  Demo('inputnumber', 'InputNumber', (_) => const InputNumberDemo()),
  Demo('inputotp', 'InputOtp', (_) => const InputOtpDemo(), isNew: true),
  Demo('segmented', 'Segmented', (_) => const SegmentedDemo()),
  Demo('table', 'Table', (_) => const TableDemo()),
  Demo('table2d', 'Table (2D pkg)', (_) => const TableTwoDDemo()),
  Demo('tableserver', 'Table (server)', (_) => const TableServerDemo()),
  Demo('tabs', 'Tabs', (_) => const TabsDemo()),
  Demo('card', 'Card', (_) => const CardDemo()),
  Demo('collapse', 'Collapse', (_) => const CollapseDemo()),
  Demo('tree', 'Tree', (_) => const TreeDemo()),
  Demo('sortablelist', 'SortableList', (_) => const ReorderableListDemo()),
  Demo('listy', 'Listy', (_) => const ListyDemo()),
  Demo('steps', 'Steps', (_) => const StepsDemo()),
  Demo('timeline', 'Timeline', (_) => const TimelineDemo()),
  // `/demo/tour?effect=cat` opens with that effect playing.
  Demo(
    'tour',
    'Tour',
    (context) => TourDemo(
      effect: GoRouterState.of(context).uri.queryParameters['effect'],
    ),
  ),
  Demo('switch', 'Switch', (_) => const SwitchDemo()),
  Demo('upload', 'Upload', (_) => const UploadDemo()),
  Demo('select', 'Select', (_) => const SelectDemo()),
  Demo('breadcrumb', 'Breadcrumb', (_) => const BreadcrumbDemo(), isNew: true),
  Demo('dropdown', 'Dropdown', (_) => const DropdownDemo()),
  Demo('empty', 'Empty', (_) => const EmptyDemo()),
  Demo('menu', 'Menu', (_) => const MenuDemo(), isNew: true),
  Demo('pagination', 'Pagination', (_) => const PaginationDemo()),
  Demo('tag', 'Tag', (_) => const TagDemo()),
  Demo('checkbox', 'Checkbox', (_) => const CheckboxDemo()),
  Demo(
    'colorpicker',
    'ColorPicker',
    (_) => const ColorPickerDemo(),
    isNew: true,
  ),
  Demo('radio', 'Radio', (_) => const RadioDemo()),
  Demo('rate', 'Rate', (_) => const RateDemo(), isNew: true),
];

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final token = context.softToken;
    return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: token.sizeLG),
      itemCount: demos.length,
      separatorBuilder: (_, __) =>
          material.Divider(height: 1, color: token.colorSplit),
      itemBuilder: (context, i) {
        final demo = demos[i];
        return _DemoTile(
          title: demo.title,
          onTap: () => context.go('/demo/${demo.id}'),
          isNew: demo.isNew,
        );
      },
    );
  }
}

class _DemoTile extends StatelessWidget {
  const _DemoTile({
    required this.title,
    required this.onTap,
    this.isNew = false,
  });

  final String title;
  final VoidCallback onTap;
  final bool isNew;

  @override
  Widget build(BuildContext context) {
    final token = context.softToken;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: token.size),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: token.fontSizeLG,
                color: token.colorText,
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isNew)
                  const Tag(color: TagColor.primary, child: Text("New")),
                Icon(Icons.chevron_right, color: token.colorTextTertiary),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class DemoPage extends StatelessWidget {
  const DemoPage({super.key, required this.demo});

  final Demo demo;

  @override
  Widget build(BuildContext context) {
    final token = context.softToken;
    return SingleChildScrollView(
      padding: EdgeInsets.all(token.sizeLG),
      child: Center(
        child: !kIsWeb
            ? ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: demo.builder(context),
              )
            : demo.builder(context),
      ),
    );
  }
}
