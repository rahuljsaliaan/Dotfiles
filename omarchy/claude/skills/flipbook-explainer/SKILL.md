---
name: flipbook-explainer
description: Explain a concept, system, workflow, codebase area or a plan as a flip-book web page — one idea per page, bright ByteByteGo-style diagrams that animate and step through numbered beats, plain words from zero, in one consistent dark theme. Use it whenever the user wants to understand or be shown how something works ("explain X", "how does Y work", "walk me through Z", "help me understand", "visualize this flow / architecture", "make an explainer, a diagram, a visual"), and whenever they ask for a plan, design or proposal to review visually ("put the plan in an artifact", "architecture diagram of the plan so I can decide") — even when they never say "flip book". Not for a short chat answer, a data dashboard, or an editable document or slide file (.docx, .pptx).
---

# Flipbook explainer

Makes one HTML page that reads like a picture book: each page holds one idea, drawn as a vivid diagram
that builds in numbered beats, with a single-sentence headline that makes a claim. The reader flips
pages sideways (buttons, arrow keys, swipe, a Contents menu). Nothing ever scrolls and the text is never
shrunk.

The style was settled over many rounds of reader feedback on a real page, a plan for an AI engine's
context management. The rules below come from that feedback. The reasons are given so you can apply them
to subjects the feedback never covered.

## Two modes

**Explain** (the default): something that already exists, such as a system, a concept, a piece of code
or a workflow, which the user wants to understand. Arc:

1. **The words.** A short glossary of the 4–8 terms the pages use, plus the colour legend.
2. **The big picture.** One diagram of the whole thing, with the reader's own goal in it.
3. **How it works, step by step.** One page per stage. Each diagram steps through its beats.
4. **The parts up close.** One page per part. Use before/after or with/without pairs wherever a
   contrast teaches.
5. **Where it goes wrong.** Limits, edge cases, failure paths, and what happens then.
6. **Recap.** What to remember, and where it lives (files, docs, owners).

**Plan**: only when the user asks for a plan, a design or a proposal. It keeps the explain arc's
from-zero start and adds the decision.

1. **Part 1, how it works today, from zero.** Assume the reader knows nothing of today's system.
2. **Part 2, the gap.** Show what is missing, or what a reference system does, with the same run
   side by side or a comparison table.
3. **Part 3, the plan, one new piece per page.** Each piece shows "Today" next to "With the plan".
4. **All together.** An architecture diagram.
5. **The rest of the plan.** Who owns what, the settings and where their numbers come from, phases on
   one line, and the decisions with the recommended option first.
6. **How we'll know it works.**

Keep the detail out of the page in plan mode. Files, laws, tests and edge cases go in a local
`<name>-plan.md` next to the page, and the page says the file exists.

## The rules, and why

1. **Start from zero.** Never assume the reader knows the current system. Show how it works now before
   anything new.
   *Why: a reader could not follow diagrams that assumed today's system was known.*
2. **Pictures first, details kept behind.** Each page has one picture and at most about six beats. Put
   precision in a side file or a linked doc, not on the page.
3. **Vivid, ByteByteGo-style visuals.** Use solid bright boxes with white text and an icon, numbered
   circles on the arrows, dashed lines that move, packets that travel along paths, and one colour
   language across every picture, shown in a legend. Muted boxes-and-lines diagrams were rejected as
   "not vibrant".
4. **Plain names that cannot be mixed up.** Give every part a name a newcomer would use ("Gauge",
   "Trimmer", "Notebook"). Say what it does in one line, and set it against its neighbour where they
   could blur ("The gauge only reads. The trimmer acts on what it reads.").
   *Why: two near-synonyms ("meter" and "ladder") read as the same thing to a reader.*
5. **One idea per page. Flip, never scroll.** Use chapter covers, a Contents menu and a hash per page.
   If a page is too full, split it: a child with `data-pg` gets its own page.
6. **No scrollbar, and no shrinking text to fit.** Change the layout instead. The diagram takes the
   height that is left, the beats sit beside it on wide screens, and long material moves to another
   page. The runtime scales a page down only as a last resort on a phone.
   *Why: "what you did was reduce font, that is wrong".*
7. **Slide, don't flip.** Pages slide sideways. A 3D page-turn was tried and disliked.
8. **Answer questions where they were asked.** When the reader asks something in a comment ("is this
   caching?", "are these the same?"), answer in the thread, and add a card to the page next to the piece
   they asked about. Cards that pin down a confusable term or offer an analogy work best ("It is not
   caching. Caching keeps something to reuse it…").
9. **Say where the numbers come from.** When a page shows a threshold, a limit or a default, say who
   sets it and how it can be changed. The reader will ask.
10. **Simple English.** Use short sentences, headlines that make a claim, everyday words, and terms
    defined on the words page. No code names on the page unless the reader works with them.

## Look and feel

The theme lives in `assets/` and is the chosen look. Use it as it is, and never re-type or fork
it into a page.

- **Dark by default**, with a Light/Dark switch in the top bar. The choice is stored under
  `lavish-theme`, the key Lavish pages share (every storage access is in try/catch), and the page is still dark when storage is
  unavailable.
- **Fonts:** Space Grotesk for headings, Inter for text, JetBrains Mono for eyebrows, labels and numbers.
- **Palette:** blue, orange, green, purple, pink, teal, yellow, red, slate and navy. Each comes as a
  solid fill (`f-*`) and a tinted card (`k-*`), in tokens tuned for both themes. Yellow takes dark text.
- **Frame:** a top bar (title, chapter, page count, theme switch, Contents), the page, and a bottom bar
  (‹ previous page title, dots coloured by chapter, next page title ›).

## Workflow

1. **Get the facts right first.** Read the code, the docs or the plan, and verify any claim before you
   draw it. A wrong diagram teaches the wrong thing confidently.
2. **Outline the story** as parts and pages, and write each page's headline as a claim. Choose the plain
   names and the colour legend now. The meanings stay fixed across every picture (for example, blue for
   the user's input, teal for tool results, red for failure and the limit).
3. **Write `content.html`**: the hero, the part covers, the sections and the footer. That is only what
   goes inside `<div class="wrap">`. Copy patterns from `references/components.md` and draw with
   `references/diagrams.md`. `assets/example-content.html` is a small, complete worked example: read it
   before your first page.
4. **Build:**
   `python3 <skill-dir>/scripts/build.py content.html <out>.html --title "Two To Four Words"`, where
   `<skill-dir>` is this skill's folder (the base directory shown when the skill loads).
   - Add `--artifact` for the claude.ai Artifact tool.
   - Add `--extra-css` / `--extra-js` for a page's own one-off pieces.
   - Fix every `problem:` it prints. It catches beats that light missing parts, unknown icons, duplicate
     ids and reserved ids (`#settings` is the host page's own link).
5. **Check it in a browser** (one you can drive, such as Claude in Chrome; prefer the user's own
   browser and profile):
   - Flip through every page at the user's window size.
   - Run `flipbook.audit()` in the page. Any page with `scale < 1` on a desktop, or `overflowX`, needs
     splitting or re-laying out.
   - Check one page in a phone-width frame (an iframe about 390×760, since a tiled window manager may
     ignore a window resize). Last-resort scaling there is fine; clipping is not.
   - Switch the theme both ways.
   - Load a fresh URL (add `?v=n`) after a rebuild. Changing only the hash does not reload the page.
6. **Publish.**
   - **claude.ai Artifact** (when the Artifact tool is available, and the default for anything the user
     will comment on or share): follow the Artifact tool's own steps (its quickstart and design-skill
     loading). The built page already meets the page contract: a short `<title>`, colour tokens on
     `:root` with both dark-mode guards, Google Fonts only, no external scripts. Publish the file built
     with `--artifact`.
   - **Lavish or a local file:** if the user reviews pages with Lavish (`lavish-axi`), open it that way,
     following any Lavish rules in their CLAUDE.md. Otherwise give them the local file, opened with
     the browser command they normally use.
   - Keep the source next to the project's other pages (the repo's `.lavish/` folder when it has one).
     Keep `content.html` too, since edits are made there and rebuilt.
7. **Comments.** After publishing, keep watching the page's comment threads until the user says stop.
   For each new comment: make the change, or answer on the page and in the thread; rebuild, republish
   to the same page, reply briefly with what changed, and resolve.

## Files

| File | What it is |
| --- | --- |
| `assets/flipbook.css` | The theme: tokens for both modes, typography, every component, the book frame. |
| `assets/icons.svg` | The icon sprite (`#i-*`) and arrow markers (`#ah`, `#ah-b` …), included once per page. |
| `assets/flipbook.js` | The stepping scenes and the flip book (pages, covers, Contents, keys, swipe, theme, `audit()`). |
| `assets/example-content.html` | A small worked example in explain mode: every common page type, built clean. |
| `scripts/build.py` | Wraps content in the theme, checks it, and writes the page. |
| `references/components.md` | Every page component with copy-ready markup, including the plan-only ones. |
| `references/diagrams.md` | How to draw the SVG diagrams: canvas, text classes, colours, flows, numbered beats, motion. |
