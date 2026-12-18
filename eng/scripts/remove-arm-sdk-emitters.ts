// Preview: node eng/scripts/remove-arm-sdk-emitters.ts
// Apply:   node eng/scripts/remove-arm-sdk-emitters.ts --write
// Run from the repository root or one of its subdirectories.
// Preserve AutoRest, Java and non-language emitters.
import { execFileSync } from "node:child_process";
import { readFileSync, writeFileSync } from "node:fs";
import { resolve } from "node:path";
import { pathToFileURL } from "node:url";
import { isMap, isScalar, isSeq, parseDocument } from "yaml";

const languageEmitters = new Set([
  "@azure-tools/cadl-csharp",
  "@azure-tools/cadl-python",
  "@azure-tools/typespec-csharp",
  "@azure-tools/typespec-go",
  "@azure-tools/typespec-js",
  "@azure-tools/typespec-powershell",
  "@azure-tools/typespec-python",
  "@azure-tools/typespec-rust",
  "@azure-tools/typespec-ts",
  "@azure-tools/typespec-ts-provisioning",
  "@azure-typespec/http-client-csharp",
  "@azure-typespec/http-client-csharp-mgmt",
  "@azure-typespec/http-client-csharp-provisioning",
  "@typespec/http-client-csharp",
]);

export function removeArmSdkEmitters(source: string): string | undefined {
  const document = parseDocument(source);
  if (document.errors.length > 0) {
    throw new Error(document.errors.map((error) => error.message).join("\n"));
  }
  const outputDir = document.getIn(["options", "@azure-tools/typespec-java", "emitter-output-dir"]);
  if (typeof outputDir !== "string" || !outputDir.includes("azure-resourcemanager-")) {
    return undefined;
  }

  const options = document.get("options");
  if (!isMap(options)) {
    throw new Error("Expected options to be a YAML mapping");
  }
  let changed = false;
  for (const emitter of languageEmitters) {
    if (options.delete(emitter)) {
      changed = true;
    }
  }

  const emit = document.get("emit");
  if (emit !== undefined) {
    if (!isSeq(emit)) {
      throw new Error("Expected emit to be a YAML sequence");
    }
    for (let index = emit.items.length - 1; index >= 0; index--) {
      const item = emit.items[index];
      if (isScalar(item) && typeof item.value === "string" && languageEmitters.has(item.value)) {
        emit.delete(index);
        changed = true;
      }
    }
  }

  if (!changed) {
    return undefined;
  }
  const result =
    (source.startsWith("\uFEFF") ? "\uFEFF" : "") + document.toString({ lineWidth: 0 });
  return source.includes("\r\n") ? result.replaceAll("\n", "\r\n") : result;
}

export function cleanArmSdkConfigs(root: string, write = false): string[] {
  const files = execFileSync(
    "git",
    [
      "ls-files",
      "--cached",
      "--others",
      "--exclude-standard",
      "-z",
      "--",
      "specification/**/tspconfig.yaml",
    ],
    { cwd: root, encoding: "utf8" },
  )
    .split("\0")
    .filter(Boolean);

  // Validate every config before writing any changes.
  const changes = files.flatMap((file) => {
    const source = readFileSync(resolve(root, file), "utf8");
    let updated: string | undefined;
    try {
      updated = removeArmSdkEmitters(source);
    } catch (error) {
      throw new Error(`Invalid config: ${file}`, { cause: error });
    }
    return updated === undefined ? [] : [{ file, updated }];
  });
  if (write) {
    for (const { file, updated } of changes) {
      writeFileSync(resolve(root, file), updated);
    }
  }
  return changes.map(({ file }) => file);
}

if (process.argv[1] && import.meta.url === pathToFileURL(resolve(process.argv[1])).href) {
  const args = process.argv.slice(2);
  if (args.some((arg) => arg !== "--write")) {
    throw new Error("Usage: node eng/scripts/remove-arm-sdk-emitters.ts [--write]");
  }
  const root = execFileSync("git", ["rev-parse", "--show-toplevel"], {
    encoding: "utf8",
  }).trim();
  const write = args.includes("--write");
  const files = cleanArmSdkConfigs(root, write);
  console.log(files.join("\n"));
  console.log(
    `${write ? "Updated" : "Matched"} ${files.length} configs${write ? "" : " (preview only; use --write to apply)"}.`,
  );
}
