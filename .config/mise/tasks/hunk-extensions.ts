#!/usr/bin/env bun
//MISE description="Install the Hunk extensions listed in dotfiles"

import { existsSync, realpathSync, statSync } from "node:fs";
import { homedir } from "node:os";
import { dirname, join, resolve } from "node:path";
import { styleText } from "node:util";

const configDirectory = resolve(dirname(realpathSync(import.meta.path)), "../..");
const manifest = join(configDirectory, "hunk", "extensions.txt");
const configHome = process.env.XDG_CONFIG_HOME || join(homedir(), ".config");
const installedRoot = join(configHome, "hunk", "extensions", "installed");
const recordsFile = Bun.file(join(installedRoot, "records.json"));
// Hunk 0.25 records are read only. Its CLI owns installation and all state writes.
const records = (await recordsFile.exists()) ? (await recordsFile.json()).installs : {};

/**
 * Hunk の拡張管理コマンドを実行し、失敗した場合は終了します。
 *
 * @param args - `hunk extension` に続く引数。
 */
const runHunk = (args: string[]): void => {
  const command = `hunk extension ${args.join(" ")}`;
  console.log(styleText("cyan", `Running: ${command}`));
  const result = Bun.spawnSync(["hunk", "extension", ...args], {
    stdin: "inherit",
    stdout: "inherit",
    stderr: "inherit",
  });
  if (!result.success) {
    console.error(styleText("red", `Failed: ${command}`, { stream: process.stderr }));
    process.exit(result.exitCode || 1);
  }
  console.log(styleText("green", `Completed: ${command}`));
};

for (const line of (await Bun.file(manifest).text()).split(/\r?\n/)) {
  const source = line.split("#", 1)[0].trim();
  if (!source) continue;

  const match = /^([\w-]+\/([\w.-]+))@([^\s#]+)$/.exec(source);
  if (!match) {
    throw new Error(
      styleText("red", `Invalid extension source in ${manifest}: ${source}`, {
        stream: process.stderr,
      }),
    );
  }

  const [, repository, name, ref] = match;
  const record = records[name];
  if (!record) {
    runHunk(["install", source, "--yes"]);
    continue;
  }

  if (
    record.cloneUrl !== `https://github.com/${repository}` ||
    record.ref !== ref ||
    (/^[0-9a-f]{40}$/i.test(ref) && record.commit !== ref)
  ) {
    throw new Error(
      styleText(
        "red",
        `${name} is already installed from a different source or revision. ` +
          `Expected ${source}. Run 'hunk extension list' to inspect it.`,
        { stream: process.stderr },
      ),
    );
  }

  const directory = join(installedRoot, name);
  if (!existsSync(directory) || !statSync(directory).isDirectory()) {
    runHunk(["update", name]);
    continue;
  }

  console.log(styleText("yellow", `Already installed: ${source}`));
}
