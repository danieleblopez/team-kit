---
name: sharing
description: Write a document to share with people and build it as a PDF, with diagrams when they help. Use when the user asks for documentation, an architecture or design document, a proposal, a report, an onboarding guide, a diagram, or a PDF to send.
---

# Documents to share

The user hands these PDFs to a team, a client or a manager. The reader has the document
and nothing else: no repo, no conversation. Everything they need to understand or decide
is on the page.

## 1. Know the reader and the question

Ask, one question at a time, what you cannot infer:

- **Who reads it**: the team, a client, a developer starting on the repo.
- **What they must know or decide** after reading it.
- **Language**: the reader's, unless the user says otherwise.

Facts come from the code, the ADRs, the plan and the tracker, never from memory. For a
broad sweep of a repo, launch an Explore agent and keep its conclusions.

Done when you can state in one line who reads it and what they will know or decide.

## 2. State the problem, then the outline

Write the brief first, three lines in the reader's words: **the problem** (what happens
today, with a number or a concrete case), **the proposal** (what we do, in one sentence),
**what we need** (what the reader decides or does, and by when). A report swaps the
proposal for the result. If one of the three will not fit in a sentence, the thinking is
not done: settle it with the user before writing anything else.

Then propose the sections, each titled with its point ("La API pierde pedidos al
reiniciar", not "Contexto"), with one line each and the visual it carries. Usual cuts, to
adapt:

- **Architecture or design**: components, main flows, data, decisions (linking the ADRs),
  risks.
- **Proposal**: the problem shown, what we propose, cost and time, alternatives.
- **Report or status**: the result with its numbers, what is pending and who owns it.
- **Onboarding guide**: what the system is, how to run it, where things are, who to ask.

Drop every section that adds nothing for this reader. Aim for two pages; past four, cut
or split.

Done when the user accepts the brief and the outline.

## 3. Make the visuals

The reader looks before reading: each section carries one visual unless it is clearer
without. Pick the smallest view that makes its point:

- **A number that matters**: `.kpis` (up to four big figures with a label).
- **A change or a choice**: `.compare` (before/after, option A/option B).
- **What talks to what, or a process**: Mermaid in `diagrams/<name>.mmd`: `flowchart`,
  `sequenceDiagram`, `erDiagram`, `stateDiagram-v2`. Under about twelve nodes; split a
  bigger one.
- **Numbers over time or across items**: a chart, made by the `dataviz` skill as inline
  SVG.
- **A screen, a component, a page**: a real screenshot or mockup (`img.shot`), cropped to
  what the section is about, with dev or seeded data.
- **A layout or concept no diagram fits**: hand-drawn inline SVG in the template's palette.

Labels in the document's language, named as the reader names things. Every caption says
what to look at, not what the figure is ("El 70 % de los errores sale del mismo paso",
not "Diagrama de errores").

Done when every section that needs one has its visual, and each matches the code or the
data.

## 4. Write it

Copy `template.html` (beside this file) to `index.html` and fill it in. There is no cover
page: page 1 is the masthead (title, reader, date), the `.brief` from step 2 and the first
visual, and a reader who stops there knows the problem and what is asked of them. Then one
`<h2>` per section, its first sentence (`.lead`) saying the point. Use `.note` for a
decision the reader must not miss, `.note.warn` for a risk.

Write by these rules:

- **Name the mechanism, the number or the owner.** "La clave viaja en la cabecera
  `X-Api-Key` y se guarda como hash SHA-256" says something; "una autenticación robusta
  y segura" does not. A sentence that would fit another project's document unchanged
  says nothing: cut it.
- **One idea per sentence, active voice, the actor named**: "la API aplica las
  migraciones al arrancar", not "las migraciones son aplicadas".
- **The plain word**: "usar", not "utilizar" or "hacer uso de"; "hacer", not "llevar a
  cabo"; "es", not "funciona como" or "se posiciona como". Leave out the inflated words:
  crucial, fundamental, clave, robusto, potenciar, aprovechar, ecosistema, panorama
  (and in English: crucial, leverage, robust, seamless, delve, landscape).
- **One term per thing.** Define it once, then repeat it; a synonym makes the reader
  wonder if it is a different thing.
- **No filler.** Open each section with its point. Leave out "cabe destacar", "es
  importante mencionar", "en resumen", closing paragraphs that restate the section, and
  stacked hedges ("podría eventualmente").
- **Whole sentences** in prose: arrows and abbreviations belong in diagrams and tables.
- **Formatting that carries meaning**: sentence-case headings, bold only for the few
  terms the reader must find again, lists for items that are really parallel and in their
  natural number, a table when the reader compares rows. No emojis, straight quotes, no
  dash chains.

Then cut: delete each paragraph in turn; if the reader loses nothing, it stays deleted.
A paragraph that restates its visual goes too.

Done when every section of the outline is written, every sentence passes the rules, and
the cut pass is done.

## 5. Build and check

```
<home-repo>/skills/sharing/build.sh <doc-dir> [out.pdf]
```

It renders each `diagrams/*.mmd` to SVG and prints `index.html` to PDF with Chromium,
both in Docker, and writes `<out>.html` beside the PDF: the same page with its diagrams and local images
inlined, so it opens on its own. Default output: `<home-repo>/tmp/docs/<doc-dir>.pdf`; it
prints the Windows paths too.

It renders only the diagrams that changed, all in one container. To check the pages, run
`<home-repo>/skills/sharing/preview.sh <file.pdf> <scratch-dir> [first] [last]` and read
the `sheet.png` it writes: it reuses one local image (`sharing-preview`), built the first
time. Never install packages in a throwaway container per check; the machine is shared.

Read the PDF pages and check: page 1 alone states the problem and what the reader must
do, every diagram legible at page size, no heading alone at
the bottom of a page, no table or figure cut in two, accents rendered. Fix and rebuild.

Done when every page passes that check.

## 6. Deliver

- A document about a repo lives in it, under `docs/<name>/` (`index.html` and
  `diagrams/` with `.mmd` and `.svg`), committed like any other change. The PDF stays
  out of the repo.
- A document about no repo lives in `<home-repo>/tmp/docs/<name>/`.

Name the absolute paths of the self-contained `.html` and the `.pdf` in the reply, with
their Windows paths, and one line on what to look at first. Naming the path is what lists
the file in claude-shell's Files panel. Never publish the document as an Artifact: the
user cannot open those.
