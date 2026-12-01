import { execFileSync } from "node:child_process";
import { copyFileSync, existsSync } from "node:fs";
import { basename, join, relative, sep } from "node:path";

export default function moonbit() {
  let root;
  let profile;

  function build() {
    execFileSync("moon", ["build", "--target", "js", `--${profile}`, "main"], {
      cwd: root,
      stdio: "inherit",
    });
    const artifact = join(
      root, "_build", "js", profile, "build", "Yoorkin", "example-todoMVC", "main", "main.js",
    );
    copyFileSync(artifact, join(root, "main.js"));
    if (existsSync(`${artifact}.map`)) {
      copyFileSync(`${artifact}.map`, join(root, "main.js.map"));
    }
  }

  return {
    name: "rabbit-tea-moonbit",
    configResolved(config) {
      root = config.root;
      profile = config.command === "build" ? "release" : "debug";
    },
    buildStart: build,
    configureServer(server) {
      server.watcher.on("all", (event, file) => {
        const source = relative(root, file);
        const config = ["moon.mod", "moon.pkg", "moon.work"].includes(basename(file));
        if (!["add", "change", "unlink"].includes(event) ||
            source.startsWith(".") || source.startsWith(`_build${sep}`) ||
            (!config && !file.endsWith(".mbt"))) {
          return;
        }
        try {
          build();
          server.ws.send({ type: "full-reload", path: "*" });
        } catch (error) {
          server.ws.send({
            type: "error",
            err: { message: error.message, stack: error.stack, plugin: "rabbit-tea-moonbit" },
          });
        }
      });
    },
  };
}
