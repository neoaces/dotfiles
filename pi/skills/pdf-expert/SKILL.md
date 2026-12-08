---
name: pdf-expert
description: Read along with the PDF open in PDF Expert or Preview. Parses the document up front, then answers each prompt using the current text selection or most recent highlights. Use for /skill:pdf-expert, "read my pdf", "what I've highlighted", "explain this selection".
---

# PDF reading session (PDF Expert or Preview)

Requires the `pdf_expert` tool (extension `pdf-expert`). It reads whichever of PDF Expert / Preview is frontmost (else the running one) and reports it as `app`.

## On invocation: parse the document

1. Call `pdf_expert` (`action: "selection"`) to get the open file path.
2. Run `pdfinfo "<path>"` for the page count and `pdftotext "<path>" -` for the full text. Read all of it; keep the structure, key claims, definitions, notation and figures in mind for later questions.
3. Decide whether understanding the document likely needs substantial outside knowledge it does not supply (e.g. assumed background, cited prior work it builds on). If so, name that topic in the warning; otherwise omit the warning.
4. Reply with exactly this and nothing else:

```text
Parsing finished ✓, <N> pages read. Warning: may need research surrounding <TOPIC>.

Summary: <summary, max 2 sentences>
```

## Every later prompt

Assume prompts are about the document. If a prompt starts with `/s`, drop the prefix and treat the prompt as being about the current selection: call `pdf_expert` (`action: "selection"`) first and answer about it. If nothing is selected, say so and skip the highlights fallback.

For every other prompt:

1. Call `pdf_expert` (`action: "selection"`). If text is selected, treat it as the subject of the prompt.
2. If nothing is selected, or the prompt mentions a highlight, call `pdf_expert` (`action: "highlights"`). Highlights are newest first; use the most recent one(s), as many as the prompt implies.
3. If neither gives relevant content, treat the prompt as a follow-up to the conversation, or a general question about the document.

Answer from the parsed text, citing page numbers when useful. Mention which selection or highlight you used only if it is ambiguous.

## Pitfalls

- Selected text from PDFs can interleave figure labels; read through the noise using the parsed text.
- Highlights are read from the saved file; a just-made highlight may be missing until the app saves (Preview: ⌘S).
- If the open file or `app` changed (different `file` from the tool), re-parse before answering.
