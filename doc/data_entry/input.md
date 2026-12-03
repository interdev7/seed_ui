# Input

A single- or multi-line text field: a bordered box that brightens to the
primary colour on focus, with optional affixes, a clear button and validation
statuses.

```dart
Input(
  placeholder: 'Username',
  prefix: Icon(Icons.person_outline),
  allowClear: true,
  onChanged: (value) => setState(() => _name = value),
)
```

## Value: controlled or not

Like a Flutter `TextField`, `Input` works either way:

- **Uncontrolled** — omit `controller` and read edits through `onChanged`. The
  field owns its own controller.
- **Controlled** — pass a `controller` to read the current text or set it
  programmatically.

```dart
final controller = TextEditingController();
// ...
Input(controller: controller);
controller.text = 'preset';          // set
final value = controller.text;       // read
```

For an uncontrolled field with initial text, pass `defaultValue` (it seeds the
field's own controller and is ignored when a `controller` is supplied):

```dart
Input(defaultValue: 'Hello, seed!')
```

Pass a `focusNode` to control focus externally, or leave it null and the field
manages its own.

## States

| Property | Effect |
| --- | --- |
| `disabled` | Greys out; blocks editing and focus |
| `readOnly` | Shows the value, blocks editing, but stays focusable and selectable |
| `status` | `InputStatus.error` / `.warning` recolour the border |

```dart
Input(status: InputStatus.error, controller: emailController)
```

The border follows interaction: grey at rest, primary on hover, brighter with a
soft focus ring when focused — recoloured to the status when one is set.

## Sizes

`size` takes either a preset or a measurement of your own.

The presets are `small` (24px), `middle` (32px, default) and `large` (40px),
from the control height tokens. Large also bumps the font size.

```dart
Input(size: SoftSize.large, placeholder: 'Large')
Input(size: ControlSize.height(36), placeholder: '36 tall')
```

A preset carries a type size with it; a bare measurement names only itself, so
the standard type, padding and radius stand. The text stays centred at any
height — the box holds the height up, the padding only adds air inside it —
so a measurement past either end of the preset scale is safe.

`ControlSize.box(200, 36)` names the width too, so it needs no `SizedBox`
around it. `height()` names only a height — a field given one goes on filling
the width it is offered, since a text input has nothing to measure itself
against. `ControlSize.width(200)` is the other half of that pair: it names the
width and leaves the height to the preset scale.

## Affixes

`prefix` and `suffix` sit inside the border, tinted as secondary content:

```dart
Input(
  prefix: Icon(Icons.search),
  suffix: Text('.com'),
  placeholder: 'Domain',
)
```

## Clear button

`allowClear: true` shows a clear button while the field is focused and
non-empty; tapping it empties the field and fires `onChanged('')`.

```dart
Input(allowClear: true, placeholder: 'Search')
```

## Password

Pass a `PasswordConfig` to mask the text and, by default, add a reveal toggle:

```dart
Input(placeholder: 'Password', password: PasswordConfig())
```

| `PasswordConfig` field | Type | Default | Description |
| --- | --- | --- | --- |
| `visibilityToggle` | `bool` | `true` | Whether the reveal toggle is shown |
| `iconBuilder` | `Widget Function(bool visible)?` | `null` | Custom toggle glyph; `visible` is whether the text is revealed |
| `onVisibleChanged` | `ValueChanged<bool>?` | `null` | Called when visibility toggles; receives the new `visible` state |

## Character count

A `CountConfig` shows a counter beside the field. Its `max` is a **soft** limit:
exceeding it marks the field with a warning but does **not** truncate — unlike
`maxLength`, which hard-caps while typing.

```dart
// Warn (but keep the text) past 10 characters.
Input(defaultValue: 'Hello, seed!', count: CountConfig(show: true, max: 10))
```

`strategy` customises how characters are counted — the default counts UTF-16
code units, so pass a grapheme counter to make an emoji count as one:

```dart
Input(
  defaultValue: '🔥🔥🔥',
  count: CountConfig(show: true, strategy: (t) => t.characters.length),
)
```

`exceedFormatter` clips the value when it passes `max` (without it the field is
only warned, never cut):

```dart
Input(
  defaultValue: '🔥 seed',
  count: CountConfig(
    show: true,
    max: 6,
    strategy: (t) => t.characters.length,
    exceedFormatter: (t, max) => t.characters.take(max).toString(),
  ),
)
```

| `CountConfig` field | Type | Default | Description |
| --- | --- | --- | --- |
| `show` | `bool` | `false` | Render the counter beside the field |
| `max` | `int?` | `null` | Soft limit; warns but does not truncate |
| `strategy` | `int Function(String)?` | UTF-16 length | Custom counting |
| `formatter` | `Widget Function(CountArgs)?` | `null` | Custom counter widget |
| `exceedFormatter` | `String Function(String, int)?` | `null` | Clip logic past `max` |

## Search

A `SearchConfig` turns the field into a search box that reports the value
through `onSearch` (fired on click or when the user presses Enter):

```dart
Input(
  placeholder: 'Search',
  search: SearchConfig(
    enterButton: true,
    onSearch: (value) => runSearch(value),
  ),
)
```

`enterButton: false` (the default) shows a plain magnifier inside the field;
`true` attaches a primary search button; `enterButtonLabel` gives that button a
custom label. Set `loading: true` to show a spinner while a search runs, and
`searchIcon` to replace the magnifier glyph.

| `SearchConfig` field | Type | Default | Description |
| --- | --- | --- | --- |
| `enterButton` | `bool` | `false` | `true` attaches a primary search button |
| `enterButtonLabel` | `Widget?` | `null` | Custom label for the attached button |
| `loading` | `bool` | `false` | Show a spinner on the search control |
| `onSearch` | `ValueChanged<String>?` | `null` | Called on click or Enter |
| `searchIcon` | `Widget?` | `null` | Replaces the magnifier glyph |

## Text area

A `maxLines` above 1 (or null for unbounded) turns the field into a text area,
growing up to `maxLines` before scrolling. Use `minLines` for a taller start:

```dart
Input(maxLines: 6, minLines: 3, placeholder: 'Notes')
```

## Constraints and formatting

| Property | Description |
| --- | --- |
| `maxLength` | Caps the number of characters |
| `keyboardType` | The soft-keyboard type |
| `textInputAction` | The action key (done, next, …) |
| `inputFormatters` | Standard Flutter `TextInputFormatter`s |
| `onSubmitted` | Called on submit |
| `onTap` | Called on a tap — read-only fields too (open a picker of your own); not while disabled |

```dart
Input(
  keyboardType: TextInputType.number,
  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
  maxLength: 6,
  placeholder: 'Code',
)
```

## What the keyboard is told

A field left alone is treated as prose: corrected, suggested, remembered. Most
fields are not prose, and five properties say so:

| Property | Default | Turn it off / set it for |
| --- | --- | --- |
| `autocorrect` | `true` | an e-mail, a username, a code — iOS corrects `ivanov` to `Ivanov's` |
| `enableSuggestions` | `true` | a login, a code — Android only |
| `enableIMEPersonalizedLearning` | `true` | a card number, a one-time code — typed once, not offered back tomorrow |
| `textCapitalization` | `none` | a name (`words`), a sentence (`sentences`) |
| `autofillHints` | none | `[AutofillHints.email]`, `[AutofillHints.password]` — what lets a password manager fill a login |

```dart
Input(
  placeholder: 'E-mail',
  keyboardType: TextInputType.emailAddress,
  autocorrect: false,
  autofillHints: const [AutofillHints.email],
)
```

`autofillHints` is the one worth never forgetting on a sign-in form: without
it the form works, and is one the phone cannot help with. `FormItem.text`
takes all five, so a form's fields can say the same. An `InputNumber` asks for
no corrections and no suggestions on its own — a number is never what a
keyboard has a better idea about.

## Notes

The field is built on Flutter's `EditableText` with platform-appropriate
selection handles (Cupertino on Apple, Material elsewhere), so selection,
autofill and the system keyboard behave natively in both Material and Cupertino
apps.

## Other properties

- `autofocus` — focuses the field as soon as it appears.
- `textAlign` — horizontal alignment of the text and placeholder.
- `suffixFlush` — renders `suffix` flush against the inner right border (no
  gap, tint or padding), for full-height affixes such as an `InputNumber`
  stepper or an attached button. Such an affix is clipped to the box's own
  corner, so a hover or pressed fill cannot spill past the rounding.
- `prefixFlush` — the leading counterpart, for a full-height affix at the
  other end: the minus button of an `InputNumberMode.spinner` is one.

## Selecting the text

The text is selected the way text is selected anywhere: drag across it,
double-tap a word, triple-tap the line, long-press for the toolbar, or hold
shift and walk with the arrows. Copy and paste work from the keyboard and from
the toolbar.

A password reveals with the eye and is then an ordinary field — selectable and
copyable. While it is hidden it is not: there is nothing readable to copy, and
a toolbar over dots would only offer to paste them somewhere.

## What a screen reader hears

The field says it is a text field and reads back what is in it; the rest it has
to be told.

`semanticsLabel` is what it is called. A `placeholder` names a field that stands
on its own, which is why one is enough for a search box — but a label written
*outside* the box is not part of the box, and a reader hearing "text field" and
nothing else has to guess which one it is. Give the name here where the label
lives elsewhere; a `Form` field does it for you.

`status: InputStatus.error` also marks the field **invalid**, so a red border is
not the only way the news arrives. A warning is not an error and is not marked:
the form still submits on one.

## Renamed

`PasswordConfig.iconBuilder` was `iconRender` before 0.29.0; the old name still
works and goes in 1.0.0.

## Design tokens

`InputToken` overrides this component's own tokens. Every field is an override; an
unset one falls back to the value derived from the global theme.

```dart
Input(
  // …
  token: const InputToken(),
);

// …or for every Input in a subtree:
ConfigProvider(
  theme: ThemeData(
    components: const ComponentsConfig(input: InputToken()),
  ),
  child: MaterialApp(...),
);
```

A per-instance `token` wins over the `ConfigProvider` one.

| Field | What it draws |
| --- | --- |
| `colorBorder` | The line round the box at rest |
| `hoverBorderColor` | …under the pointer |
| `activeBorderColor` | …while the field has focus |
| `focusRing` | The halo that appears with focus. Unset it echoes `activeBorderColor` at twelve per cent; name a transparent colour and there is no halo |
| `colorBgContainer` | The fill |
| `colorText` | The words typed into it |
| `colorTextPlaceholder` | The placeholder's grey |
| `paddingInline`, `paddingInlineSM`, `paddingInlineLG` | The inset either side of the words, per preset |
| `paddingBlock`, `paddingBlockSM`, `paddingBlockLG` | Above and below — a text area only |
| `borderRadius`, `borderRadiusSM`, `borderRadiusLG` | The corners, per preset |
| `fontSize`, `fontSizeSM`, `fontSizeLG` | The type, per preset |

A status colour is not the field's own: `InputStatus.error` and a count past
its soft maximum recolour the border whatever it was dressed in, because that
is the news rather than the design.

### A field with no chrome

Four fields, not one: a transparent border still leaves the halo that appears
on focus.

```dart
const clear = Color(0x00000000);

Input(
  placeholder: 'Search',
  token: const InputToken(
    colorBorder: clear,
    hoverBorderColor: clear,
    activeBorderColor: clear,
    focusRing: clear,
  ),
)
```
