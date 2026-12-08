import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/widgets.dart';

part 'seed_localizations_world.dart';

/// The words the kit says on its own account.
///
/// Only text the components produce themselves lives here — a modal's `OK`, a
/// tour's `Next`, the line an empty list shows. Everything an application
/// writes is the application's to translate, by whatever means it already
/// uses.
///
/// ## Wiring it up
///
/// Register the delegate and the kit follows the app's locale, changing with
/// it at runtime:
///
/// ```dart
/// MaterialApp(
///   localizationsDelegates: const [
///     SeedLocalizations.delegate,
///     GlobalMaterialLocalizations.delegate,
///     ...
///   ],
///   supportedLocales: SeedLocalizations.supportedLocales,
/// )
/// ```
///
/// This is why the kit works with `intl`, `easy_localization`, `slang` and the
/// rest without depending on any of them: they all end up setting the app's
/// [Locale], and the delegate reads that. Nothing here needs to know which one
/// is in use.
///
/// ## Without a delegate
///
/// Pass one to [ConfigProvider] instead, which is also how a single subtree is
/// put into another language:
///
/// ```dart
/// ConfigProvider(locale: SeedLocalizations.ru, child: MyApp())
/// ```
///
/// A widget kit has to draw in any application, so nothing here throws when
/// neither is present: the words fall back to English.
///
/// ## Changing a word, or adding a language
///
/// [copyWith] takes any subset, so a whole language need not be forked to
/// change one word:
///
/// ```dart
/// ConfigProvider(
///   locale: SeedLocalizations.en.copyWith(ok: 'Got it'),
///   child: MyApp(),
/// )
/// ```
///
/// A new language is one `const SeedLocalizations(...)`, passed the same way.
@immutable
class SeedLocalizations {
  /// Creates a set of words. Anything left out stays English, so a partial
  /// translation is a usable one.
  const SeedLocalizations({
    this.localeName = 'en',
    this.ok = 'OK',
    this.cancel = 'Cancel',
    this.previous = 'Previous',
    this.next = 'Next',
    this.finish = 'Finish',
    this.noData = 'No data',
    this.reset = 'Reset',
    this.close = 'Close',
    this.clear = 'Clear',
    this.add = 'Add',
    this.goToPage = 'Go to',
    this.remove = 'Remove',
    this.retry = 'Try again',
    this.preview = 'Preview',
    this.download = 'Download',
    this.upload = 'Upload',
    this.chooseFile = 'Choose a file',
    this.createOption = 'Create "{text}"',
    this.tabFallback = 'Tab {n}',
    this.backToTop = 'Back to top',
    this.loading = 'Loading',
    this.showMore = 'Show more',
    this.colorHue = 'Hue',
    this.colorAlpha = 'Opacity',
    this.colorSaturation = 'Saturation and brightness',
    this.noColor = 'No colour',
    this.copy = 'Copy',
    this.copied = 'Copied',
    this.search = 'Search',
    this.selectAll = 'Select all items',
    this.sortedAscending = 'sorted ascending',
    this.sortedDescending = 'sorted descending',
    this.notSorted = 'not sorted',
    this.filterColumn = 'Filter',
    this.filtering = 'filtering',
    this.expandRow = 'Expand row',
    this.collapseRow = 'Collapse row',
    this.selectRow = 'Select row',
    this.formRequired = 'This field is required',
    this.formInvalid = 'This value is not valid',
    this.formMismatch = 'The two do not match',
    this.formInvalidEmail = 'Enter a valid email address',
    this.formInvalidUrl = 'Enter a valid web address',
    this.formTooShort = 'At least {n}',
    this.formTooLong = 'At most {n}',
    this.formOptional = '(optional)',
    this.noMoreItems = 'No more items',
    this.perPage = '/ page',
    this.selectTime = 'Select time',
    this.selectDate = 'Select date',
    this.startDate = 'Start date',
    this.endDate = 'End date',
    this.today = 'Today',
    this.quarters = const ['Q1', 'Q2', 'Q3', 'Q4'],
    this.shortMonths = englishMonths,
    this.shortWeekdays = englishWeekdays,
    this.firstDayOfWeek = DateTime.monday,
    this.now = 'Now',
    this.am = 'AM',
    this.pm = 'PM',
    this.dayUnit = 'd',
    this.hourUnit = 'h',
    this.minuteUnit = 'm',
    this.secondUnit = 's',
    this.digits = latinDigits,
  }) : assert(
         digits.length == 10,
         'digits must give exactly one glyph for each of 0 to 9',
       );

  /// Which language this is, for identifying it. Not used for matching.
  final String localeName;

  /// Clears a `Table` column's filter menu, next to [ok] which applies it.
  final String reset;

  /// What a screen reader calls a close cross — an alert's, a tag's, a
  /// notification's. A glyph says nothing out loud.
  final String close;

  /// What a screen reader calls the cross that empties a field — a picker's,
  /// a select's. A glyph says nothing out loud.
  final String clear;

  /// What a screen reader calls the plus that opens one more of something —
  /// an editable `Tabs` bar's new tab. A glyph says nothing out loud.
  final String add;

  /// Beside a `Pagination`'s jump field, and what names it out loud.
  final String goToPage;

  /// What a screen reader calls the cross that takes a file out of an
  /// `Upload`. A glyph says nothing out loud.
  final String remove;

  /// What it calls the arrow that sends a failed upload again.
  final String retry;

  /// What it calls the eye that opens a file.
  final String preview;

  /// What it calls the arrow that saves a file.
  final String download;

  /// On an `Upload` button, compact: what it does.
  final String upload;

  /// On an `Upload` button with room for a sentence.
  final String chooseFile;

  /// The option a `Select` offers for a tag nobody has yet; `{text}` is
  /// what was typed.
  final String createOption;

  /// A `Tabs` item given no label of its own; `{n}` counts from one.
  final String tabFallback;

  /// What a `BackTop` button is called out loud: an arrow, and no words.
  final String backToTop;

  /// What a `Skeleton` is called out loud while it stands in for content.
  final String loading;

  /// What the `…` standing for a `Breadcrumb`'s folded items is called out
  /// loud.
  final String showMore;

  /// The hue strip of a `ColorPicker`, read out.
  final String colorHue;

  /// The opacity strip of a `ColorPicker`, read out.
  final String colorAlpha;

  /// The square of a `ColorPicker` where a shade is picked, read out.
  final String colorSaturation;

  /// What a `ColorPicker` holding no colour is called, and its clear swatch.
  final String noColor;

  /// A button that copies something to the clipboard, read out.
  final String copy;

  /// Said once something has been copied to the clipboard.
  final String copied;

  /// Placeholder of the field that narrows a `Table` column's filter menu.
  final String search;

  /// Takes every choice in a `Table` column's tree of filters at once.
  final String selectAll;

  /// Read out for a `Table` heading whose column is sorted up.
  final String sortedAscending;

  /// Read out for a `Table` heading whose column is sorted down.
  final String sortedDescending;

  /// Read out for a `Table` heading whose column could be sorted and is not.
  final String notSorted;

  /// Names the mark that opens a `Table` column's filters.
  final String filterColumn;

  /// Read out for a `Table` filter mark that is narrowing the table.
  final String filtering;

  /// Names the mark that opens a `Table` row.
  final String expandRow;

  /// Names the mark that shuts a `Table` row.
  final String collapseRow;

  /// Names the box that picks one `Table` row.
  final String selectRow;

  /// Refuses an empty `Form` field.
  final String formRequired;

  /// Refuses a `Form` value that does not match the pattern asked of it.
  final String formInvalid;

  /// What a `FormRule.matches` says when two fields differ.
  final String formMismatch;

  /// Refuses a `Form` value that is not an email address.
  final String formInvalidEmail;

  /// Refuses a `Form` value that is not a web address.
  final String formInvalidUrl;

  /// Refuses a `Form` value that is shorter or smaller than asked. `{n}` is
  /// replaced with the number.
  final String formTooShort;

  /// Refuses a `Form` value that is longer or larger than asked. `{n}` is
  /// replaced with the number.
  final String formTooLong;

  /// Marks a `Form` field that need not be answered, where the form marks
  /// those rather than the ones that must be.
  final String formOptional;

  /// Placeholder of an empty `TimePicker`.
  final String selectTime;

  /// The English month abbreviations, used when a language says nothing.
  static const List<String> englishMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// The English weekday abbreviations, from Monday.
  static const List<String> englishWeekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  /// Placeholder of an empty `DatePicker`.
  final String selectDate;

  /// Placeholder for the leading half of a date range.
  final String startDate;

  /// Placeholder for the trailing half of a date range.
  final String endDate;

  /// Jumps a `DatePicker` to the current day.
  final String today;

  /// The twelve months, shortened, from January.
  ///
  /// Short forms only: a calendar header has one cell's worth of room, and
  /// every date library ships the same abbreviations rather than the full
  /// names.
  final List<String> shortMonths;

  /// What each quarter of the year is called.
  ///
  /// A quarter is named differently enough to be worth asking about: Q in
  /// English and German, T for trimestre in the Romance languages, 季度 in
  /// Chinese.
  final List<String> quarters;

  /// The seven weekdays, shortened, from Monday — the order
  /// [DateTime.weekday] counts in.
  final List<String> shortWeekdays;

  /// Which day a week starts on, as [DateTime.monday] through
  /// [DateTime.sunday].
  ///
  /// Most of the world starts on Monday; the United States and much of the
  /// Americas start on Sunday, and several Arabic-speaking countries on
  /// Saturday. A calendar that always led with Monday would misread a month at
  /// a glance for the people it is wrong for.
  final int firstDayOfWeek;

  /// Jumps a `TimePicker` to the current time.
  final String now;

  /// The first half of the day, on a 12-hour clock.
  ///
  /// Used only by a format naming `a` or `A`. Languages that never write a
  /// 12-hour clock keep the Latin letters, which is what their own software
  /// shows when a 12-hour format is forced.
  final String am;

  /// The second half of the day, on a 12-hour clock. See [am].
  final String pm;

  /// Short unit letters for a duration, as a [Countdown] format writes them.
  ///
  /// A `format` is a pattern the app owns, so the kit cannot translate one
  /// that was handed to it. These are the words to build one from:
  ///
  /// ```dart
  /// final l = context.seedLocale;
  /// Countdown(
  ///   target: deadline,
  ///   format: 'D[${l.dayUnit}] HH[${l.hourUnit}] mm[${l.minuteUnit}]',
  /// )
  /// ```
  ///
  /// Short forms, because a countdown is read at a glance and a spelled-out
  /// "minutes" would be wider than the figure it labels.
  final String dayUnit;

  /// Short unit letter for hours. See [dayUnit].
  final String hourUnit;

  /// Short unit letter for minutes. See [dayUnit].
  final String minuteUnit;

  /// Short unit letter for seconds. See [dayUnit].
  final String secondUnit;

  /// Confirms a modal or a popconfirm.
  final String ok;

  /// Dismisses one.
  final String cancel;

  /// A tour's step backwards.
  final String previous;

  /// A tour's step forwards.
  final String next;

  /// The last step of a tour, in place of [next].
  final String finish;

  /// What an empty list or table says.
  final String noData;

  /// What a list says once it has been scrolled to its end.
  final String noMoreItems;

  /// Follows a page size in a pagination's size picker: `20 / page`.
  final String perPage;

  /// The ten glyphs for 0 to 9, in order.
  ///
  /// Only the figures the kit writes itself are rewritten — a badge's count, a
  /// countdown, page numbers. Numbers inside your own text are yours.
  ///
  /// This is a glyph substitution, not number formatting: no grouping, no
  /// decimal marks, nothing needing locale data the kit does not carry.
  ///
  /// Arabic ships the Arabic-Indic figures, which is what CLDR gives as the
  /// default for the language. The Maghreb writes Arabic with Latin figures,
  /// and since the kit matches on language alone it cannot tell: an app there
  /// wants `copyWith(digits: SeedLocalizations.latinDigits)`.
  final String digits;

  /// `0123456789`. What most languages use, and the default.
  static const String latinDigits = '0123456789';

  /// `٠١٢٣٤٥٦٧٨٩`, used across much of the Arabic-writing world.
  static const String arabicIndicDigits = '٠١٢٣٤٥٦٧٨٩';

  /// The glyph this language writes [d] with. [d] must be 0 to 9.
  String digit(int d) => digits.characters.elementAt(d);

  /// Rewrites the ASCII figures in [text] in this language's own, leaving
  /// everything else — separators, a `+`, a `/` — as it stands.
  String figures(String text) {
    if (digits == latinDigits) return text;
    final out = StringBuffer();
    for (final ch in text.codeUnits) {
      out.write(
        ch >= 0x30 && ch <= 0x39 ? digit(ch - 0x30) : String.fromCharCode(ch),
      );
    }
    return out.toString();
  }

  /// A copy with the given words replaced.
  SeedLocalizations copyWith({
    String? localeName,
    String? ok,
    String? cancel,
    String? previous,
    String? next,
    String? finish,
    String? noData,
    String? reset,
    String? close,
    String? clear,
    String? add,
    String? goToPage,
    String? remove,
    String? retry,
    String? preview,
    String? download,
    String? upload,
    String? chooseFile,
    String? createOption,
    String? tabFallback,
    String? backToTop,
    String? loading,
    String? showMore,
    String? colorHue,
    String? colorAlpha,
    String? colorSaturation,
    String? noColor,
    String? copy,
    String? copied,
    String? search,
    String? selectAll,
    String? sortedAscending,
    String? sortedDescending,
    String? notSorted,
    String? filterColumn,
    String? filtering,
    String? expandRow,
    String? collapseRow,
    String? selectRow,
    String? formRequired,
    String? formInvalid,
    String? formMismatch,
    String? formInvalidEmail,
    String? formInvalidUrl,
    String? formTooShort,
    String? formTooLong,
    String? formOptional,
    String? noMoreItems,
    String? perPage,
    String? selectTime,
    String? selectDate,
    String? startDate,
    String? endDate,
    String? today,
    List<String>? quarters,
    List<String>? shortMonths,
    List<String>? shortWeekdays,
    int? firstDayOfWeek,
    String? now,
    String? am,
    String? pm,
    String? dayUnit,
    String? hourUnit,
    String? minuteUnit,
    String? secondUnit,
    String? digits,
  }) => SeedLocalizations(
    localeName: localeName ?? this.localeName,
    ok: ok ?? this.ok,
    cancel: cancel ?? this.cancel,
    previous: previous ?? this.previous,
    next: next ?? this.next,
    finish: finish ?? this.finish,
    noData: noData ?? this.noData,
    reset: reset ?? this.reset,
    close: close ?? this.close,
    clear: clear ?? this.clear,
    add: add ?? this.add,
    goToPage: goToPage ?? this.goToPage,
    remove: remove ?? this.remove,
    retry: retry ?? this.retry,
    preview: preview ?? this.preview,
    download: download ?? this.download,
    upload: upload ?? this.upload,
    chooseFile: chooseFile ?? this.chooseFile,
    createOption: createOption ?? this.createOption,
    tabFallback: tabFallback ?? this.tabFallback,
    backToTop: backToTop ?? this.backToTop,
    loading: loading ?? this.loading,
    showMore: showMore ?? this.showMore,
    colorHue: colorHue ?? this.colorHue,
    colorAlpha: colorAlpha ?? this.colorAlpha,
    colorSaturation: colorSaturation ?? this.colorSaturation,
    noColor: noColor ?? this.noColor,
    copy: copy ?? this.copy,
    copied: copied ?? this.copied,
    search: search ?? this.search,
    selectAll: selectAll ?? this.selectAll,
    sortedAscending: sortedAscending ?? this.sortedAscending,
    sortedDescending: sortedDescending ?? this.sortedDescending,
    notSorted: notSorted ?? this.notSorted,
    filterColumn: filterColumn ?? this.filterColumn,
    filtering: filtering ?? this.filtering,
    expandRow: expandRow ?? this.expandRow,
    collapseRow: collapseRow ?? this.collapseRow,
    selectRow: selectRow ?? this.selectRow,
    formRequired: formRequired ?? this.formRequired,
    formInvalid: formInvalid ?? this.formInvalid,
    formMismatch: formMismatch ?? this.formMismatch,
    formInvalidEmail: formInvalidEmail ?? this.formInvalidEmail,
    formInvalidUrl: formInvalidUrl ?? this.formInvalidUrl,
    formTooShort: formTooShort ?? this.formTooShort,
    formTooLong: formTooLong ?? this.formTooLong,
    formOptional: formOptional ?? this.formOptional,
    noMoreItems: noMoreItems ?? this.noMoreItems,
    perPage: perPage ?? this.perPage,
    selectTime: selectTime ?? this.selectTime,
    selectDate: selectDate ?? this.selectDate,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    today: today ?? this.today,
    quarters: quarters ?? this.quarters,
    shortMonths: shortMonths ?? this.shortMonths,
    shortWeekdays: shortWeekdays ?? this.shortWeekdays,
    firstDayOfWeek: firstDayOfWeek ?? this.firstDayOfWeek,
    now: now ?? this.now,
    am: am ?? this.am,
    pm: pm ?? this.pm,
    dayUnit: dayUnit ?? this.dayUnit,
    hourUnit: hourUnit ?? this.hourUnit,
    minuteUnit: minuteUnit ?? this.minuteUnit,
    secondUnit: secondUnit ?? this.secondUnit,
    digits: digits ?? this.digits,
  );

  @override
  bool operator ==(Object other) =>
      other is SeedLocalizations &&
      other.localeName == localeName &&
      other.ok == ok &&
      other.cancel == cancel &&
      other.previous == previous &&
      other.next == next &&
      other.finish == finish &&
      other.noData == noData &&
      other.noMoreItems == noMoreItems &&
      other.perPage == perPage &&
      other.selectTime == selectTime &&
      other.selectDate == selectDate &&
      other.startDate == startDate &&
      other.endDate == endDate &&
      other.today == today &&
      other.firstDayOfWeek == firstDayOfWeek &&
      other.now == now &&
      other.am == am &&
      other.pm == pm &&
      other.dayUnit == dayUnit &&
      other.hourUnit == hourUnit &&
      other.minuteUnit == minuteUnit &&
      other.secondUnit == secondUnit &&
      other.digits == digits;

  @override
  int get hashCode => Object.hash(
    localeName,
    ok,
    cancel,
    previous,
    next,
    finish,
    noData,
    noMoreItems,
  );

  // ===========================================================================
  // The languages that ship with the kit.
  //
  // Every word but `noMoreItems` is taken from the locale files of the
  // library this kit is modelled on, rather than translated here, so each
  // language says what its own speakers already read elsewhere.
  // `noMoreItems` has no counterpart there and is the one line in each
  // language awaiting a native reader.
  // ===========================================================================

  /// English. The fallback for anything unmatched.
  static const SeedLocalizations en = SeedLocalizations();

  /// Russian.
  static const SeedLocalizations ru = SeedLocalizations(
    localeName: 'ru',
    selectDate: 'Выберите дату',
    startDate: 'Дата начала',
    endDate: 'Дата окончания',
    today: 'Сегодня',
    firstDayOfWeek: DateTime.monday,
    quarters: ['Q1', 'Q2', 'Q3', 'Q4'],
    shortMonths: [
      'янв',
      'фев',
      'мар',
      'апр',
      'май',
      'июн',
      'июл',
      'авг',
      'сен',
      'окт',
      'ноя',
      'дек',
    ],
    shortWeekdays: ['пн', 'вт', 'ср', 'чт', 'пт', 'сб', 'вс'],
    selectTime: 'Выберите время',
    now: 'Сейчас',
    am: 'AM',
    pm: 'PM',
    dayUnit: 'д',
    hourUnit: 'ч',
    minuteUnit: 'м',
    secondUnit: 'с',
    cancel: 'Отмена',
    previous: 'Назад',
    next: 'Далее',
    finish: 'Завершить',
    noData: 'Нет данных',
    reset: 'Сбросить',
    close: 'Закрыть',
    goToPage: 'Перейти к',
    upload: 'Загрузить',
    chooseFile: 'Выберите файл',
    createOption: 'Создать «{text}»',
    tabFallback: 'Вкладка {n}',
    backToTop: 'Наверх',
    loading: 'Загрузка',
    showMore: 'Показать ещё',
    colorHue: 'Оттенок',
    colorAlpha: 'Прозрачность',
    colorSaturation: 'Насыщенность и яркость',
    noColor: 'Без цвета',
    copy: 'Копировать',
    copied: 'Скопировано',
    clear: 'Очистить',
    add: 'Добавить',
    remove: 'Убрать',
    retry: 'Повторить',
    preview: 'Просмотр',
    download: 'Скачать',
    selectAll: 'Выбрать всё',
    sortedAscending: 'сортировка по возрастанию',
    sortedDescending: 'сортировка по убыванию',
    notSorted: 'без сортировки',
    filterColumn: 'Фильтр',
    filtering: 'фильтрует',
    expandRow: 'Раскрыть строку',
    collapseRow: 'Свернуть строку',
    selectRow: 'Выбрать строку',
    formRequired: 'Обязательное поле',
    formInvalid: 'Недопустимое значение',
    formMismatch: 'Значения не совпадают',
    formInvalidEmail: 'Введите корректный адрес почты',
    formInvalidUrl: 'Введите корректный адрес сайта',
    formTooShort: 'Не менее {n}',
    formTooLong: 'Не более {n}',
    formOptional: '(необязательно)',
    search: 'Поиск',
    noMoreItems: 'Больше ничего нет',
    perPage: '/ стр.',
  );

  /// Turkmen.
  static const SeedLocalizations tk = SeedLocalizations(
    localeName: 'tk',
    selectDate: 'Senäni saýlaň',
    startDate: 'Başlangyç senesi',
    endDate: 'Ahyrky senesi',
    today: 'Şu gün',
    firstDayOfWeek: DateTime.monday,
    quarters: ['1-ç', '2-ç', '3-ç', '4-ç'],
    shortMonths: [
      'ýan',
      'few',
      'mart',
      'apr',
      'maý',
      'iýun',
      'iýul',
      'awg',
      'sen',
      'okt',
      'noý',
      'dek',
    ],
    shortWeekdays: ['duş', 'siş', 'çar', 'pen', 'ann', 'şen', 'ýek'],
    selectTime: 'Wagty saýlaň',
    now: 'Häzir',
    am: 'AM',
    pm: 'PM',
    dayUnit: 'g',
    hourUnit: 'sag',
    minuteUnit: 'min',
    secondUnit: 'sek',
    ok: 'Bolýar',
    cancel: 'Ýatyr',
    previous: 'Öňki',
    next: 'Indiki',
    finish: 'Tamamla',
    noData: 'Maglumat ýok',
    reset: 'Arassala',
    close: 'Ýap',
    goToPage: 'Geçmek',
    upload: 'Ýükle',
    chooseFile: 'Faýl saýlaň',
    createOption: '«{text}» döret',
    tabFallback: 'Bölüm {n}',
    backToTop: 'Ýokaryk',
    loading: 'Ýüklenýär',
    showMore: 'Ýene görkez',
    colorHue: 'Öwüşgin',
    colorAlpha: 'Aç-aýanlyk',
    colorSaturation: 'Doýgunlyk we ýagtylyk',
    noColor: 'Reňksiz',
    copy: 'Göçür',
    copied: 'Göçürildi',
    clear: 'Arassalamak',
    add: 'Goşmak',
    remove: 'Aýyrmak',
    retry: 'Gaýtadan synanyş',
    preview: 'Öňünden görmek',
    download: 'Ýüklemek',
    selectAll: 'Ählisini saýla',
    sortedAscending: 'ösüş tertibinde',
    sortedDescending: 'kemelme tertibinde',
    notSorted: 'tertipsiz',
    filterColumn: 'Filtr',
    filtering: 'filtrleýär',
    expandRow: 'Setiri aç',
    collapseRow: 'Setiri ýap',
    selectRow: 'Setiri saýla',
    formRequired: 'Hökmany meýdan',
    formInvalid: 'Nädogry bahа',
    formMismatch: 'Bahalar gabat gelmeýär',
    formInvalidEmail: 'Dogry e-poçta salgysyny giriziň',
    formInvalidUrl: 'Dogry web salgysyny giriziň',
    formTooShort: 'Iň azyndan {n}',
    formTooLong: 'Iň köp {n}',
    formOptional: '(hökman däl)',
    search: 'Gözleg',
    noMoreItems: 'Başga zat ýok',
    perPage: '/ sahypa',
  );

  /// German.
  static const SeedLocalizations de = SeedLocalizations(
    localeName: 'de',
    selectDate: 'Datum wählen',
    startDate: 'Startdatum',
    endDate: 'Enddatum',
    today: 'Heute',
    firstDayOfWeek: DateTime.monday,
    quarters: ['Q1', 'Q2', 'Q3', 'Q4'],
    shortMonths: [
      'Jan',
      'Feb',
      'Mär',
      'Apr',
      'Mai',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Okt',
      'Nov',
      'Dez',
    ],
    shortWeekdays: ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'],
    selectTime: 'Zeit auswählen',
    now: 'Jetzt',
    am: 'AM',
    pm: 'PM',
    dayUnit: 'T',
    hourUnit: 'Std',
    minuteUnit: 'Min',
    secondUnit: 'Sek',
    cancel: 'Abbrechen',
    previous: 'Zurück',
    next: 'Weiter',
    finish: 'Fertig',
    noData: 'Keine Daten',
    reset: 'Zurücksetzen',
    close: 'Schließen',
    goToPage: 'Gehe zu',
    upload: 'Hochladen',
    chooseFile: 'Datei auswählen',
    createOption: '„{text}“ erstellen',
    tabFallback: 'Tab {n}',
    backToTop: 'Nach oben',
    loading: 'Wird geladen',
    showMore: 'Mehr anzeigen',
    colorHue: 'Farbton',
    colorAlpha: 'Deckkraft',
    colorSaturation: 'Sättigung und Helligkeit',
    noColor: 'Keine Farbe',
    copy: 'Kopieren',
    copied: 'Kopiert',
    clear: 'Leeren',
    add: 'Hinzufügen',
    remove: 'Entfernen',
    retry: 'Erneut versuchen',
    preview: 'Vorschau',
    download: 'Herunterladen',
    selectAll: 'Alle auswählen',
    sortedAscending: 'aufsteigend sortiert',
    sortedDescending: 'absteigend sortiert',
    notSorted: 'nicht sortiert',
    filterColumn: 'Filter',
    filtering: 'filtert',
    expandRow: 'Zeile ausklappen',
    collapseRow: 'Zeile einklappen',
    selectRow: 'Zeile auswählen',
    formRequired: 'Pflichtfeld',
    formInvalid: 'Ungültiger Wert',
    formMismatch: 'Die Werte stimmen nicht überein',
    formInvalidEmail: 'Gültige E-Mail-Adresse eingeben',
    formInvalidUrl: 'Gültige Webadresse eingeben',
    formTooShort: 'Mindestens {n}',
    formTooLong: 'Höchstens {n}',
    formOptional: '(optional)',
    search: 'Suchen',
    noMoreItems: 'Keine weiteren Einträge',
    perPage: '/ Seite',
  );

  /// French.
  static const SeedLocalizations fr = SeedLocalizations(
    localeName: 'fr',
    selectDate: 'Sélectionner une date',
    startDate: 'Date de début',
    endDate: 'Date de fin',
    today: 'Aujourd\'hui',
    firstDayOfWeek: DateTime.monday,
    quarters: ['T1', 'T2', 'T3', 'T4'],
    shortMonths: [
      'janv',
      'févr',
      'mars',
      'avr',
      'mai',
      'juin',
      'juil',
      'août',
      'sept',
      'oct',
      'nov',
      'déc',
    ],
    shortWeekdays: ['lun', 'mar', 'mer', 'jeu', 'ven', 'sam', 'dim'],
    selectTime: 'Sélectionner l\'heure',
    now: 'Maintenant',
    am: 'AM',
    pm: 'PM',
    dayUnit: 'j',
    hourUnit: 'h',
    minuteUnit: 'min',
    secondUnit: 's',
    cancel: 'Annuler',
    previous: 'Étape précédente',
    next: 'Étape suivante',
    finish: 'Fin de la visite guidée',
    noData: 'Aucune donnée',
    reset: 'Réinitialiser',
    close: 'Fermer',
    goToPage: 'Aller à',
    upload: 'Téléverser',
    chooseFile: 'Choisir un fichier',
    createOption: 'Créer « {text} »',
    tabFallback: 'Onglet {n}',
    backToTop: 'Haut de page',
    loading: 'Chargement',
    showMore: 'Afficher plus',
    colorHue: 'Teinte',
    colorAlpha: 'Opacité',
    colorSaturation: 'Saturation et luminosité',
    noColor: 'Aucune couleur',
    copy: 'Copier',
    copied: 'Copié',
    clear: 'Effacer',
    add: 'Ajouter',
    remove: 'Retirer',
    retry: 'Réessayer',
    preview: 'Aperçu',
    download: 'Télécharger',
    selectAll: 'Tout sélectionner',
    sortedAscending: 'trié par ordre croissant',
    sortedDescending: 'trié par ordre décroissant',
    notSorted: 'non trié',
    filterColumn: 'Filtrer',
    filtering: 'filtre actif',
    expandRow: 'Développer la ligne',
    collapseRow: 'Réduire la ligne',
    selectRow: 'Sélectionner la ligne',
    formRequired: 'Champ obligatoire',
    formInvalid: 'Valeur non valide',
    formMismatch: 'Les valeurs ne correspondent pas',
    formInvalidEmail: 'Saisissez une adresse e-mail valide',
    formInvalidUrl: 'Saisissez une adresse web valide',
    formTooShort: 'Au moins {n}',
    formTooLong: 'Au plus {n}',
    formOptional: '(facultatif)',
    search: 'Rechercher',
    noMoreItems: 'Aucun élément supplémentaire',
    perPage: '/ page',
  );

  /// Spanish.
  static const SeedLocalizations es = SeedLocalizations(
    localeName: 'es',
    selectDate: 'Seleccionar fecha',
    startDate: 'Fecha de inicio',
    endDate: 'Fecha de fin',
    today: 'Hoy',
    firstDayOfWeek: DateTime.monday,
    quarters: ['T1', 'T2', 'T3', 'T4'],
    shortMonths: [
      'ene',
      'feb',
      'mar',
      'abr',
      'may',
      'jun',
      'jul',
      'ago',
      'sep',
      'oct',
      'nov',
      'dic',
    ],
    shortWeekdays: ['lun', 'mar', 'mié', 'jue', 'vie', 'sáb', 'dom'],
    selectTime: 'Seleccionar hora',
    now: 'Ahora',
    am: 'AM',
    pm: 'PM',
    dayUnit: 'd',
    hourUnit: 'h',
    minuteUnit: 'min',
    secondUnit: 's',
    ok: 'Aceptar',
    cancel: 'Cancelar',
    previous: 'Anterior',
    next: 'Siguiente',
    finish: 'Finalizar',
    noData: 'Sin datos',
    reset: 'Restablecer',
    close: 'Cerrar',
    goToPage: 'Ir a',
    upload: 'Subir',
    chooseFile: 'Elegir un archivo',
    createOption: 'Crear «{text}»',
    tabFallback: 'Pestaña {n}',
    backToTop: 'Volver arriba',
    loading: 'Cargando',
    showMore: 'Mostrar más',
    colorHue: 'Tono',
    colorAlpha: 'Opacidad',
    colorSaturation: 'Saturación y brillo',
    noColor: 'Sin color',
    copy: 'Copiar',
    copied: 'Copiado',
    clear: 'Borrar',
    add: 'Añadir',
    remove: 'Quitar',
    retry: 'Reintentar',
    preview: 'Vista previa',
    download: 'Descargar',
    selectAll: 'Seleccionar todo',
    sortedAscending: 'orden ascendente',
    sortedDescending: 'orden descendente',
    notSorted: 'sin ordenar',
    filterColumn: 'Filtrar',
    filtering: 'filtrando',
    expandRow: 'Expandir fila',
    collapseRow: 'Contraer fila',
    selectRow: 'Seleccionar fila',
    formRequired: 'Campo obligatorio',
    formInvalid: 'Valor no válido',
    formMismatch: 'Los valores no coinciden',
    formInvalidEmail: 'Introduce un correo válido',
    formInvalidUrl: 'Introduce una dirección web válida',
    formTooShort: 'Al menos {n}',
    formTooLong: 'Como máximo {n}',
    formOptional: '(opcional)',
    search: 'Buscar',
    noMoreItems: 'No hay más elementos',
    perPage: '/ página',
  );

  /// Chinese, simplified.
  static const SeedLocalizations zh = SeedLocalizations(
    localeName: 'zh',
    selectDate: '请选择日期',
    startDate: '开始日期',
    endDate: '结束日期',
    today: '今天',
    firstDayOfWeek: DateTime.monday,
    quarters: ['一季度', '二季度', '三季度', '四季度'],
    shortMonths: [
      '1月',
      '2月',
      '3月',
      '4月',
      '5月',
      '6月',
      '7月',
      '8月',
      '9月',
      '10月',
      '11月',
      '12月',
    ],
    shortWeekdays: ['一', '二', '三', '四', '五', '六', '日'],
    selectTime: '请选择时间',
    now: '此刻',
    am: '上午',
    pm: '下午',
    dayUnit: '天',
    hourUnit: '时',
    minuteUnit: '分',
    secondUnit: '秒',
    ok: '确定',
    cancel: '取消',
    previous: '上一步',
    next: '下一步',
    finish: '结束导览',
    noData: '暂无数据',
    reset: '重置',
    close: '关闭',
    goToPage: '跳至',
    upload: '上传',
    chooseFile: '选择文件',
    createOption: '创建“{text}”',
    tabFallback: '标签页 {n}',
    backToTop: '回到顶部',
    loading: '加载中',
    showMore: '显示更多',
    colorHue: '色相',
    colorAlpha: '不透明度',
    colorSaturation: '饱和度和亮度',
    noColor: '无颜色',
    copy: '复制',
    copied: '已复制',
    clear: '清除',
    add: '添加',
    remove: '移除',
    retry: '重试',
    preview: '预览',
    download: '下载',
    selectAll: '全选',
    sortedAscending: '升序排序',
    sortedDescending: '降序排序',
    notSorted: '未排序',
    filterColumn: '筛选',
    filtering: '正在筛选',
    expandRow: '展开行',
    collapseRow: '收起行',
    selectRow: '选择此行',
    formRequired: '此项为必填项',
    formInvalid: '值不合法',
    formMismatch: '两次输入不一致',
    formInvalidEmail: '请输入有效的邮箱地址',
    formInvalidUrl: '请输入有效的网址',
    formTooShort: '不少于 {n}',
    formTooLong: '不超过 {n}',
    formOptional: '（选填）',
    search: '搜索',
    noMoreItems: '没有更多了',
    perPage: '条/页',
  );

  /// Japanese.
  static const SeedLocalizations ja = SeedLocalizations(
    localeName: 'ja',
    selectDate: '日付を選択',
    startDate: '開始日',
    endDate: '終了日',
    today: '今日',
    firstDayOfWeek: DateTime.sunday,
    quarters: ['第1四半期', '第2四半期', '第3四半期', '第4四半期'],
    shortMonths: [
      '1月',
      '2月',
      '3月',
      '4月',
      '5月',
      '6月',
      '7月',
      '8月',
      '9月',
      '10月',
      '11月',
      '12月',
    ],
    shortWeekdays: ['月', '火', '水', '木', '金', '土', '日'],
    selectTime: '時間を選択',
    now: '現在',
    am: '午前',
    pm: '午後',
    dayUnit: '日',
    hourUnit: '時',
    minuteUnit: '分',
    secondUnit: '秒',
    cancel: 'キャンセル',
    previous: '前の',
    next: '次',
    finish: '仕上げる',
    noData: 'データなし',
    reset: 'リセット',
    close: '閉じる',
    goToPage: '移動',
    upload: 'アップロード',
    chooseFile: 'ファイルを選択',
    createOption: '「{text}」を作成',
    tabFallback: 'タブ {n}',
    backToTop: 'トップへ戻る',
    loading: '読み込み中',
    showMore: 'さらに表示',
    colorHue: '色相',
    colorAlpha: '不透明度',
    colorSaturation: '彩度と明度',
    noColor: '色なし',
    copy: 'コピー',
    copied: 'コピーしました',
    clear: 'クリア',
    add: '追加',
    remove: '削除',
    retry: '再試行',
    preview: 'プレビュー',
    download: 'ダウンロード',
    selectAll: 'すべて選択',
    sortedAscending: '昇順で並べ替え',
    sortedDescending: '降順で並べ替え',
    notSorted: '並べ替えなし',
    filterColumn: '絞り込み',
    filtering: '絞り込み中',
    expandRow: '行を展開',
    collapseRow: '行を折りたたむ',
    selectRow: '行を選択',
    formRequired: '必須項目です',
    formInvalid: '値が正しくありません',
    formMismatch: '値が一致しません',
    formInvalidEmail: '有効なメールアドレスを入力してください',
    formInvalidUrl: '有効なURLを入力してください',
    formTooShort: '{n} 以上',
    formTooLong: '{n} 以下',
    formOptional: '（任意）',
    search: '検索',
    noMoreItems: 'これ以上ありません',
    perPage: '件/ページ',
  );

  /// Turkish.
  static const SeedLocalizations tr = SeedLocalizations(
    localeName: 'tr',
    selectDate: 'Tarih seçin',
    startDate: 'Başlangıç tarihi',
    endDate: 'Bitiş tarihi',
    today: 'Bugün',
    firstDayOfWeek: DateTime.monday,
    quarters: ['Ç1', 'Ç2', 'Ç3', 'Ç4'],
    shortMonths: [
      'Oca',
      'Şub',
      'Mar',
      'Nis',
      'May',
      'Haz',
      'Tem',
      'Ağu',
      'Eyl',
      'Eki',
      'Kas',
      'Ara',
    ],
    shortWeekdays: ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'],
    selectTime: 'Saat seçin',
    now: 'Şimdi',
    am: 'ÖÖ',
    pm: 'ÖS',
    dayUnit: 'g',
    hourUnit: 'sa',
    minuteUnit: 'dk',
    secondUnit: 'sn',
    ok: 'Tamam',
    cancel: 'İptal',
    previous: 'Önceki',
    next: 'Sonraki',
    finish: 'Bitir',
    noData: 'Veri yok',
    reset: 'Sıfırla',
    close: 'Kapat',
    goToPage: 'Git',
    upload: 'Yükle',
    chooseFile: 'Dosya seçin',
    createOption: '"{text}" oluştur',
    tabFallback: 'Sekme {n}',
    backToTop: 'Başa dön',
    loading: 'Yükleniyor',
    showMore: 'Daha fazla göster',
    colorHue: 'Ton',
    colorAlpha: 'Opaklık',
    colorSaturation: 'Doygunluk ve parlaklık',
    noColor: 'Renk yok',
    copy: 'Kopyala',
    copied: 'Kopyalandı',
    clear: 'Temizle',
    add: 'Ekle',
    remove: 'Kaldır',
    retry: 'Yeniden dene',
    preview: 'Önizleme',
    download: 'İndir',
    selectAll: 'Tümünü seç',
    sortedAscending: 'artan sırada',
    sortedDescending: 'azalan sırada',
    notSorted: 'sıralanmamış',
    filterColumn: 'Filtre',
    filtering: 'filtreliyor',
    expandRow: 'Satırı genişlet',
    collapseRow: 'Satırı daralt',
    selectRow: 'Satırı seç',
    formRequired: 'Zorunlu alan',
    formInvalid: 'Geçersiz değer',
    formMismatch: 'Değerler eşleşmiyor',
    formInvalidEmail: 'Geçerli bir e-posta adresi girin',
    formInvalidUrl: 'Geçerli bir web adresi girin',
    formTooShort: 'En az {n}',
    formTooLong: 'En çok {n}',
    formOptional: '(isteğe bağlı)',
    search: 'Ara',
    noMoreItems: 'Başka öğe yok',
    perPage: '/ sayfa',
  );

  /// Portuguese.
  static const SeedLocalizations pt = SeedLocalizations(
    localeName: 'pt',
    selectDate: 'Selecionar data',
    startDate: 'Data de início',
    endDate: 'Data de fim',
    today: 'Hoje',
    firstDayOfWeek: DateTime.sunday,
    quarters: ['T1', 'T2', 'T3', 'T4'],
    shortMonths: [
      'jan',
      'fev',
      'mar',
      'abr',
      'mai',
      'jun',
      'jul',
      'ago',
      'set',
      'out',
      'nov',
      'dez',
    ],
    shortWeekdays: ['seg', 'ter', 'qua', 'qui', 'sex', 'sáb', 'dom'],
    selectTime: 'Selecionar hora',
    now: 'Agora',
    am: 'AM',
    pm: 'PM',
    dayUnit: 'd',
    hourUnit: 'h',
    minuteUnit: 'min',
    secondUnit: 's',
    cancel: 'Cancelar',
    previous: 'Anterior',
    next: 'Próximo',
    finish: 'Finalizar',
    noData: 'Sem conteúdo',
    reset: 'Redefinir',
    close: 'Fechar',
    goToPage: 'Ir para',
    upload: 'Enviar',
    chooseFile: 'Escolher um arquivo',
    createOption: 'Criar "{text}"',
    tabFallback: 'Aba {n}',
    backToTop: 'Voltar ao topo',
    loading: 'Carregando',
    showMore: 'Mostrar mais',
    colorHue: 'Matiz',
    colorAlpha: 'Opacidade',
    colorSaturation: 'Saturação e brilho',
    noColor: 'Sem cor',
    copy: 'Copiar',
    copied: 'Copiado',
    clear: 'Limpar',
    add: 'Adicionar',
    remove: 'Remover',
    retry: 'Tentar novamente',
    preview: 'Pré-visualizar',
    download: 'Baixar',
    selectAll: 'Selecionar tudo',
    sortedAscending: 'ordenado crescente',
    sortedDescending: 'ordenado decrescente',
    notSorted: 'sem ordenação',
    filterColumn: 'Filtrar',
    filtering: 'filtrando',
    expandRow: 'Expandir linha',
    collapseRow: 'Recolher linha',
    selectRow: 'Selecionar linha',
    formRequired: 'Campo obrigatório',
    formInvalid: 'Valor inválido',
    formMismatch: 'Os valores não coincidem',
    formInvalidEmail: 'Informe um e-mail válido',
    formInvalidUrl: 'Informe um endereço web válido',
    formTooShort: 'No mínimo {n}',
    formTooLong: 'No máximo {n}',
    formOptional: '(opcional)',
    search: 'Pesquisar',
    noMoreItems: 'Não há mais itens',
    perPage: '/ página',
  );

  /// Arabic. Read right to left.
  static const SeedLocalizations ar = SeedLocalizations(
    localeName: 'ar',
    selectDate: 'اختر التاريخ',
    startDate: 'تاريخ البدء',
    endDate: 'تاريخ الانتهاء',
    today: 'اليوم',
    firstDayOfWeek: DateTime.saturday,
    quarters: ['ر1', 'ر2', 'ر3', 'ر4'],
    shortMonths: [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ],
    shortWeekdays: ['اثن', 'ثلا', 'أرب', 'خمي', 'جمع', 'سبت', 'أحد'],
    selectTime: 'اختر الوقت',
    now: 'الآن',
    am: 'ص',
    pm: 'م',
    dayUnit: 'ي',
    hourUnit: 'س',
    minuteUnit: 'د',
    secondUnit: 'ث',
    ok: 'تأكيد',
    cancel: 'إلغاء',
    previous: 'السابق',
    next: 'التالي',
    finish: 'إنهاء',
    noData: 'لا توجد بيانات',
    reset: 'إعادة تعيين',
    close: 'إغلاق',
    goToPage: 'انتقل إلى',
    upload: 'رفع',
    chooseFile: 'اختر ملفًا',
    createOption: 'إنشاء "{text}"',
    tabFallback: 'علامة التبويب {n}',
    backToTop: 'العودة إلى الأعلى',
    loading: 'جارٍ التحميل',
    showMore: 'عرض المزيد',
    colorHue: 'تدرج اللون',
    colorAlpha: 'العتامة',
    colorSaturation: 'التشبع والسطوع',
    noColor: 'بلا لون',
    copy: 'نسخ',
    copied: 'تم النسخ',
    clear: 'مسح',
    add: 'إضافة',
    remove: 'إزالة',
    retry: 'إعادة المحاولة',
    preview: 'معاينة',
    download: 'تنزيل',
    selectAll: 'تحديد الكل',
    sortedAscending: 'مرتب تصاعديًا',
    sortedDescending: 'مرتب تنازليًا',
    notSorted: 'غير مرتب',
    filterColumn: 'تصفية',
    filtering: 'قيد التصفية',
    expandRow: 'توسيع الصف',
    collapseRow: 'طي الصف',
    selectRow: 'تحديد الصف',
    formRequired: 'هذا الحقل مطلوب',
    formInvalid: 'قيمة غير صالحة',
    formMismatch: 'القيمتان غير متطابقتين',
    formInvalidEmail: 'أدخل بريدًا إلكترونيًا صالحًا',
    formInvalidUrl: 'أدخل عنوان موقع صالحًا',
    formTooShort: '{n} على الأقل',
    formTooLong: '{n} على الأكثر',
    formOptional: '(اختياري)',
    search: 'بحث',
    noMoreItems: 'لا مزيد من العناصر',
    perPage: '/ صفحة',
    digits: arabicIndicDigits,
  );

  /// Hebrew. Read right to left.
  static const SeedLocalizations he = SeedLocalizations(
    localeName: 'he',
    selectDate: 'בחר תאריך',
    startDate: 'תאריך התחלה',
    endDate: 'תאריך סיום',
    today: 'היום',
    firstDayOfWeek: DateTime.sunday,
    quarters: ['רבעון 1', 'רבעון 2', 'רבעון 3', 'רבעון 4'],
    shortMonths: [
      'ינו',
      'פבר',
      'מרץ',
      'אפר',
      'מאי',
      'יונ',
      'יול',
      'אוג',
      'ספט',
      'אוק',
      'נוב',
      'דצמ',
    ],
    shortWeekdays: ['ב', 'ג', 'ד', 'ה', 'ו', 'ש', 'א'],
    selectTime: 'בחר שעה',
    now: 'עכשיו',
    am: 'AM',
    pm: 'PM',
    dayUnit: 'י',
    hourUnit: 'ש',
    minuteUnit: 'ד',
    secondUnit: 'שנ',
    ok: 'אישור',
    cancel: 'ביטול',
    previous: 'הקודם',
    next: 'הבא',
    finish: 'סיום',
    noData: 'אין נתונים',
    reset: 'איפוס',
    close: 'סגור',
    goToPage: 'מעבר אל',
    upload: 'העלאה',
    chooseFile: 'בחירת קובץ',
    createOption: 'יצירת "{text}"',
    tabFallback: 'כרטיסייה {n}',
    backToTop: 'חזרה למעלה',
    loading: 'טוען',
    showMore: 'הצג עוד',
    colorHue: 'גוון',
    colorAlpha: 'אטימות',
    colorSaturation: 'רוויה ובהירות',
    noColor: 'ללא צבע',
    copy: 'העתק',
    copied: 'הועתק',
    clear: 'ניקוי',
    add: 'הוספה',
    remove: 'הסרה',
    retry: 'ניסיון חוזר',
    preview: 'תצוגה מקדימה',
    download: 'הורדה',
    selectAll: 'בחר הכול',
    sortedAscending: 'ממוין בסדר עולה',
    sortedDescending: 'ממוין בסדר יורד',
    notSorted: 'לא ממוין',
    filterColumn: 'סינון',
    filtering: 'מסנן',
    expandRow: 'הרחב שורה',
    collapseRow: 'כווץ שורה',
    selectRow: 'בחר שורה',
    formRequired: 'שדה חובה',
    formInvalid: 'ערך לא תקין',
    formMismatch: 'הערכים אינם תואמים',
    formInvalidEmail: 'הזן כתובת דוא"ל תקינה',
    formInvalidUrl: 'הזן כתובת אתר תקינה',
    formTooShort: 'לפחות {n}',
    formTooLong: 'לכל היותר {n}',
    formOptional: '(רשות)',
    search: 'חיפוש',
    noMoreItems: 'אין פריטים נוספים',
    perPage: '/ עמוד',
  );

  /// Hindi.
  static const SeedLocalizations hi = _hi;

  /// Chinese in the traditional script: Taiwan, Hong Kong, Macau.
  static const SeedLocalizations zhHant = _zhHant;

  /// Korean.
  static const SeedLocalizations ko = _ko;

  /// Albanian.
  static const SeedLocalizations sq = _sq;

  /// Estonian.
  static const SeedLocalizations et = _et;

  /// Azerbaijani.
  static const SeedLocalizations az = _az;

  /// Bulgarian.
  static const SeedLocalizations bg = _bg;

  /// Belarusian.
  static const SeedLocalizations be = _be;

  /// Icelandic.
  static const SeedLocalizations icelandic = _icelandic;

  /// Polish.
  static const SeedLocalizations pl = _pl;

  /// Danish.
  static const SeedLocalizations da = _da;

  /// Slovak.
  static const SeedLocalizations sk = _sk;

  /// Croatian.
  static const SeedLocalizations hr = _hr;

  /// Dutch.
  static const SeedLocalizations nl = _nl;

  /// Czech.
  static const SeedLocalizations cs = _cs;

  /// Greek.
  static const SeedLocalizations el = _el;

  /// Ukrainian.
  static const SeedLocalizations uk = _uk;

  /// Vietnamese.
  static const SeedLocalizations vi = _vi;

  /// Italian.
  static const SeedLocalizations it = _it;

  /// Malay.
  static const SeedLocalizations ms = _ms;

  /// Serbian.
  static const SeedLocalizations sr = _sr;

  /// Romanian.
  static const SeedLocalizations ro = _ro;

  /// Hungarian.
  static const SeedLocalizations hu = _hu;

  /// Swahili.
  static const SeedLocalizations sw = _sw;

  /// Indonesian.
  static const SeedLocalizations id = _id;

  /// Thai.
  static const SeedLocalizations th = _th;

  /// Bosnian.
  static const SeedLocalizations bs = _bs;

  /// Burmese.
  static const SeedLocalizations my = _my;

  /// Bengali.
  static const SeedLocalizations bn = _bn;

  /// Persian.
  static const SeedLocalizations fa = _fa;

  /// Urdu.
  static const SeedLocalizations ur = _ur;

  /// Swedish.
  static const SeedLocalizations sv = _sv;

  /// Norwegian Bokmål.
  static const SeedLocalizations nb = _nb;

  /// Finnish.
  static const SeedLocalizations fi = _fi;

  /// Lao.
  static const SeedLocalizations lo = _lo;

  /// Khmer.
  static const SeedLocalizations km = _km;

  /// Zulu.
  static const SeedLocalizations zu = _zu;

  /// Every language the kit ships, by language code. Traditional Chinese
  /// is not here: it shares `zh`, and [forLocale] tells the two apart.
  static const Map<String, SeedLocalizations> byLanguage = {
    'en': en,
    'ru': ru,
    'tk': tk,
    'de': de,
    'fr': fr,
    'es': es,
    'zh': zh,
    'ja': ja,
    'tr': tr,
    'pt': pt,
    'ar': ar,
    'he': he,
    'hi': hi,
    'ko': ko,
    'sq': sq,
    'et': et,
    'az': az,
    'bg': bg,
    'be': be,
    'is': icelandic,
    'pl': pl,
    'da': da,
    'sk': sk,
    'hr': hr,
    'nl': nl,
    'cs': cs,
    'el': el,
    'uk': uk,
    'vi': vi,
    'it': it,
    'ms': ms,
    'sr': sr,
    'ro': ro,
    'hu': hu,
    'sw': sw,
    'id': id,
    'th': th,
    'bs': bs,
    'my': my,
    'bn': bn,
    'fa': fa,
    'ur': ur,
    'sv': sv,
    'nb': nb,
    'fi': fi,
    'lo': lo,
    'km': km,
    'zu': zu,
  };

  /// For `MaterialApp.supportedLocales`.
  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('ru'),
    Locale('tk'),
    Locale('de'),
    Locale('fr'),
    Locale('es'),
    Locale('zh'),
    Locale('ja'),
    Locale('tr'),
    Locale('pt'),
    Locale('ar'),
    Locale('he'),
    Locale('hi'),
    Locale('ko'),
    Locale('sq'),
    Locale('et'),
    Locale('az'),
    Locale('bg'),
    Locale('be'),
    Locale('is'),
    Locale('pl'),
    Locale('da'),
    Locale('sk'),
    Locale('hr'),
    Locale('nl'),
    Locale('cs'),
    Locale('el'),
    Locale('uk'),
    Locale('vi'),
    Locale('it'),
    Locale('ms'),
    Locale('sr'),
    Locale('ro'),
    Locale('hu'),
    Locale('sw'),
    Locale('id'),
    Locale('th'),
    Locale('bs'),
    Locale('my'),
    Locale('bn'),
    Locale('fa'),
    Locale('ur'),
    Locale('sv'),
    Locale('nb'),
    Locale('fi'),
    Locale('lo'),
    Locale('km'),
    Locale('zu'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ];

  /// The words for [locale], falling back to [en].
  ///
  /// Matched on the language alone, with one exception. A country or script
  /// mostly tells the kit nothing it needs — none of these words differs
  /// between `pt_BR` and `pt_PT` — and matching on the whole tag would drop
  /// such a locale to English over a distinction that does not exist here.
  ///
  /// Chinese is the exception: the traditional script is a different set of
  /// characters, not a different spelling. `zh_Hant`, and `zh` with no script
  /// in Taiwan, Hong Kong or Macau, get [zhHant]; the rest get [zh].
  static SeedLocalizations forLocale(Locale locale) {
    if (locale.languageCode == 'zh') {
      final script = locale.scriptCode;
      final traditional = script == null
          ? const {'TW', 'HK', 'MO'}.contains(locale.countryCode)
          : script == 'Hant';
      if (traditional) return zhHant;
    }
    return byLanguage[locale.languageCode] ?? en;
  }

  /// The words in scope, from the delegate.
  ///
  /// Falls back to [en] when the delegate was never registered, rather than
  /// throwing: a widget kit has to draw in any application, wired up or not.
  ///
  /// Prefer `context.seedLocale`, which also honours [ConfigProvider].
  static SeedLocalizations of(BuildContext context) =>
      Localizations.of<SeedLocalizations>(context, SeedLocalizations) ?? en;

  /// Follows the app's locale. See the class doc.
  static const LocalizationsDelegate<SeedLocalizations> delegate =
      _SeedLocalizationsDelegate();
}

class _SeedLocalizationsDelegate
    extends LocalizationsDelegate<SeedLocalizations> {
  const _SeedLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      SeedLocalizations.byLanguage.containsKey(locale.languageCode);

  // Synchronous on purpose: an asynchronous load would draw one frame with no
  // words in it, and the words are already here as constants.
  @override
  Future<SeedLocalizations> load(Locale locale) =>
      SynchronousFuture(SeedLocalizations.forLocale(locale));

  @override
  bool shouldReload(_SeedLocalizationsDelegate old) => false;
}
