# Components

Every block a page is built from, with markup ready to copy. The class names are defined in
`assets/flipbook.css`; draw diagrams as `references/diagrams.md` says.

## Contents

1. How content becomes pages
2. Hero (the start page)
3. Part cover
4. Section (one page)
5. Words page: glossary and colour legend
6. Stepping scene (diagram plus beats)
7. Static diagram panel
8. Piece page: before/after pair
9. Answer and analogy cards
10. Compare cards
11. Tables: score with dots, plain table with tags
12. Rules matrix
13. Owners and chips
14. Phases and the roadmap line (plan)
15. Decisions (plan)
16. Checks ("how we'll know")
17. Group note tags
18. Race lanes (optional, needs its own CSS and JS)
19. Icons

## 1. How content becomes pages

`content.html` is a flat list of these, in reading order:

```
<header class="hero">…</header>                 → page 1, "Start"
<div class="part">…<h2>Part title</h2></div>     → a chapter cover, with a button list of its pages
<section id="some-id">…</section>                → a page
  <div class="panel" data-pg>…</div>             →   …and this child gets a page of its own, after it
  <div class="panel piece">…</div>               →   …so does every .piece
<footer>…</footer>                               → joins the last page
```

- A page's title, used in the Contents menu, the cover lists and the bottom bar, is its first `h2` or
  `h3`.
- A page's hash is its section id (`#pieces-3` for the third page from `#pieces`).
- Never use the id `settings`.
- Chapter colours cycle in this order: slate (start), blue, orange, green, purple, pink, teal.

## 2. Hero (the start page)

```html
<header class="hero">
  <div class="eyebrow">Explainer · <subject area> · 1 Dec 2026</div>   <!-- plan: "Plan for review · …" -->
  <h1>Title In Plain Words</h1>
  <p class="lead">Two or three sentences: what this is, who it's for, and what each part covers.</p>
  <div class="tiles" aria-label="The main parts">
    <div class="tl"><span class="ico" style="background:var(--blue)"><svg viewBox="0 0 24 24"><use href="#i-gauge"/></svg></span><span>Gauge<small>1 · reads</small></span></div>
    <div class="tl"><span class="ico yel" style="background:var(--yellow)"><svg viewBox="0 0 24 24"><use href="#i-eraser"/></svg></span><span>Clear<small>3</small></span></div>
    <!-- one tile per main part, 4–8 of them -->
  </div>
  <nav class="toc" aria-label="Sections">
    <span><b>Part 1</b><a href="#words">Words</a><a href="#trip">The trip</a></span>
    <span><b>Part 2</b><a href="#cache">Cache</a></span>
  </nav>
  <div class="book-only" style="gap:12px;align-items:center;flex-wrap:wrap">
    <button type="button" class="book-start" style="background:var(--blue);color:#fff;border-color:var(--blue)">Start reading ›</button>
    <span class="note">Flip with the arrow keys, the buttons at the bottom, or a swipe. Contents is at the top right.</span>
  </div>
</header>
```

A yellow icon tile takes `class="ico yel"`, so its icon is drawn dark.

## 3. Part cover

```html
<div class="part"><div class="eyebrow">Part 1 of 3</div><h2>How it works today, from zero</h2></div>
```

The runtime adds the list of the part's pages under it.

## 4. Section (one page)

```html
<section id="trip">
  <div class="sec-head">
    <div class="eyebrow">1.2</div>                               <!-- numbering: part.page; may add " · Start here" -->
    <h2>A claim, not a topic: "The model remembers nothing, so it gets everything, every time"</h2>
    <p class="lead">One or two sentences of setup, at most.</p> <!-- optional -->
  </div>
  <!-- one main block: a scene, a panel, a pair, cards… -->
</section>
```

## 5. Words page: glossary and colour legend

```html
<div class="gloss">
  <div><span class="ico" style="background:var(--blue)"><svg viewBox="0 0 24 24"><use href="#i-loop"/></svg></span><b>Run</b><span>Everything from your message to the final reply.</span></div>
  <!-- 4–8 words; one line each; the icon and colour it will wear in every picture -->
</div>
<div class="legend-chips" aria-label="Colours used in every picture">
  <span><i style="background:var(--blue-t);border-color:var(--blue)"></i>Your message</span>
  <span><i style="background:var(--teal-t);border-color:var(--teal)"></i>A tool's result</span>
  <span><i style="background:var(--red-t);border-color:var(--red)"></i>A failure</span>
  <span><i class="lim-i"></i>The limit</span>
</div>
```

## 6. Stepping scene (diagram plus beats)

The workhorse. The diagram's groups carry `data-k` keys, and each beat lights the keys in its `data-on`.
Everything else dims. On a wide screen the beats sit to the right of the diagram; on a phone, under it,
one at a time.

```html
<figure class="panel scene" style="margin:0">
  <div class="dia-wrap">
    <svg class="dia" viewBox="0 0 960 330" role="img" aria-labelledby="trip-title">
      <title id="trip-title">One sentence saying what the whole picture shows</title>
      <g data-k="you">…</g>
      <g data-k="a1">…arrow 1…</g>
      <g data-k="server">…</g>
    </svg>
  </div>
  <div class="ctl"><button type="button" class="ctl-prev" aria-label="Previous step">‹ Back</button><button type="button" class="ctl-play" aria-pressed="true">Pause</button><button type="button" class="ctl-next" aria-label="Next step">Next ›</button><span class="ctl-pos"></span></div>
  <ol class="beats">
    <li data-on="you a1">You type the address. The browser takes it from there.</li>
    <li data-on="a1 server">It asks the server for the page.</li>
    <!-- 3–6 beats; each one sentence or two; keys light cumulatively only if you list them -->
  </ol>
</figure>
```

- **Alternatives.** Use `class="x" data-rest="hide"` for parts that show only when lit, such as several
  needle positions or highlight boxes, one per beat. A part with `class="x"` but no `data-rest` is the
  one shown when no beat is selected.
- **Autoplay.** The scene plays itself while it is on screen: 2.4 s on the overview, 3.8 s per beat.
  Clicking a beat or Back/Next stops the autoplay.

## 7. Static diagram panel

```html
<div class="panel">
  <div class="dia-wrap"><svg class="dia" viewBox="0 0 960 230" role="img" aria-labelledby="x-title"><title id="x-title">…</title>…</svg></div>
</div>
```

In the book the diagram stretches to the height that is left. Add `natural` (`class="panel natural"`) for
a short strip, such as the roadmap line, that should keep its own height.

## 8. Piece page: before/after pair

Use it for one part per page. In plan mode, show "Today" next to "With the plan". In explain mode, use
"Without it" and "With it", or "Before" and "After".

```html
<div class="panel piece">
  <div class="piece-head"><span class="ico" style="background:var(--teal)"><svg viewBox="0 0 24 24"><use href="#i-filter"/></svg></span>
    <div><small>Piece 2 · protects</small><h3>Gate: big results are set aside, not cut</h3></div></div>
  <div class="pair">
    <div class="side today"><span class="pill">Today</span>          <!-- or: side before / side neutral -->
      <svg class="dia mini" viewBox="0 0 400 200" role="img" aria-label="…">…</svg>
      <p>One or two sentences on what happens now.</p></div>
    <div class="side plan"><span class="pill">With the plan</span>   <!-- or: side after -->
      <svg class="dia mini" viewBox="0 0 400 200" role="img" aria-label="…">…</svg>
      <p>One or two sentences on what changes.</p></div>
  </div>
  <!-- optional: answer/analogy cards (9) under the pair -->
</div>
```

The pills are coloured by class: `today` and `before` are red, `plan` and `after` are green, `neutral`
is slate.

## 9. Answer and analogy cards

Use these to answer a comment on the page ("is this caching?"), to name a thing, or to give an analogy.
Each card leads with a bold claim.

```html
<div class="analogy">
  <div class="a1"><span class="ico" style="background:var(--blue)"><svg viewBox="0 0 24 24"><use href="#i-gauge"/></svg></span><span><b>The gauge is a car's fuel gauge.</b> It tells you the tank is low. It doesn't fill the tank.</span></div>
  <div class="a2"><span class="ico" style="background:var(--orange)"><svg viewBox="0 0 24 24"><use href="#i-scissors"/></svg></span><span><b>The trimmer is you stopping for fuel.</b> You act because of what the gauge said.</span></div>
</div>
```

`a1` is blue and `a2` is orange. For any other colour, set it inline:
`<div style="background:var(--teal-t);border:2px solid var(--teal)">`.

## 10. Compare cards

```html
<div class="vs2">
  <div class="card2 yel" style="--c:var(--yellow)"><h4><svg viewBox="0 0 24 24"><use href="#i-eraser"/></svg>Clear, at 60%</h4><dl>
    <dt>Removes</dt><dd>Only old tool results</dd>
    <dt>Can it come back?</dt><dd>Yes, the tool runs again</dd></dl></div>
  <div class="card2" style="--c:var(--orange)"><h4><svg viewBox="0 0 24 24"><use href="#i-compress"/></svg>Summarize, at 75%</h4><dl>
    <dt>Removes</dt><dd>The whole older part</dd>
    <dt>Can it come back?</dt><dd>No</dd></dl></div>
</div>
```

Use the same `dt` rows in both cards, so the reader compares row by row. A yellow card takes `yel`, so
its heading is drawn dark.

## 11. Tables: score with dots, plain table with tags

```html
<div class="dia-wrap"><table class="score">
  <thead><tr><th>What</th><th>Claude Code</th><th>Ours today</th></tr></thead>
  <tbody><tr><td>Knows how full it is<small>a one-line gloss</small></td><td><span class="dot full"></span>Yes</td><td><span class="dot none"></span>No</td></tr></tbody>
</table></div>
<div class="legend"><span><span class="dot full"></span>has it</span><span><span class="dot half"></span>partly</span><span><span class="dot none"></span>missing</span></div>
```

Plain table with status tags:
`<div class="panel vs"><table>…<span class="tag agree">agrees</span> <span class="tag further">goes further</span>…</table></div>`

## 12. Rules matrix

```html
<div class="matrix"><div class="mx">
  <div class="h"></div><div class="h">Claude</div><div class="h">OpenAI Responses</div><div class="h">OpenAI Chat</div>
  <div class="rung r1">Clear<small>from 60%</small></div><div>The provider clears</div><div>—</div><div>The engine clears</div>
  <div class="rung r2">Summarize<small>from 75%</small></div><div class="span">Spans the three columns</div>
</div></div>
```

`r0`–`r3` are green, yellow, orange and red.

## 13. Owners and chips

```html
<div class="own">
  <div class="panel core"><h3><span class="ico" style="background:var(--teal)"><svg viewBox="0 0 24 24"><use href="#i-app"/></svg></span>The engine owns</h3>
    <div class="chips"><span class="chip">1 Gauge</span><span class="chip">2 Gate</span></div></div>
  <div class="panel app"><h3><span class="ico" style="background:var(--purple)"><svg viewBox="0 0 24 24"><use href="#i-user"/></svg></span>Each app supplies</h3>
    <div class="chips"><span class="chip">Its own notes</span></div></div>
</div>
```

## 14. Phases and the roadmap line (plan)

The roadmap is a strip `svg` in a `panel natural`: a thick `line` track with a moving `flow`, one
filled circle per phase (`P0`, `P1` … in `pw` text), labels under them, and one `pkt` travelling the
whole line. Then the cards:

```html
<div class="phases">
  <div class="phase" style="--c:var(--blue)"><span class="pid">P1 · Gauge</span><p>What this phase does.</p><div class="see">You'll see: <b>what the user notices</b></div></div>
</div>
```

## 15. Decisions (plan)

```html
<div class="decs">
  <div class="dec"><div class="q">1 · The question, in the user's terms?</div>
    <div class="opt rec"><span class="lbl">Recommended</span>The recommendation and its one-line why.</div>
    <div class="opt"><span class="lbl">Or</span>The other way.</div></div>
</div>
```

## 16. Checks ("how we'll know")

```html
<ul class="checks"><li>A 150-step run finishes; today it stops with "prompt is too long".</li></ul>
```

## 17. Group note tags

```html
<div class="group-note"><span class="tag" style="background:var(--blue)">reads</span>piece 1 <span class="tag" style="background:var(--orange)">acts</span>pieces 3, 4, 6</div>
```

## 18. Race lanes (optional, needs its own CSS and JS)

This is two progress bars running side by side through the same steps, for "the same run, twice". It
is not in the shared theme. Pass this CSS with `--extra-css`:

```css
.race{display:grid;gap:22px}
.lane{display:grid;gap:8px}
.lane-head{display:flex;justify-content:space-between;align-items:center;gap:12px;flex-wrap:wrap}
.lane-name{font:600 14.5px var(--f-head);display:flex;align-items:center;gap:8px}
.lane-stat{font:500 12.5px var(--f-mono);color:var(--muted);font-variant-numeric:tabular-nums}
.bar{position:relative;height:34px;border-radius:10px;background:var(--bg);border:1.5px solid var(--line)}
.fill{position:absolute;inset:0 auto 0 0;border-radius:9px;background:var(--blue)}
.lane[data-lane="a"] .fill{background:var(--orange)}
.lane.refused .fill{background:var(--red)}
.tick{position:absolute;top:-7px;bottom:-7px;width:0;border-left:2px dashed var(--wire)}
.tick span{position:absolute;bottom:100%;left:0;transform:translateX(-50%);font:700 10.5px var(--f-mono);color:var(--muted);white-space:nowrap;padding-bottom:2px}
.tick.wall{border-left:3px solid var(--red)} .tick.wall span{color:var(--red)}
.lane-note{font-size:13.5px;color:var(--muted);min-height:1.45em}
.lane.refused .lane-note{color:var(--red);font-weight:600}
.log{list-style:none;margin:0;padding:0;display:flex;flex-wrap:wrap;gap:8px}
.log li{font:500 12.5px var(--f-body);padding:5px 11px;border-radius:999px;border:2px solid var(--line);background:var(--bg);transition:opacity .35s,transform .35s}
.race.running .log li:not(.shown){opacity:0;transform:translateY(4px)}
```

Drive it with a small `--extra-js` script:

- On `IntersectionObserver` entry, start `requestAnimationFrame` (skip it under reduced motion).
- Map the elapsed time to a step number. For each lane, set `.fill` width, the `.st` text ("step n")
  and the `.pc` text ("n%").
- Show `.log li[data-s]` once its step has passed.
- Loop after a short hold.

The fill curves are piecewise lines: one lane climbs until it hits the limit and turns red, while the
other drops back at each trim.

## 19. Icons

Use an icon as `<svg viewBox="0 0 24 24"><use href="#i-NAME"/></svg>` in HTML, or as
`<use href="#i-NAME" x y width height class="ic-w"/>` in a diagram.

Available: user, bot, tool, doc, chat, app, cloud, db, book, gauge, eye, filter, scissors, eraser,
compress, retry, anchor, pin, box, check, x, alert, loop, layers, hash, limit, server, lock, clock,
globe, code, branch, folder, search, gear, bolt, flag, queue, key, sun, moon.

For a missing icon, add a `<symbol>` to `assets/icons.svg` in the same style: a 24×24 viewBox,
`stroke="currentColor"`, `stroke-width="2"`, round caps and joins. Every page gets the new icon.
