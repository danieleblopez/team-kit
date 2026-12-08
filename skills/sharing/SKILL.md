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

## 2. Agree the outline

Propose the sections with one line each and let the user adjust them before writing.
Usual cuts, to adapt:

- **Architecture or design**: summary, context, components, main flows, data, decisions
  (linking the ADRs), risks and open questions.
- **Proposal**: the problem, what we propose, what it costs and how long, the
  alternatives, what we need from the reader.
- **Report or status**: what was done, the result with its numbers, what is pending and
  who owns it, the risks.
- **Onboarding guide**: what the system is, how to run it, where things are, who to ask.

Drop any section that has nothing to say for this reader.

Done when the user accepts the outline.

## 3. Draw the diagrams

Only where a picture says it faster than text. One Mermaid file per diagram in
`diagrams/<name>.mmd`, each showing one idea:

- `flowchart` for components and what talks to what;
- `sequenceDiagram` for a request or a process step by step;
- `erDiagram` for data;
- `stateDiagram-v2` for a lifecycle.

Keep each under about twelve nodes; split a bigger one. Labels in the document's
language, named as the reader names things. Use `archify` only when the user asks for a
more polished diagram; it takes the same Mermaid source.

Done when every diagram the outline calls for exists and matches the code.

## 4. Write it

Copy `template.html` (beside this file) to `index.html` and fill it in: the cover, then
one `<h2>` per section, diagrams as `<figure>` with `diagrams/<name>.svg` and a caption.
Use `.note` for a decision or a warning the reader must not miss.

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

Done when every section of the outline is written and every sentence passes the rules.

## 5. Build and check

```
<home-repo>/skills/sharing/build.sh <doc-dir> [out.pdf]
```

It renders each `diagrams/*.mmd` to SVG and prints `index.html` to PDF with Chromium,
both in Docker, and writes `<out>.html` beside the PDF: the same page with its diagrams
inlined, so it opens on its own. Default output: `<home-repo>/tmp/docs/<doc-dir>.pdf`; it
prints the Windows paths too.

It renders only the diagrams that changed, all in one container. To check the pages, run
`<home-repo>/skills/sharing/preview.sh <file.pdf> <scratch-dir> [first] [last]` and read
the `sheet.png` it writes: it reuses one local image (`sharing-preview`), built the first
time. Never install packages in a throwaway container per check; the machine is shared.

Read the PDF pages and check: every diagram legible at page size, no heading alone at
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
