// pdf_expert tool: read the front PDF Expert document's selection, page and highlights.
import { StringEnum } from "@earendil-works/pi-ai";
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { basename, dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { Type } from "typebox";

const DIR = dirname(fileURLToPath(import.meta.url));

export default function (pi: ExtensionAPI) {
  const run = async (cmd: string, args: string[], signal?: AbortSignal) => {
    const r = await pi.exec(cmd, args, { signal, timeout: 120_000 });
    if (r.code !== 0) throw new Error(`${cmd} failed: ${r.stderr.trim() || r.stdout.trim()}`);
    return r.stdout;
  };

  // Path of the open PDF matching the front window title (lsof: PDF Expert has no AppleScript).
  const pdfPath = async (title: string, signal?: AbortSignal) => {
    const pid = (await run("pgrep", ["-x", "PDF Expert"], signal)).split("\n")[0];
    const out = (await pi.exec("lsof", ["-p", pid, "-Fn"], { signal })).stdout;
    const pdfs = [...new Set(out.split("\n").filter((l) => /^n.*\.pdf$/i.test(l)).map((l) => l.slice(1)))];
    const t = title.replace(/\.pdf$/i, "");
    return pdfs.find((p) => basename(p).replace(/\.pdf$/i, "") === t) ?? (pdfs.length === 1 ? pdfs[0] : undefined);
  };

  pi.registerTool({
    name: "pdf_expert",
    label: "PDF Expert",
    description:
      "Read from the PDF open in PDF Expert (macOS). action=selection: file path, visible page(s) and currently selected text. action=highlights: also lists saved highlights/underlines/notes with page, covered text and comment.",
    promptSnippet: "Read the selected text, page, file and highlights from the open PDF Expert document",
    promptGuidelines: [
      "Use pdf_expert when the user refers to what they have selected, highlighted or are reading in PDF Expert or 'the PDF'.",
    ],
    parameters: Type.Object({
      action: StringEnum(["selection", "highlights"] as const, { description: "Default: selection" }),
    }),
    executionMode: "sequential", // touches the shared clipboard
    async execute(_id, params, signal) {
      const front = JSON.parse(await run("osascript", ["-l", "JavaScript", join(DIR, "selection.jxa")], signal));
      const path = await pdfPath(front.title, signal);
      const result: Record<string, unknown> = { file: path ?? `(unresolved: ${front.title})`, page: front.page, selection: front.selection || null };
      if (params.action === "highlights") {
        if (!path) throw new Error(`Could not resolve file for window "${front.title}"`);
        result.highlights = JSON.parse(await run("uv", ["run", "-q", "--script", join(DIR, "highlights.py"), path], signal));
        result.note = "Highlights come from the saved file; unsaved new annotations may be missing.";
      }
      return { content: [{ type: "text", text: JSON.stringify(result, null, 2) }], details: result };
    },
  });
}
