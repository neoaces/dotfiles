import { execFileSync, spawn } from "node:child_process";
import { homedir } from "node:os";
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

const START_SCRIPT = `${homedir()}/dotfiles/pi/start-ollama.sh`;

function isOllamaRunning(): boolean {
  try {
    execFileSync("/usr/bin/pgrep", ["-x", "ollama"], { stdio: "ignore" });
    return true;
  } catch {
    return false;
  }
}

export default function (pi: ExtensionAPI) {
  pi.registerCommand("ollama-toggle", {
    description: "Toggle local Ollama server on or off",
    handler: async (_args, ctx) => {
      if (isOllamaRunning()) {
        try {
          execFileSync("/usr/bin/pkill", ["-x", "ollama"], { stdio: "ignore" });
        } catch {}
        ctx.ui.notify("Ollama off.", "info");
      } else {
        const child = spawn(START_SCRIPT, [], {
          detached: true,
          stdio: "ignore",
        });
        child.unref();
        ctx.ui.notify("Ollama on.", "info");
      }
    },
  });
}
