# Tour effects

What is drawn round the spotlight of a [Tour](tour.md): twelve effects ready
to use, and the geometry to draw your own.

```dart
TourStep(
  target: _add,
  title: const Text('New here'),
  shape: const CircleBorder(),
  spotlightBuilder: (context, spotlight) => const TourPulse(),
)
```

| Effect | What it does | Moves |
| --- | --- | --- |
| `TourPulse` | Waves leave the edge and fade | until `cycles` |
| `TourBeam` | A streak of light runs round the edge | until `cycles` |
| `TourSparkles` | Four-pointed stars twinkle round it | until `cycles` |
| `TourArrow` | A hand-drawn arrow loops its way in, then nudges | until `cycles` |
| `TourMarker` | A loop drawn round it as if with a marker | once |
| `TourFocus` | Camera brackets close on it and lock with a flash | once |
| `TourOrbit` | Little planets pass behind the target and in front | until `cycles` |
| `TourLightning` | Electric arcs crackle along the edge | until `cycles` |
| `TourRhythm` | An equaliser wrapped round it dances to a beat | until `cycles` |
| `TourVine` | A vine grows round it, with leaves and flowers | once |
| `TourStage` | Two stage lights sweep the screen and lock on it | once |
| `TourPlane` | A paper plane circles in, trailing dashes, and lands | once |

## Properties

Every effect takes a `color` — the accent unless named — and a `duration`. The
endless ones take `cycles`, the number of times to play before coming to rest.

| Effect | Property | Default | Description |
| --- | --- | --- | --- |
| `TourPulse` | `waves` | `3` | How many waves are on their way at once |
| | `spread` | `32` | How far a wave gets |
| `TourBeam` | `strokeWidth` | `3` | Thickness at the head of the streak |
| | `length` | `0.35` | The share of the outline it covers |
| `TourSparkles` | `count` | `9` | How many stars |
| | `size` | `11` | The radius of the largest |
| `TourArrow` | `strokeWidth` | `3.5` | Thickness of the line |
| | `from` | `null` | The side it comes from; null finds one with room, away from the panel |
| `TourMarker` | `strokeWidth` | `3.5` | Thickness of the marker |
| `TourFocus` | `strokeWidth` | `3` | Thickness of the brackets |
| | `distance` | `44` | How far out they start |
| `TourOrbit` | `count` | `3` | How many planets, each on its own orbit |
| | `size` | `5` | The radius of a planet |
| `TourLightning` | `bolts` | `3` | How many arcs strike in one `duration` |
| | `strokeWidth` | `2` | Thickness of an arc |
| `TourRhythm` | `height` | `18` | How tall a bar gets |
| | `strokeWidth` | `3` | Thickness of a bar; the gaps follow it |
| `TourVine` | `strokeWidth` | `2.5` | Thickness of the stem |
| | `size` | `12` | The length of a leaf |
| `TourStage` | `intensity` | `0.5` | Strength of the light at the lamp, from 0 to 1 |
| `TourPlane` | `size` | `14` | Half the length of the plane |
| | `strokeWidth` | `2` | Thickness of the trail |

## Playing and resting

An effect waits for the spotlight to arrive and plays again when its step is
come back to. A frame of it repaints one layer and rebuilds no widget. An
endless effect does ask for frames for as long as its step is up; `cycles: 3`
plays it three times and lets the tour go idle. In a widget test, that is also
what lets `pumpAndSettle` return. With "reduce motion" on in the system all of
them are drawn at rest.

`TourLightning` swells and fades rather than blinks, and its defaults keep under
three strikes a second, the limit WCAG sets for flashes. More `bolts` or a
shorter `duration` can take it over that.

## An effect of your own

The builder's widget is laid out at the size of the hole and may paint outside
it. It takes no taps and is not read out. `TourSpotlight` says where the hole is
(`rect`, in the overlay's coordinates), its `shape`, whether it is still
`travelling`, and the `panelSide`; `outline(inflate: 8)` is its edge as a path,
ready for a painter:

```dart
spotlightBuilder: (context, spotlight) => CustomPaint(
  painter: DashedOutline(spotlight.outline(inflate: 8)),
)
```

`TourSpotlight.of(context)` finds the same thing from a widget further down. A
step that should have no effect where the tour has one returns
`const SizedBox.shrink()`.
