import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";
import { onTestFinished, test } from "vitest";
import { parse } from "yaml";
import { cleanArmSdkConfigs, removeArmSdkEmitters } from "../remove-arm-sdk-emitters.ts";

const config = `# Keep this comment.
parameters:
  service-dir:
    default: "sdk/example"
emit:
  - "@azure-tools/typespec-autorest"
  - "@azure-tools/typespec-java"
  - "@azure-tools/typespec-ts-provisioning"
  - "@azure-typespec/http-client-csharp-provisioning"
  - "@azure-tools/typespec-providerhub-controller"
options:
  "@azure-tools/typespec-autorest":
    output-file: "{version}/example.json"
  "@azure-tools/typespec-java":
    emitter-output-dir: "{output-dir}/azure-resourcemanager-example"
  "@azure-tools/typespec-python": {}
  "@azure-tools/typespec-go": {}
  "@azure-tools/typespec-ts": {}
  "@azure-tools/typespec-ts-provisioning": {}
  "@azure-typespec/http-client-csharp-mgmt": {}
  "@azure-typespec/http-client-csharp-provisioning": {}
  "@azure-tools/cadl-csharp": {}
  "@azure-tools/cadl-python": {}
  "@azure-tools/typespec-js": {}
  "@azure-tools/typespec-powershell": {}
  "@azure-tools/typespec-rust": {}
  "@azure-tools/typespec-providerhub-controller":
    emitter-output-dir: "{output-dir}/providerhub"
  "@azure-tools/typespec-client-generator-cli":
    enabled: true
linter:
  extends: ["resource-manager", "client-sdk"]
`;

test("removes other language emitters and preserves AutoRest, Java and non-language settings", () => {
  const updated = removeArmSdkEmitters(config);
  assert.ok(updated);
  const before = parse(config);
  assert.deepEqual(parse(updated), {
    ...before,
    emit: [
      "@azure-tools/typespec-autorest",
      "@azure-tools/typespec-java",
      "@azure-tools/typespec-providerhub-controller",
    ],
    options: {
      "@azure-tools/typespec-autorest": before.options["@azure-tools/typespec-autorest"],
      "@azure-tools/typespec-java": before.options["@azure-tools/typespec-java"],
      "@azure-tools/typespec-providerhub-controller":
        before.options["@azure-tools/typespec-providerhub-controller"],
      "@azure-tools/typespec-client-generator-cli":
        before.options["@azure-tools/typespec-client-generator-cli"],
    },
  });
  assert.ok(updated.startsWith("# Keep this comment.\n"));
  assert.equal(removeArmSdkEmitters(updated), undefined);
  const crlf = removeArmSdkEmitters(config.replaceAll("\n", "\r\n"));
  assert.ok(crlf);
  assert.equal(crlf.replaceAll("\r\n", "").includes("\n"), false);
  assert.ok(removeArmSdkEmitters("\uFEFF" + config)?.startsWith("\uFEFF"));
});

test("matches only the Java output directory, including when emit is absent", () => {
  for (const source of [
    "",
    "options: {}\n",
    config.replace("azure-resourcemanager-example", "azure-example"),
    `options:
  "@azure-tools/typespec-python":
    emitter-output-dir: "azure-resourcemanager-example"
`,
  ]) {
    assert.equal(removeArmSdkEmitters(source), undefined);
  }
  const updated = removeArmSdkEmitters(`options:
  "@azure-tools/typespec-java":
    emitter-output-dir: "azure-resourcemanager-example"
  "@azure-tools/typespec-python": {}
`);
  assert.ok(updated);
  assert.deepEqual(parse(updated), {
    options: {
      "@azure-tools/typespec-java": {
        "emitter-output-dir": "azure-resourcemanager-example",
      },
    },
  });
  assert.equal(removeArmSdkEmitters(updated), undefined);
});

test("preview is read-only, writes stay in specification, and invalid YAML prevents all writes", () => {
  const root = mkdtempSync(join(tmpdir(), "arm-sdk-emitters-"));
  onTestFinished(() => rmSync(root, { recursive: true, force: true }));
  execFileSync("git", ["init", "--quiet"], { cwd: root });
  const selected = join(root, "specification", "example", "tspconfig.yaml");
  const outside = join(root, ".github", "fixtures", "tspconfig.yaml");
  for (const file of [selected, outside]) {
    mkdirSync(dirname(file), { recursive: true });
    writeFileSync(file, config);
  }
  assert.deepEqual(cleanArmSdkConfigs(root), ["specification/example/tspconfig.yaml"]);
  assert.equal(readFileSync(selected, "utf8"), config);

  const invalid = join(root, "specification", "invalid", "tspconfig.yaml");
  mkdirSync(dirname(invalid), { recursive: true });
  writeFileSync(invalid, "options: [");
  assert.throws(() => cleanArmSdkConfigs(root, true), /Invalid config/);
  assert.equal(readFileSync(selected, "utf8"), config);
  rmSync(invalid);

  assert.deepEqual(cleanArmSdkConfigs(root, true), ["specification/example/tspconfig.yaml"]);
  assert.equal(readFileSync(selected, "utf8"), removeArmSdkEmitters(config));
  assert.equal(readFileSync(outside, "utf8"), config);
  assert.deepEqual(cleanArmSdkConfigs(root, true), []);
});
