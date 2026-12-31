import {
  createTypeSpecLibrary,
  emitFile,
  getNamespaceFullName,
  resolvePath,
} from "@typespec/compiler";
import { getOpenAPI3 } from "@typespec/openapi3";
import { stringify } from "yaml";

export const $lib = createTypeSpecLibrary({
  name: "foundry-openapi",
  diagnostics: {
    "version-not-found": {
      severity: "error",
      messages: { default: "The requested Foundry OpenAPI version was not found." },
    },
  },
  emitter: {
    options: {
      type: "object",
      additionalProperties: false,
      properties: {
        "api-version": { type: "string", nullable: true },
      },
    },
  },
});

export async function $onEmit({ program, options, emitterOutputDir }) {
  const version = options["api-version"] ?? "v1";
  const services = await getOpenAPI3(program, { "openapi-versions": ["3.2.0"] });
  const service = services.find(
    ({ service }) => getNamespaceFullName(service.type) === "Azure.AI.Projects",
  );
  const result = service?.versioned && service.versions.find((item) => item.version === version);
  if (!result) {
    $lib.reportDiagnostic(program, {
      code: "version-not-found",
      target: service?.service.type ?? program.getGlobalNamespaceType(),
    });
    return;
  }

  program.reportDiagnostics(result.diagnostics);
  if (program.hasError() || program.compilerOptions.dryRun) return;

  const { document } = result;
  // OpenAPI includes the full version enum as an unreachable schema.
  const versions = document.components?.schemas?.Versions;
  if (version !== "virtual-private-preview" && Array.isArray(versions?.enum)) {
    versions.enum = versions.enum.filter((value) => value !== "virtual-private-preview");
  }

  // Keep the ordering and formatting of the standard OpenAPI3 emitter.
  document.paths = sortKeys(document.paths);
  if (document.components?.schemas)
    document.components.schemas = sortKeys(document.components.schemas);
  if (document.components?.parameters)
    document.components.parameters = sortKeys(document.components.parameters);

  const path = resolvePath(emitterOutputDir, "openapi3", version, "microsoft-foundry-openapi3");
  await emitFile(program, {
    path: `${path}.json`,
    content: JSON.stringify(document, null, 2) + "\n",
  });
  await emitFile(program, {
    path: `${path}.yaml`,
    content: stringify(document, {
      singleQuote: true,
      aliasDuplicateObjects: false,
      lineWidth: 0,
      compat: "yaml-1.1",
    }),
  });
}

function sortKeys(value) {
  return Object.fromEntries(
    Object.keys(value)
      .sort()
      .map((key) => [key, value[key]]),
  );
}
