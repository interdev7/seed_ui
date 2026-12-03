import 'package:cupertino_ui/cupertino_ui.dart'
    show cupertinoTextSelectionHandleControls;
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/gestures.dart' show TapDragUpDetails;
import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart'
    show materialTextSelectionHandleControls;

import '../../icons/icons.dart';
import '../../theme/config_provider.dart';
import '../../theme/design_token.dart';
import '../../theme/palette.dart';
import '../../utils/size_resolver.dart';
import '../general/compact.dart';

/// A validation status that recolours a [Input]'s border.
enum InputStatus {
  /// An amber border — the value is questionable but accepted.
  warning,

  /// A red border — the value is not valid.
  error,
}

/// Arguments passed to [CountConfig.formatter] when rendering a custom
/// character counter.
@immutable
class CountArgs {
  /// Creates a [CountArgs].
  const CountArgs({required this.value, required this.count, this.maxLength});

  /// The current text.
  final String value;

  /// The counted length of [value] (per the configured strategy).
  final int count;

  /// The soft maximum, if one is set.
  final int? maxLength;
}

/// Character-count behaviour for a [Input]. Unlike [Input.maxLength]
/// (a hard cap enforced while typing), [max] is a *soft* limit: exceeding it
/// marks the field with a warning but does not truncate — unless
/// [exceedFormatter] is given.
@immutable
class CountConfig {
  /// Creates a [CountConfig].
  const CountConfig({
    this.max,
    this.strategy,
    this.show = false,
    this.formatter,
    this.exceedFormatter,
  });

  /// The soft maximum character count. Exceeding it warns but keeps the text.
  final int? max;

  /// Custom counting. The default counts UTF-16 code units; pass
  /// `(t) => t.characters.length` to count graphemes so an emoji counts as one.
  final int Function(String value)? strategy;

  /// Whether to render the counter beside the field.
  final bool show;

  /// Custom counter widget, overriding the default `count / max` text.
  final Widget Function(CountArgs args)? formatter;

  /// Clips the value when it exceeds [max]. Without it the field is not
  /// truncated, only warned. Runs as an input formatter while typing.
  final String Function(String value, int max)? exceedFormatter;

  /// The counted length of [value] under this config's strategy.
  int count(String value) => (strategy ?? (s) => s.length)(value);
}

/// Search-box behaviour for a [Input]: a trailing button (or icon) that
/// reports the value through [onSearch].
@immutable
class SearchConfig {
  /// Creates a [SearchConfig].
  const SearchConfig({
    this.enterButton = false,
    this.enterButtonLabel,
    this.loading = false,
    this.onSearch,
    this.searchIcon,
  });

  /// With no [enterButtonLabel]: `false` renders a plain search icon inside the
  /// field, `true` renders a primary search button on the right.
  final bool enterButton;

  /// A custom label for the attached primary button (implies a button).
  final Widget? enterButtonLabel;

  /// Shows a spinner on the search control while a search runs.
  final bool loading;

  /// Called with the value when the user clicks search or presses Enter.
  final ValueChanged<String>? onSearch;

  /// Replaces the default magnifier glyph.
  final Widget? searchIcon;

  bool get _attached => enterButton || enterButtonLabel != null;
}

/// Password behaviour for a [Input]: masks the text and, by default, offers
/// a reveal toggle.
@immutable
class PasswordConfig {
  /// Creates a [PasswordConfig].
  const PasswordConfig({
    this.visibilityToggle = true,
    this.iconBuilder,
    @Deprecated('Use iconBuilder. Will be removed in 1.0.0.') this.iconRender,
    this.onVisibleChanged,
  });

  /// Whether the reveal toggle is shown.
  final bool visibilityToggle;

  /// Custom toggle glyph. `visible` is whether the text is currently revealed.
  final Widget Function(bool visible)? iconBuilder;

  /// The old name for [iconBuilder].
  @Deprecated('Use iconBuilder. Will be removed in 1.0.0.')
  final Widget Function(bool visible)? iconRender;

  /// Called when the password's visibility toggles. `visible` is the new state.
  final ValueChanged<bool>? onVisibleChanged;
}

/// Per-component design tokens for [Input].
///
/// Every field is an override; a null one falls back to the value derived from
/// the global theme. Supply one globally through `ThemeData(components:
/// ComponentsConfig(input: InputToken(...)))`,
/// or per instance via [Input.token].
@immutable
class InputToken {
  /// Creates an [InputToken].
  const InputToken({
    this.colorBorder,
    this.activeBorderColor,
    this.hoverBorderColor,
    this.colorBgContainer,
    this.colorText,
    this.colorTextPlaceholder,
    this.focusRing,
    this.paddingInline,
    this.paddingInlineSM,
    this.paddingInlineLG,
    this.paddingBlock,
    this.paddingBlockSM,
    this.paddingBlockLG,
    this.borderRadius,
    this.borderRadiusSM,
    this.borderRadiusLG,
    this.fontSize,
    this.fontSizeSM,
    this.fontSizeLG,
  });

  /// Default border color (`colorBorder`).
  final Color? colorBorder;

  /// Border color when focused (`activeBorderColor`).
  final Color? activeBorderColor;

  /// Border color when hovered (`hoverBorderColor`).
  final Color? hoverBorderColor;

  /// Input background color (`colorBgContainer`).
  final Color? colorBgContainer;

  /// Input text color (`colorText`).
  final Color? colorText;

  /// Placeholder text color (`colorTextPlaceholder`).
  final Color? colorTextPlaceholder;

  /// The halo around a focused field (`focusRing`).
  ///
  /// Null takes a wash of whatever colour the border has turned — primary,
  /// or the status colour. Name a transparent colour for a field with no
  /// chrome at all: a border made transparent still glowed without this.
  final Color? focusRing;

  /// Horizontal padding for middle size (`paddingInline`).
  final double? paddingInline;

  /// Horizontal padding for small size (`paddingInlineSM`).
  final double? paddingInlineSM;

  /// Horizontal padding for large size (`paddingInlineLG`).
  final double? paddingInlineLG;

  /// Vertical padding for middle size (`paddingBlock`).
  final double? paddingBlock;

  /// Vertical padding for small size (`paddingBlockSM`).
  final double? paddingBlockSM;

  /// Vertical padding for large size (`paddingBlockLG`).
  final double? paddingBlockLG;

  /// Corner radius for middle size (`borderRadius`).
  final double? borderRadius;

  /// Corner radius for small size (`borderRadiusSM`).
  final double? borderRadiusSM;

  /// Corner radius for large size (`borderRadiusLG`).
  final double? borderRadiusLG;

  /// Font size for middle size (`fontSize`).
  final double? fontSize;

  /// Font size for small size (`fontSizeSM`).
  final double? fontSizeSM;

  /// Font size for large size (`fontSizeLG`).
  final double? fontSizeLG;

  _ResolvedInputToken _resolve(Token t) => _ResolvedInputToken(
    colorBorder: colorBorder ?? t.colorBorder,
    activeBorderColor: activeBorderColor ?? t.primary.base,
    hoverBorderColor: hoverBorderColor ?? t.primary.borderHover,
    colorBgContainer: colorBgContainer ?? t.colorBgContainer,
    colorText: colorText ?? t.colorText,
    colorTextPlaceholder: colorTextPlaceholder ?? t.colorTextTertiary,
    focusRing: focusRing,
    paddingInline: paddingInline ?? t.sizeSM,
    paddingInlineSM: paddingInlineSM ?? t.sizeXS,
    paddingInlineLG: paddingInlineLG ?? t.size,
    paddingBlock: paddingBlock ?? 4,
    paddingBlockSM: paddingBlockSM ?? 1,
    paddingBlockLG: paddingBlockLG ?? 7,
    borderRadius: borderRadius ?? t.borderRadius,
    borderRadiusSM: borderRadiusSM ?? t.borderRadiusSM,
    borderRadiusLG: borderRadiusLG ?? t.borderRadiusLG,
    fontSize: fontSize ?? t.fontSize,
    fontSizeSM: fontSizeSM ?? t.fontSizeSM,
    fontSizeLG: fontSizeLG ?? t.fontSizeLG,
  );

  /// This one with [other]'s fields laid over it, one field at a time.
  InputToken merge(InputToken other) => InputToken(
    colorBorder: other.colorBorder ?? colorBorder,
    activeBorderColor: other.activeBorderColor ?? activeBorderColor,
    hoverBorderColor: other.hoverBorderColor ?? hoverBorderColor,
    colorBgContainer: other.colorBgContainer ?? colorBgContainer,
    colorText: other.colorText ?? colorText,
    colorTextPlaceholder: other.colorTextPlaceholder ?? colorTextPlaceholder,
    focusRing: other.focusRing ?? focusRing,
    paddingInline: other.paddingInline ?? paddingInline,
    paddingInlineSM: other.paddingInlineSM ?? paddingInlineSM,
    paddingInlineLG: other.paddingInlineLG ?? paddingInlineLG,
    paddingBlock: other.paddingBlock ?? paddingBlock,
    paddingBlockSM: other.paddingBlockSM ?? paddingBlockSM,
    paddingBlockLG: other.paddingBlockLG ?? paddingBlockLG,
    borderRadius: other.borderRadius ?? borderRadius,
    borderRadiusSM: other.borderRadiusSM ?? borderRadiusSM,
    borderRadiusLG: other.borderRadiusLG ?? borderRadiusLG,
    fontSize: other.fontSize ?? fontSize,
    fontSizeSM: other.fontSizeSM ?? fontSizeSM,
    fontSizeLG: other.fontSizeLG ?? fontSizeLG,
  );
}

@immutable
class _ResolvedInputToken {
  const _ResolvedInputToken({
    required this.colorBorder,
    required this.activeBorderColor,
    required this.hoverBorderColor,
    required this.colorBgContainer,
    required this.colorText,
    required this.colorTextPlaceholder,
    required this.focusRing,
    required this.paddingInline,
    required this.paddingInlineSM,
    required this.paddingInlineLG,
    required this.paddingBlock,
    required this.paddingBlockSM,
    required this.paddingBlockLG,
    required this.borderRadius,
    required this.borderRadiusSM,
    required this.borderRadiusLG,
    required this.fontSize,
    required this.fontSizeSM,
    required this.fontSizeLG,
  });

  final Color colorBorder;
  final Color activeBorderColor;
  final Color hoverBorderColor;
  final Color colorBgContainer;
  final Color colorText;
  final Color colorTextPlaceholder;
  final Color? focusRing;
  final double paddingInline;
  final double paddingInlineSM;
  final double paddingInlineLG;
  final double paddingBlock;
  final double paddingBlockSM;
  final double paddingBlockLG;
  final double borderRadius;
  final double borderRadiusSM;
  final double borderRadiusLG;
  final double fontSize;
  final double fontSizeSM;
  final double fontSizeLG;
}

/// Defaults for every [Input] under a `ConfigProvider`.
///
/// The input's own props, not its [InputToken] numbers.
@immutable
class InputDefaults {
  /// Creates an [InputDefaults].
  const InputDefaults({this.allowClear, this.size, this.disabled});

  /// Whether inputs carry a clear button once they hold text.
  final bool? allowClear;

  /// Which control height a [Input] takes, unless it names one.
  ///
  /// Nearer than `ConfigProvider.componentSize`, so this wins where both
  /// are set: small buttons on an otherwise normal screen.
  final ControlSize? size;

  /// Whether a [Input] is disabled, unless it says otherwise.
  ///
  /// Nearer than `ConfigProvider.componentDisabled`, and beaten in turn by
  /// the widget's own word.
  final bool? disabled;

  /// This one with [other]'s fields laid over it, one field at a time.
  InputDefaults merge(InputDefaults other) => InputDefaults(
    allowClear: other.allowClear ?? allowClear,
    size: other.size ?? size,
    disabled: other.disabled ?? disabled,
  );
}

/// A single- or multi-line text field with the kit's styling: a bordered box
/// that brightens to the primary colour on focus, with optional affixes and a
/// clear button.
///
/// ```dart
/// Input(
///   placeholder: 'Username',
///   prefix: Icon(Icons.person_outline),
///   allowClear: true,
///   onChanged: (v) => setState(() => _name = v),
/// )
/// ```
///
/// Pass a [controller] to read or set the value, or leave it null and rely on
/// [onChanged] (with an optional [defaultValue] for the initial text). Use
/// [password] for a password field, [maxLines] above one for a text area,
/// [count] to show a character counter, or [search] for a search box.
class Input extends StatefulWidget {
  /// Creates an [Input].
  const Input({
    super.key,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.defaultValue,
    this.value,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.disabled,
    this.readOnly = false,
    this.allowClear,
    this.autofocus = false,
    this.prefix,
    this.suffix,
    this.suffixFlush = false,
    this.prefixFlush = false,
    this.size,
    this.status,
    this.semanticsLabel,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.textAlign = TextAlign.start,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization,
    this.autocorrect,
    this.enableSuggestions,
    this.enableIMEPersonalizedLearning,
    this.autofillHints,
    this.inputFormatters,
    this.count,
    this.search,
    this.password,
    this.token,
  });

  /// Controls the text. When null the field manages its own controller and
  /// reports changes through [onChanged].
  final TextEditingController? controller;

  /// An external focus node. When null the field owns one.
  final FocusNode? focusNode;

  /// Grey hint shown while the field is empty.
  final String? placeholder;

  /// Initial text for the field's own controller. Ignored when [controller] is
  /// supplied — set the controller's text instead.
  final String? defaultValue;

  /// The text the field is to show, for a caller that holds it.
  ///
  /// Given one the field follows it: setting it puts those words in the box,
  /// which is what a form doing `reset()` needs and what a `defaultValue`
  /// cannot do, being only a starting point. Pass [onChanged] with it, or the
  /// words will not answer to typing.
  final String? value;

  /// Called on every edit.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits (e.g. presses enter on a single-line field).
  final ValueChanged<String>? onSubmitted;

  /// Called when the field is tapped — also when it is [readOnly], which is
  /// how a field opens a picker of its own (a region, a list) without
  /// wrapping it in a gesture detector that would steal the field's own
  /// taps. Not called while [disabled].
  final VoidCallback? onTap;

  /// Greys the field out and blocks editing and focus.
  final bool? disabled;

  /// Shows the value but blocks editing. Unlike [disabled] it keeps normal
  /// colours and stays focusable and selectable.
  final bool readOnly;

  /// Shows a clear button while the field is non-empty and focused.
  final bool? allowClear;

  /// Focuses the field when it first appears.
  final bool autofocus;

  /// Widget shown inside the border, before the text.
  final Widget? prefix;

  /// Widget shown inside the border, after the text (before the clear button).
  final Widget? suffix;

  /// Renders [suffix] flush against the inner right border — no leading gap, no
  /// secondary tint, no right padding — for full-height affixes such as an
  /// [InputNumber] spinner.
  final bool suffixFlush;

  /// The leading counterpart of [suffixFlush]: renders [prefix] flush against
  /// the inner left border, for a full-height affix such as an
  /// [InputNumberMode.spinner] minus button.
  final bool prefixFlush;

  /// Which height preset to use.
  final ControlSize? size;

  /// A validation status that recolours the border. Null is the normal state.
  ///
  /// [InputStatus.error] also marks the field invalid to a screen reader, so
  /// a red border is not the only way the news arrives.
  final InputStatus? status;

  /// What a screen reader calls the field.
  ///
  /// A placeholder becomes the name where there is one, which covers a field
  /// that stands on its own. Give this where the name is written *outside*
  /// the box — a `Form` field's label, a label in a column beside it —
  /// because a reader hearing "text field" and nothing else has to guess.
  final String? semanticsLabel;

  /// Maximum lines before scrolling. 1 is a single-line field; a higher value
  /// (or null) makes a text area.
  final int? maxLines;

  /// Minimum lines for a text area.
  final int? minLines;

  /// Hard cap on the number of characters, enforced while typing. For a soft,
  /// warn-only limit use [count]'s `max` instead.
  final int? maxLength;

  /// Horizontal alignment of the text and placeholder.
  final TextAlign textAlign;

  /// The soft-keyboard layout to request. Null lets the field pick one.
  final TextInputType? keyboardType;

  /// What the keyboard's action key does — send, next, done.
  final TextInputAction? textInputAction;

  /// Which letters the keyboard offers upper-case first — a name, a title.
  /// Defaults to none.
  final TextCapitalization? textCapitalization;

  /// Whether the keyboard may correct what is typed. Defaults to yes.
  ///
  /// Turn it off for anything that is not prose: an e-mail address, a
  /// username, a code. iOS corrects `ivanov` to `Ivanov's` and means well.
  final bool? autocorrect;

  /// Whether the keyboard may suggest words above itself. Defaults to yes.
  ///
  /// Android only; the others take no notice. Off for a code or a login,
  /// where a suggestion is never what was meant.
  ///
  /// Only a keyboard of letters has a row of suggestions: the platform hands
  /// a [TextInputType.phone] or [TextInputType.number] field a keypad, which
  /// has none whatever this says. To have the phone offer the user's own
  /// number there, name it in [autofillHints] —
  /// `[AutofillHints.telephoneNumber]`.
  final bool? enableSuggestions;

  /// Whether the keyboard may learn from what is typed here. Defaults to yes.
  ///
  /// Off for a card number or a one-time code — what is typed once should
  /// not be offered back tomorrow.
  final bool? enableIMEPersonalizedLearning;

  /// What this field is for, to the platform's autofill — `[AutofillHints.email]`,
  /// `[AutofillHints.password]`. Null asks for nothing.
  ///
  /// This is what lets a password manager offer to fill a login, and what
  /// makes a keyboard put the user's own e-mail and phone above itself. A
  /// sign-in form without them works, and is a form the phone cannot help
  /// with.
  final Iterable<String>? autofillHints;

  /// Formatters applied to every edit, in order.
  final List<TextInputFormatter>? inputFormatters;

  /// Character-count display and soft-limit behaviour.
  final CountConfig? count;

  /// Turns the field into a search box with a trailing search control.
  final SearchConfig? search;

  /// Turns the field into a password field with masking and a reveal toggle.
  final PasswordConfig? password;

  /// Per-instance token overrides.
  final InputToken? token;

  @override
  State<Input> createState() => _SoftInputState();
}

/// Hands the selection gestures what they need to know about this field.
///
/// [EditableText] is built with `rendererIgnoresPointer`, so it draws the
/// text and leaves every pointer to whatever is above it. Something has to
/// pick them up, and a plain tap-to-focus is not enough: dragging across the
/// words, double-tapping one, long-pressing for the toolbar are all gestures
/// that have to reach the render object underneath. Flutter's own builder
/// does exactly that, and it is what a Material field uses.
class _SelectionDelegate
    implements TextSelectionGestureDetectorBuilderDelegate {
  _SelectionDelegate(this._state);

  final _SoftInputState _state;

  @override
  GlobalKey<EditableTextState> get editableTextKey => _state._editableKey;

  @override
  bool get forcePressEnabled => false;

  @override
  bool get selectionEnabled => _state._enabled;
}

/// The selection gestures, plus the one thing they leave to the caller.
///
/// A tap on a field that is *already* focused has to ask for the keyboard
/// again. The framework's own builder asks only where selection is turned
/// off; with selection on it sets the caret and stops, and Flutter's Material
/// field has always added this call for itself. Without it, putting the
/// keyboard away with the back button and tapping the field again did
/// nothing: the field never lost focus, so there was no focus change to open
/// an editing session, and nobody asked for one.
///
/// Harmless where the framework has since started asking too — it reduces to
/// showing an editing session that is already open.
class _SelectionGestures extends TextSelectionGestureDetectorBuilder {
  _SelectionGestures({required super.delegate, required this.onTap});

  /// The field's own [Input.onTap].
  final VoidCallback onTap;

  @override
  void onSingleTapUp(TapDragUpDetails details) {
    super.onSingleTapUp(details);
    editableText.requestKeyboard();
    onTap();
  }
}

class _SoftInputState extends State<Input> {
  /// The editable underneath, so the gestures above it can reach its render
  /// object.
  final GlobalKey<EditableTextState> _editableKey =
      GlobalKey<EditableTextState>();

  late final TextSelectionGestureDetectorBuilder _selection =
      _SelectionGestures(
        delegate: _SelectionDelegate(this),
        onTap: () {
          if (_enabled) widget.onTap?.call();
        },
      );

  /// The defaults set for this component in the subtree, if any.
  InputDefaults? get _defaults =>
      ConfigProvider.defaultsOf<InputDefaults>(context);

  /// Whether a clear button appears: this input's word, then the subtree's,
  /// then no.
  bool get _allowClear =>
      widget.allowClear ??
      ConfigProvider.defaultsOf<InputDefaults>(context)?.allowClear ??
      false;

  /// Whether this control is disabled: its own word, else the one set
  /// for the subtree, else no.
  bool get _disabled =>
      widget.disabled ??
      _defaults?.disabled ??
      ConfigProvider.componentDisabledOf(context) ??
      false;

  /// The size in force: this widget's own, else the one set for the
  /// subtree, else the standard preset.
  ControlSize get _size =>
      widget.size ??
      _defaults?.size ??
      ConfigProvider.componentSizeOf(context) ??
      SoftSize.middle;

  TextEditingController? _ownController;
  TextEditingController get _controller =>
      widget.controller ??
      (_ownController ??= TextEditingController(
        text: widget.value ?? widget.defaultValue,
      ));

  FocusNode? _ownFocusNode;
  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  bool _focused = false;
  bool _hovered = false;
  bool _obscured = true;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
    _controller.addListener(_onTextChange);
  }

  @override
  void didUpdateWidget(Input old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _ownFocusNode)?.removeListener(_onFocusChange);
      _focusNode.addListener(_onFocusChange);
    }
    if (old.controller != widget.controller) {
      (old.controller ?? _ownController)?.removeListener(_onTextChange);
      _controller.addListener(_onTextChange);
    }
    // A caller that holds the text is obeyed, but only when it says something
    // other than what is already in the box: assigning the same words back
    // while somebody is typing would move the caret to the end of them.
    final held = widget.value;
    if (held != null && held != _controller.text) {
      _controller.value = TextEditingValue(
        text: held,
        selection: TextSelection.collapsed(offset: held.length),
      );
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _controller.removeListener(_onTextChange);
    _ownController?.dispose();
    _ownFocusNode?.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (mounted) setState(() => _focused = _focusNode.hasFocus);
  }

  void _onTextChange() {
    // The placeholder, clear button and counter all depend on the current
    // text, so rebuild when any of them is in use.
    if ((widget.placeholder != null ||
            _allowClear ||
            widget.count?.show == true) &&
        mounted) {
      setState(() {});
    }
  }

  bool get _enabled => !_disabled;

  bool get _obscure => widget.password != null && _obscured;

  double _height(Token token) => _size.resolveHeight(
    small: token.controlHeightSM,
    middle: token.controlHeight,
    large: token.controlHeightLG,
  );

  double _fontSize(_ResolvedInputToken r) => _size is! SoftSize
      ? r.fontSize
      : switch (_size as SoftSize) {
          SoftSize.small => r.fontSizeSM,
          SoftSize.middle => r.fontSize,
          SoftSize.large => r.fontSizeLG,
        };

  /// Whether the soft [count] limit is currently exceeded.
  bool get _countExceeded {
    final c = widget.count;
    if (c?.max == null) return false;
    return c!.count(_controller.text) > c.max!;
  }

  /// The line round the box, in whichever of its four states it is in.
  ///
  /// The component's own tokens, not the theme's: `colorBorder`,
  /// `hoverBorderColor` and `activeBorderColor` are fields of [InputToken],
  /// and asking the theme for them instead is what left them unusable — a
  /// border colour that could be named and never took.
  ///
  /// A status is the exception: an error is not the field's own colour, it is
  /// the news, and it overrules whatever the field was dressed in.
  Color _borderColor(Token token, _ResolvedInputToken r) {
    if (!_enabled) return r.colorBorder;
    if (widget.status == InputStatus.error) {
      return _focused ? token.error.hover : token.error.base;
    }
    if (widget.status == InputStatus.warning || _countExceeded) {
      return _focused ? token.warning.hover : token.warning.base;
    }
    if (_focused) return r.activeBorderColor;
    if (_hovered) return r.hoverBorderColor;
    return r.colorBorder;
  }

  Color? _focusRing(Token token, _ResolvedInputToken r) {
    if (!_focused || !_enabled) return null;
    // A colour of its own where one was named — including a transparent one,
    // which is how a field is asked for no halo at all.
    if (r.focusRing != null) return r.focusRing;
    // A soft halo echoing the border colour. A status says what colour that
    // is; otherwise it is the field's own focused border, so a field dressed
    // in a colour of its own glows in that colour rather than in the theme's.
    final base = switch (widget.status) {
      InputStatus.error => token.error.base,
      InputStatus.warning => token.warning.base,
      _ => _countExceeded ? token.warning.base : r.activeBorderColor,
    };
    return base.withValues(alpha: 0.12);
  }

  bool get _multiline => widget.maxLines == null || widget.maxLines! > 1;

  /// A field that starts as one line and grows ([minLines] of 1): while it
  /// holds a line it looks like a plain input, so that line sits centred, not
  /// pinned to the top like a text area's.
  bool get _growsFromOne => _multiline && widget.minLines == 1;

  void _triggerSearch() => widget.search?.onSearch?.call(_controller.text);

  @override
  Widget build(BuildContext context) {
    final token = context.softToken;
    final r =
        (widget.token ??
                ConfigProvider.componentOf<InputToken>(context) ??
                const InputToken())
            ._resolve(token);
    final fontSize = _fontSize(r);
    final showClear = _allowClear && _enabled && _controller.text.isNotEmpty;
    final search = widget.search;
    final password = widget.password;
    final showReveal = password != null && password.visibilityToggle;

    final textStyle = TextStyle(
      color: _enabled ? r.colorText : token.colorTextQuaternary,
      fontSize: fontSize,
      fontFamily: token.fontFamily,
      fontFamilyFallback: token.fontFamilyFallback,
      height: _multiline ? 1.5 : 1.0,
      // Distribute the line-box leading evenly so a single line sits centred.
      leadingDistribution: TextLeadingDistribution.even,
    );

    final field = EditableText(
      key: _editableKey,
      controller: _controller,
      focusNode: _focusNode,
      readOnly: widget.readOnly || !_enabled,
      obscureText: _obscure,
      autofocus: widget.autofocus,
      style: textStyle,
      textAlign: widget.textAlign,
      strutStyle: StrutStyle.fromTextStyle(textStyle, forceStrutHeight: true),
      cursorColor: token.primary.base,
      backgroundCursorColor: token.colorTextQuaternary,
      selectionColor: token.primary.base.withValues(alpha: 0.2),
      selectionControls: _selectionControls(),
      maxLines: _obscure ? 1 : widget.maxLines,
      minLines: widget.minLines,
      keyboardType:
          widget.keyboardType ??
          (_multiline ? TextInputType.multiline : TextInputType.text),
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization ?? TextCapitalization.none,
      autocorrect: widget.autocorrect ?? true,
      enableSuggestions: widget.enableSuggestions ?? true,
      enableIMEPersonalizedLearning:
          widget.enableIMEPersonalizedLearning ?? true,
      autofillHints: widget.autofillHints,
      inputFormatters: [
        if (widget.maxLength != null)
          LengthLimitingTextInputFormatter(widget.maxLength),
        if (widget.count?.exceedFormatter != null)
          _ExceedFormatter(widget.count!),
        ...?widget.inputFormatters,
      ],
      onChanged: widget.onChanged,
      onSubmitted: (v) {
        widget.onSubmitted?.call(v);
        _triggerSearch();
      },
      cursorWidth: 1.5,
      cursorRadius: const Radius.circular(1),
      rendererIgnoresPointer: true,
      enableInteractiveSelection: _enabled,
    );

    // Written on the field's own node rather than on something above it.
    // An editable is a merge boundary — it gathers what is inside it and
    // stops there — so a name further up is a second thing standing beside an
    // unnamed box, which is exactly how a screen reader reads it out. The
    // placeholder is the name where nothing else names the field: it is what
    // a sighted reader is going by too.
    final spoken = Semantics(
      label: widget.semanticsLabel ?? widget.placeholder,
      validationResult: widget.status == InputStatus.error
          ? SemanticsValidationResult.invalid
          : SemanticsValidationResult.none,
      child: field,
    );

    // Where the placeholder sits, to match where the typed text will.
    //
    // `left` and `right` are the two the caller asked for by side and stay
    // physical; `start`, `end` and `justify` name a reading end, and follow
    // the direction. Mapping start onto the left is what kept the placeholder
    // on the wrong side of a mirrored field while the text itself moved.
    final y = _multiline && !_growsFromOne ? -1.0 : 0.0;
    final AlignmentGeometry placeholderAlign = switch (widget.textAlign) {
      TextAlign.center => AlignmentDirectional(0, y),
      TextAlign.left => Alignment(-1, y),
      TextAlign.right => Alignment(1, y),
      TextAlign.end => AlignmentDirectional(1, y),
      _ => AlignmentDirectional(-1, y),
    };

    final withPlaceholder = Stack(
      children: [
        if (widget.placeholder != null && _controller.text.isEmpty)
          Positioned.fill(
            child: Align(
              alignment: placeholderAlign,
              // Not read out: it has already named the field above, and a
              // screen reader given both says the word twice.
              child: ExcludeSemantics(
                child: IgnorePointer(
                  child: Text(
                    widget.placeholder!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: widget.textAlign,
                    style: textStyle.copyWith(color: r.colorTextPlaceholder),
                  ),
                ),
              ),
            ),
          ),
        _multiline
            ? spoken
            : Align(alignment: AlignmentDirectional.centerStart, child: spoken),
      ],
    );

    // Needed before the content row: an attached search button squares off the
    // right edge, and a flush affix must be clipped to whatever corner wins.
    final attached = search != null && search._attached;

    final content = Row(
      crossAxisAlignment: _multiline && !_growsFromOne
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        if (widget.prefix != null && widget.prefixFlush)
          // Flush affix on the leading side; clipped to the box's own corner
          // for the same reason as a flush suffix.
          ClipRRect(
            // The prefix sits at the start of the field, so it takes the
            // start corners — the right-hand ones when the field reads that
            // way.
            borderRadius: BorderRadiusDirectional.only(
              topStart: _innerRadius(token, r),
              bottomStart: _innerRadius(token, r),
            ),
            child: widget.prefix!,
          )
        else if (widget.prefix != null) ...[
          _affix(token, fontSize, widget.prefix!),
          SizedBox(width: token.sizeXS),
        ],
        Expanded(child: withPlaceholder),
        if (showClear) ...[
          SizedBox(width: token.sizeXS),
          _ClearButton(token: token, onTap: _clear),
        ],
        if (widget.count?.show == true) ...[
          SizedBox(width: token.sizeXS),
          _counter(token),
        ],
        if (showReveal) ...[
          SizedBox(width: token.sizeXS),
          _RevealButton(
            token: token,
            obscured: _obscured,
            iconBuilder:
                password.iconBuilder ??
                // ignore: deprecated_member_use_from_same_package
                password.iconRender,
            onTap: () {
              setState(() => _obscured = !_obscured);
              password.onVisibleChanged?.call(!_obscured);
            },
          ),
        ],
        // A plain (non-attached) search box shows a magnifier in the affix row.
        if (search != null && !search._attached) ...[
          SizedBox(width: token.sizeXS),
          SearchIconButton(
            token: token,
            loading: search.loading,
            icon: search.searchIcon,
            onTap: _enabled ? _triggerSearch : null,
          ),
        ],
        if (widget.suffix != null && widget.suffixFlush)
          // Flush affix: no gap or tint, and the box drops its right padding.
          // It reaches the box's own edge, so it has to be clipped to the same
          // corner — a square hover or pressed fill would otherwise spill past
          // the rounded top-right and bottom-right, outside the border.
          ClipRRect(
            // …and the suffix the end corners, unless something is attached
            // beyond it, where the two must meet square.
            borderRadius: BorderRadiusDirectional.only(
              topEnd: attached ? Radius.zero : _innerRadius(token, r),
              bottomEnd: attached ? Radius.zero : _innerRadius(token, r),
            ),
            child: widget.suffix!,
          )
        else if (widget.suffix != null) ...[
          SizedBox(width: token.sizeXS),
          _affix(token, fontSize, widget.suffix!),
        ],
      ],
    );

    final box = _box(token, r, content, flatRight: attached);

    // A two-dimensional size names a width as well. Both ways out of this
    // build have to honour it — the plain field returns early, which is what
    // an earlier attempt at this missed.
    final named = _size.explicitWidth;
    Widget sized(Widget child) =>
        named == null ? child : SizedBox(width: named, child: child);

    if (!attached) return sized(box);

    return sized(
      Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(child: box),
          _SearchButton(
            token: token,
            height: _height(token),
            fontSize: fontSize,
            loading: search.loading,
            label: search.enterButtonLabel,
            icon: search.searchIcon,
            corners: CompactSlot.radiusOf(context, _radiusVal(r)),
            onTap: _enabled ? _triggerSearch : null,
          ),
        ],
      ),
    );
  }

  double _paddingInline(_ResolvedInputToken r) => _size is! SoftSize
      ? r.paddingInline
      : switch (_size as SoftSize) {
          SoftSize.small => r.paddingInlineSM,
          SoftSize.middle => r.paddingInline,
          SoftSize.large => r.paddingInlineLG,
        };

  double _paddingBlock(_ResolvedInputToken r) => _size is! SoftSize
      ? r.paddingBlock
      : switch (_size as SoftSize) {
          SoftSize.small => r.paddingBlockSM,
          SoftSize.middle => r.paddingBlock,
          SoftSize.large => r.paddingBlockLG,
        };

  double _radiusVal(_ResolvedInputToken r) => _size is! SoftSize
      ? r.borderRadius
      : switch (_size as SoftSize) {
          SoftSize.small => r.borderRadiusSM,
          SoftSize.middle => r.borderRadius,
          SoftSize.large => r.borderRadiusLG,
        };

  /// The corner an affix sitting *inside* the border has to follow: the box's
  /// own radius less the border it sits within.
  Radius _innerRadius(Token token, _ResolvedInputToken r) => Radius.circular(
    (_radiusVal(r) - token.lineWidth).clamp(0.0, double.infinity),
  );

  Widget _box(
    Token token,
    _ResolvedInputToken r,
    Widget content, {
    bool flatRight = false,
  }) {
    // Square where a neighbour in a [Compact] meets this field.
    final corners = CompactSlot.radiusOf(context, _radiusVal(r));
    final ring = _focusRing(token, r);
    final inlinePad = _paddingInline(r);
    final blockPad = _paddingBlock(r);
    return MouseRegion(
      cursor: _enabled ? SystemMouseCursors.text : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      // The selection gestures rather than a bare tap: a field that only
      // takes focus cannot be dragged across, double-tapped for a word or
      // long-pressed for the toolbar — which is to say its text can be read
      // and never copied. The whole box, not only the words, so tapping the
      // padding beside them puts the caret at the nearest end.
      // The tap says so here rather than in the gesture detector. The
      // selection gestures stay out of the semantics tree on purpose — a
      // drag-to-select means nothing to a screen reader — but the old
      // tap-to-focus detector was also what gathered the field into one node:
      // an annotation with no container of its own takes in what is under it,
      // so the placeholder, the name and the editable are read as one thing
      // rather than as a caption standing beside an unnamed box.
      child: Semantics(
        container: true,
        // The keyboard, not only the focus: a field somebody has already
        // been typing into keeps its focus when the keyboard is put away,
        // and asking again for focus it already has changes nothing.
        onTap: _enabled ? _takeTheKeyboard : null,
        child: _selection.buildGestureDetector(
          behavior: HitTestBehavior.opaque,
          child: AnimatedContainer(
            duration: token.motionDurationMid,
            curve: token.motionEaseInOut,
            constraints: BoxConstraints(
              minHeight: _multiline ? _height(token) : 0,
            ),
            height: _multiline ? null : _height(token),
            // Start and end rather than left and right: the inset belongs to
            // the prefix's side and the suffix's side, which swap over when the
            // field reads the other way.
            padding: EdgeInsetsDirectional.fromSTEB(
              widget.prefixFlush ? 0 : inlinePad,
              _multiline ? blockPad : 0,
              widget.suffixFlush ? 0 : inlinePad,
              _multiline ? blockPad : 0,
            ),
            decoration: BoxDecoration(
              color: _enabled ? r.colorBgContainer : token.colorFillTertiary,
              // Square where an addon is joined on, rounded at the free end.
              borderRadius: BorderRadiusDirectional.only(
                topStart: corners.topStart,
                bottomStart: corners.bottomStart,
                topEnd: flatRight ? Radius.zero : corners.topEnd,
                bottomEnd: flatRight ? Radius.zero : corners.bottomEnd,
              ),
              border: Border.all(
                color: _borderColor(token, r),
                width: token.lineWidth,
              ),
              boxShadow: ring == null
                  ? null
                  : [
                      BoxShadow(
                        color: ring,
                        blurRadius: 0,
                        spreadRadius: token.focusRingWidth,
                      ),
                    ],
            ),
            child: content,
          ),
        ),
      ),
    );
  }

  Widget _counter(Token token) {
    final config = widget.count!;
    final count = config.count(_controller.text);
    if (config.formatter != null) {
      return config.formatter!(
        CountArgs(value: _controller.text, count: count, maxLength: config.max),
      );
    }
    final text = config.max == null ? '$count' : '$count / ${config.max}';
    return Text(
      text,
      style: TextStyle(
        color: _countExceeded ? token.warning.base : token.colorTextTertiary,
        fontSize: token.fontSizeSM,
        fontFamily: token.fontFamily,
        fontFamilyFallback: token.fontFamilyFallback,
        decoration: TextDecoration.none,
      ),
    );
  }

  Widget _affix(Token token, double fontSize, Widget child) {
    return IconTheme.merge(
      data: IconThemeData(color: token.colorTextTertiary, size: fontSize),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: token.colorTextTertiary),
        child: child,
      ),
    );
  }

  /// Focuses the field and asks for the keyboard, whichever of the two it
  /// still needs.
  void _takeTheKeyboard() {
    // The screen reader's tap: the same news as a finger's
    widget.onTap?.call();
    final editable = _editableKey.currentState;
    if (editable == null) {
      _focusNode.requestFocus();
      return;
    }
    editable.requestKeyboard();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged?.call('');
    _focusNode.requestFocus();
  }

  TextSelectionControls _selectionControls() {
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return cupertinoTextSelectionHandleControls;
      default:
        return materialTextSelectionHandleControls;
    }
  }
}

class _ExceedFormatter extends TextInputFormatter {
  _ExceedFormatter(this.config);

  final CountConfig config;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final max = config.max;
    final formatter = config.exceedFormatter;
    if (max == null || formatter == null) return newValue;
    if (config.count(newValue.text) <= max) return newValue;
    final clipped = formatter(newValue.text, max);
    return TextEditingValue(
      text: clipped,
      selection: TextSelection.collapsed(offset: clipped.length),
    );
  }
}

class _ClearButton extends StatelessWidget {
  const _ClearButton({required this.token, required this.onTap});

  final Token token;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: CustomPaint(
          size: Size.square(context.softToken.fontSizeLG),
          painter: ClearIconPainter(token.colorTextTertiary),
        ),
      ),
    );
  }
}

class _RevealButton extends StatelessWidget {
  const _RevealButton({
    required this.token,
    required this.obscured,
    required this.onTap,
    this.iconBuilder,
  });

  final Token token;
  final bool obscured;
  final VoidCallback onTap;
  final Widget Function(bool visible)? iconBuilder;

  @override
  Widget build(BuildContext context) {
    final custom = iconBuilder?.call(!obscured);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child:
            custom ??
            CustomPaint(
              size: const Size.square(18),
              painter: _EyePainter(token.colorTextTertiary, obscured: obscured),
            ),
      ),
    );
  }
}

class _EyePainter extends CustomPainter {
  _EyePainter(this.color, {required this.obscured});

  final Color color;
  final bool obscured;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final w = size.width;
    final h = size.height;
    // Almond outline.
    final path = Path()
      ..moveTo(w * 0.1, h * 0.5)
      ..quadraticBezierTo(w * 0.5, h * 0.15, w * 0.9, h * 0.5)
      ..quadraticBezierTo(w * 0.5, h * 0.85, w * 0.1, h * 0.5)
      ..close();
    canvas.drawPath(path, paint);
    canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.13, paint);
    if (obscured) {
      // A slash to signal "hidden".
      canvas.drawLine(
        Offset(w * 0.2, h * 0.2),
        Offset(w * 0.8, h * 0.8),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_EyePainter old) =>
      old.color != color || old.obscured != obscured;
}

/// A magnifier glyph shown inside a plain (non-attached) search box.
class SearchIconButton extends StatelessWidget {
  /// Creates a [SearchIconButton].
  const SearchIconButton({
    super.key,
    required this.token,
    required this.loading,
    required this.onTap,
    this.icon,
  });

  /// The resolved theme the button's colours are read from.
  final Token token;

  /// Whether to show a spinner in place of the glyph.
  final bool loading;

  /// Called when the button is pressed.
  final VoidCallback? onTap;

  /// Replaces the default glyph.
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final glyph = loading
        ? SizedBox(
            width: context.softToken.size,
            height: context.softToken.size,
            child: CustomPaint(
              painter: _SpinnerPainter(token.colorTextTertiary),
            ),
          )
        : icon ??
              CustomPaint(
                size: Size.square(context.softToken.fontSizeLG),
                painter: _MagnifierPainter(token.colorTextTertiary),
              );
    return MouseRegion(
      cursor: onTap == null
          ? SystemMouseCursors.basic
          : SystemMouseCursors.click,
      child: GestureDetector(onTap: onTap, child: glyph),
    );
  }
}

/// The attached primary search button on the right of a search box.
class _SearchButton extends StatefulWidget {
  const _SearchButton({
    required this.token,
    required this.height,
    required this.fontSize,
    required this.loading,
    required this.onTap,
    required this.corners,
    this.label,
    this.icon,
  });

  final Token token;
  final double height;
  final double fontSize;
  final bool loading;
  final VoidCallback? onTap;
  final Widget? label;
  final Widget? icon;

  /// The corners the whole control keeps, asked of the run it stands in.
  ///
  /// The button caps the far end, so the far end's corners are its own — and
  /// in a joined run they are square, because something else is joined on
  /// there. Left to work them out itself, the button rounded an edge another
  /// control was standing against, and the two met as two boxes.
  final BorderRadiusDirectional corners;

  @override
  State<_SearchButton> createState() => _SearchButtonState();
}

class _SearchButtonState extends State<_SearchButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final token = widget.token;
    final enabled = widget.onTap != null;
    final fill = !enabled
        ? token.colorFillTertiary
        : _hovered
        ? token.primary.hover
        : token.primary.base;
    // The ink the fill asks for, the button being solid in the brand colour.
    final fg = enabled ? inkOn(fill) : token.colorTextQuaternary;

    final glyph = widget.loading
        ? SizedBox(
            width: context.softToken.size,
            height: context.softToken.size,
            child: CustomPaint(painter: _SpinnerPainter(fg)),
          )
        : widget.icon ??
              CustomPaint(
                size: Size.square(context.softToken.fontSizeLG),
                painter: _MagnifierPainter(fg),
              );

    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      // Named where it carries only a magnifier: with words on it they name
      // it, and saying both would say it twice.
      child: Semantics(
        button: true,
        label: widget.label == null ? context.seedLocale.search : null,
        onTap: widget.onTap,
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: token.motionDurationFast,
            height: widget.height,
            padding: EdgeInsets.symmetric(horizontal: token.sizeMD),
            decoration: BoxDecoration(
              color: fill,
              // A ring of its own colour, the same width as the field's.
              //
              // It changes nothing to look at — the line is the fill's colour —
              // and it makes the two boxes the same shape: a bordered box and a
              // plain one have their edges rounded to device pixels by
              // different sums, and on a screen with more than one pixel to the
              // point they landed half a pixel apart. Joined, that shows.
              border: Border.all(color: fill, width: token.lineWidth),
              // The addon caps the far end of the field, and keeps whatever
              // corners the run leaves it there.
              borderRadius: BorderRadiusDirectional.only(
                topEnd: widget.corners.topEnd,
                bottomEnd: widget.corners.bottomEnd,
              ),
            ),
            alignment: Alignment.center,
            child: widget.label == null
                ? glyph
                : DefaultTextStyle.merge(
                    style: TextStyle(
                      color: fg,
                      fontSize: widget.fontSize,
                      fontFamily: token.fontFamily,
                      fontFamilyFallback: token.fontFamilyFallback,
                      decoration: TextDecoration.none,
                    ),
                    child: widget.label!,
                  ),
          ),
        ),
      ),
    );
  }
}

class _MagnifierPainter extends CustomPainter {
  _MagnifierPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final w = size.width;
    final h = size.height;
    final c = Offset(w * 0.42, h * 0.42);
    canvas.drawCircle(c, w * 0.28, paint);
    canvas.drawLine(
      Offset(w * 0.64, h * 0.64),
      Offset(w * 0.9, h * 0.9),
      paint,
    );
  }

  @override
  bool shouldRepaint(_MagnifierPainter old) => old.color != color;
}

class _SpinnerPainter extends CustomPainter {
  _SpinnerPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final rect = Offset.zero & size;
    canvas.drawArc(rect.deflate(1), 0, 4.2, false, paint);
  }

  @override
  bool shouldRepaint(_SpinnerPainter old) => old.color != color;
}
