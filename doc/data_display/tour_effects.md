# Tour effects

What is drawn round the spotlight of a [Tour](tour.md): effects ready to use,
and the geometry to draw your own.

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
| `TourSparkles` | Four-pointed stars twinkle round it, each time elsewhere and of another size | until `cycles` |
| `TourArrow` | A hand-drawn arrow loops its way in, then nudges | until `cycles` |
| `TourMarker` | A loop drawn round it as if with a marker | once |
| `TourFocus` | Camera brackets close on it and lock with a flash | once |
| `TourOrbit` | Little planets pass behind the target and in front | until `cycles` |
| `TourLightning` | Electric arcs crackle along the edge | until `cycles` |
| `TourRhythm` | An equaliser wrapped round it dances to a beat | until `cycles` |
| `TourVine` | A vine grows round it, with leaves and flowers | once |
| `TourStage` | Two stage lights sweep the screen and lock on it | once |
| `TourPlane` | A paper plane circles in, trailing dashes, and lands | once |
| `TourTap` | A hand shows the gesture: tap, double tap, hold, swipe | until `cycles` |
| `TourCountdown` | A ring runs out as the step's time does | with [`autoplay`](tour.md#a-tour-that-plays-itself) |
| `TourConfetti` | Confetti bursts from behind it and falls | once, and is gone |
| `TourLiquid` | The edge is a liquid: drops of all sizes break off, fly in an arc and sink back | until `cycles` |
| `TourPortal` | Particles are drawn into it along a spiral | until `cycles` |
| `TourFireflies` | Fireflies gather, settle on the edge and glimmer | until `cycles` |
| `TourComic` | A comic-book burst, with a word if you like | once |
| `TourSnow` | Snow falls past it and settles on top | until `cycles` |
| `TourNewYear` | A string of lights, a red hat and fireworks | until `cycles` |
| `TourPixel` | Pixels put its outline together | once |
| `TourCat` | A cat looks out from behind it and pats the edge | until `cycles` |

## Properties

Every effect takes a `color` — the accent unless named — and a `duration`, but
for three: `TourConfetti` and `TourNewYear` take a list of `colors`, and `TourCountdown` keeps the
tour's own time. Three have a colour of their own where none is named: the
fireflies are a warm yellow, the snow is white and the cat is ginger. The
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
| `TourTap` | `gesture` | `TourGesture.tap` | `tap`, `doubleTap`, `hold`, `swipeUp`, `swipeDown`, `swipeLeft`, `swipeRight` |
| | `size` | `44` | The height of the hand |
| `TourCountdown` | `strokeWidth` | `4` | Thickness of the ring |
| `TourConfetti` | `colors` | `null` | The colours of the pieces; null is a festive set |
| | `count` | `70` | How many pieces fly |
| `TourLiquid` | `amplitude` | `8` | How far the edge sways |
| | `drops` | `4` | How many drops leave it in one `duration` |
| `TourPortal` | `count` | `80` | How many particles are on their way |
| | `spread` | `90` | How far out they come from |
| `TourFireflies` | `count` | `14` | How many there are |
| | `size` | `2.6` | The radius of one, without its glow |
| `TourComic` | `word` | `null` | What is shouted beside the burst |
| `TourSnow` | `count` | `44` | How many flakes are in the air |
| | `depth` | `9` | How deep it settles |
| `TourNewYear` | `colors` | `null` | The colours of the lights and fireworks; null is a festive set |
| | `hat` | `true` | Whether the target wears a hat |
| | `fireworks` | `3` | How many go up in one `duration`; none leaves the sky alone |
| `TourPixel` | `size` | `6` | The side of a pixel |
| `TourCat` | `size` | `46` | The width of the cat |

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

The word of a `TourComic` is a picture and is not read out. Translate it like
any other text, and say the same thing in the step.

## An effect of your own

The builder's widget is laid out at the size of the hole and may paint outside
it. It takes no taps and is not read out. `TourSpotlight` says where the hole is
(`rect`, in the overlay's coordinates), its `shape`, whether it is still
`travelling`, the `panelSide`, and how far through its `autoplay` the step is; `outline(inflate: 8)` is its edge as a path,
ready for a painter:

```dart
spotlightBuilder: (context, spotlight) => CustomPaint(
  painter: DashedOutline(spotlight.outline(inflate: 8)),
)
```

`TourSpotlight.of(context)` finds the same thing from a widget further down. A
step that should have no effect where the tour has one returns
`const SizedBox.shrink()`.
