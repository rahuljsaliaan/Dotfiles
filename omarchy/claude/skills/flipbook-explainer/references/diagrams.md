# Drawing the diagrams

The diagrams carry the page. They are inline SVG, drawn by hand with the theme's classes, so they follow
the theme and stay crisp at any size. The look is ByteByteGo's:

- bright solid boxes with white text and an icon
- tinted cards for the things being moved around
- arrows with a numbered circle on each, so the reader can follow 1 → 2 → 3
- dashed lines that march, and dots ("packets") that travel along them, so the eye sees direction
- one colour language across every picture

## Contents

1. Canvas
2. Text classes
3. Colour: solid vs tinted, and the colour language
4. Building blocks
5. Arrows, numbers and moving packets
6. Stepping: data-k and data-on
7. Other motion
8. Layout habits
9. Accessibility

## 1. Canvas

- **Main diagrams.** `viewBox="0 0 960 H"`, with H between 220 and 440. In the book the SVG fills the
  height left on the page and keeps its aspect ratio, so a wide, short picture fits better than a tall
  one. Beside the beats the picture gets about 830 px of width on a 1180 px page.
- **Mini diagrams**, in before/after pairs: `class="dia mini" viewBox="0 0 400 200"` (up to 230 high).
- **Roadmap strip:** `viewBox="0 0 1000 110"` in a `panel natural`.
- Leave about 20 px of margin inside the viewBox. Don't draw text past the edges.

## 2. Text classes (on `<text>`)

| Class | Use |
| --- | --- |
| `t` | 15 px bold heading text, in ink |
| `tb` | 13.5 px semi-bold label, in ink |
| `tc` | 13 px label inside a tinted card |
| `tx` | 10.5 px small label inside a thin bar |
| `ts` | 12.5 px muted secondary line |
| `tm` | 11 px mono caps caption ("THE CONTEXT", "STEP 0") |
| `lim` | 11 px mono caps in red (LIMIT, CUT, LOST, REFUSED) |
| `tw` / `twx` / `tws` | white title (15 px), white label (13 px) and white sub-line, on solid fills |
| `td` / `tds` | dark title and sub-line, on yellow fills only |
| `pw` / `pd` | 10 px mono caps on a pill: white, or dark on yellow |
| `nt` | the number inside a numbered circle |

Centre text with `text-anchor="middle"` on the box's centre x. Put the baseline about 5 px below the
visual centre. At 13 px, a character is about 7.5 px wide; size boxes so their labels fit with room to
spare.

## 3. Colour: solid vs tinted, and the colour language

- **Solid `f-blue` … `f-navy`** is for actors and stages: the user, the app, the model, a service. Give it
  `rx="18"`, a white icon (`class="ic-w"`) and white text. Yellow takes `ic-d` and `td` instead.
- **Tinted `k-blue` … `k-slate`** is for things: messages, results, records, settings. It has a coloured
  border and a light fill, and its text is `tc`, `tb` or `tx` in ink. Use `rx="8"` to `rx="10"`.
- `k-card` is a plain surface card. `k-gone` is a dashed ghost for something missing or thrown away.
  `soft` fades a part to 55%.
- **Pick the colour language once per book, and show it in the legend on the words page.** Then never
  reuse a colour for something else. A good default:

| Colour | Means |
| --- | --- |
| blue | the user and their input |
| orange | the model or the main actor's output |
| teal | tools, results, external data |
| purple | your system (the engine or app) |
| green | done, kept, a summary, the good path |
| pink | the user's decisions |
| red | failure, a limit, loss |
| slate | instructions, fixed parts, background |
| yellow | a warning, or a light-touch action |

## 4. Building blocks

```svg
<!-- actor: solid box, icon, title, sub-line -->
<rect x="170" y="100" width="170" height="100" rx="18" class="f-purple"/>
<use href="#i-app" x="241" y="110" width="28" height="28" class="ic-w"/>
<text x="255" y="162" class="tw" text-anchor="middle">The engine</text>
<text x="255" y="182" class="tws" text-anchor="middle">builds the context</text>

<!-- actor as a circle -->
<circle cx="80" cy="150" r="42" class="f-blue"/><use href="#i-user" x="58" y="128" width="44" height="44" class="ic-w"/>

<!-- a group frame with a caption: a dashed box that holds tinted cards -->
<text x="500" y="44" class="tm" text-anchor="middle">THE CONTEXT</text>
<rect x="378" y="52" width="244" height="212" rx="14" class="frame"/>
<rect x="390" y="62" width="220" height="42" rx="10" class="k-slate"/>
<use href="#i-doc" x="402" y="73" width="20" height="20" class="ic-s"/>
<text x="432" y="88" class="tc">Instructions</text>

<!-- a limit line with its label -->
<path d="M292,86 H568" class="limit"/><text x="288" y="90" class="lim" text-anchor="end">LIMIT</text>

<!-- thrown away -->
<path class="cross" d="M30,92 L170,146 M170,92 L30,146"/><text x="100" y="212" class="lim" text-anchor="middle">THROWN AWAY</text>

<!-- a pill label on a solid strip -->
<rect x="360" y="6" width="240" height="24" rx="12" class="f-red"/><text x="480" y="22" class="pw" text-anchor="middle">SET BY ARGUMENTS</text>
```

Icon colours inside tinted cards: `ic-b`, `ic-o`, `ic-g`, `ic-t`, `ic-p`, `ic-r`, `ic-k` and `ic-s` match
the card. Use `ic-w` on solid fills.

## 5. Arrows, numbers and moving packets

An arrow is three things that share one path: the dashed line, a numbered circle near its middle, and
a packet travelling along it. Colour letters: `b` blue, `o` orange, `g` green, `t` teal, `p` purple,
`r` red, `k` pink. Leave the letter off for grey.

```svg
<g data-k="a1">
  <path class="flow b" d="M124,150 H164" marker-end="url(#ah-b)"/>
  <circle cx="144" cy="124" r="12" class="nb"/><text x="144" y="128.5" class="nt" text-anchor="middle">1</text>
  <circle r="6" class="pkt"><animateMotion dur="1.1s" repeatCount="indefinite" path="M124,150 H164"/></circle>
</g>
```

- Use the same `d` for the path and for `animateMotion`'s `path`. Curves: `C` beziers
  (`M298,350 C252,350 250,126 214,124`).
- Packet colour: `pkt` is blue; `pkt o`, `pkt g` … give the other colours.
- Numbered circles follow the order of the story. The beats tell the same numbers in words.
- For an arrow with no meaning of its own, use a plain `wire` path with `marker-end="url(#ah)"` (static
  and grey).
- A return loop, where the next call takes everything again, is a grey `flow` going down, along the
  bottom and back up, with a `tm` caption.

## 6. Stepping: data-k and data-on

- Wrap each meaningful part in `<g data-k="key">`. A part may carry several keys:
  `data-k="g40 g65"`.
- Each beat `<li data-on="k1 k2 …">` lights exactly those keys. Everything with a `data-k` that isn't
  listed dims to 10%. Parts without `data-k` (frames, captions, the limit line) never dim.
- Beats can build up, by listing the earlier keys again, or move the spotlight, by listing only the new
  ones. Pick whichever tells the story better.
- Alternatives, such as different readings of one gauge, take `class="x" data-rest="hide"`, one per
  beat. They are hidden until lit. Exactly one alternative should drop `data-rest`; it is the one shown
  on the overview.
- `build.py` fails a beat that names a key no part has.

## 7. Other motion

- **A bar that fills:** `<animate attributeName="height" values="4;150;150;4" keyTimes="0;0.75;0.92;1" dur="6s" repeatCount="indefinite"/>`,
  paired with an `<animate attributeName="y" …>` that runs the opposite way, so the bar grows upward.
- **A line drawing itself:** `<polyline … pathLength="1" class="drawline"/>`, for a chart over time.
- **A needle:** `<line … class="needle"/>` from the dial's centre.
- **Marching dashes:** `flow` only. Keep static structure static (`wire`, `frame`).
- **Reduced motion** is handled by the theme and the runtime: animations stop and scenes don't autoplay.

## 8. Layout habits

- Read left to right: input on the left, the system in the middle, the external party on the right.
  Loops return along the bottom.
- One focal actor per picture, drawn large (about 150–180 × 90–100). Supporting cards are smaller.
- Align to a grid of 4–8 px, and keep the gaps between cards equal.
- Put numbers on arrows, not on boxes. Put captions (`tm`) above groups, and side notes (`ts`) under
  actors.
- Show quantities as bars with their values (`10K`, `29K` …) and draw the limit as a dashed red line.
  For a failure, the last bar turns red and is labelled.
- Before/after minis use the same picture twice with one thing changed, so the eye spots the difference.
- If a picture needs more than about 8 beats or 12 labelled parts, split it across two pages.

## 9. Accessibility

- Every diagram: `role="img"` plus `aria-labelledby` pointing at a `<title id>` that says in one
  sentence what the picture shows. Minis use `aria-label` instead.
- Text in diagrams is real `<text>`, never paths, so it can be found, copied and read aloud.
- Contrast is handled by the tokens. Keep white text on solid fills, ink text on tints, and dark text on
  yellow.
