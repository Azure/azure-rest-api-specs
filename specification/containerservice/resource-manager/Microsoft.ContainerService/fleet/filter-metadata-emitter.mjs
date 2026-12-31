import { emitFile, listServices, resolvePath } from "@typespec/compiler";
import { unsafe_mutateSubgraphWithNamespace } from "@typespec/compiler/experimental";
import { getVersioningMutators } from "@typespec/versioning";
import { getAllServicesAtAllVersions, resolveAutorestOptions } from "@azure-tools/typespec-autorest";

// AutoRest prunes unused definitions from its normal output. Run its schema
// emitter in memory with pruning disabled, then retain only filter definitions.
export async function $onEmit({ program }) {
  const service = listServices(program)[0];
  const versioning = getVersioningMutators(program, service.type);
  if (versioning?.kind !== "versioned" || program.hasError()) return;

  const autorestOptions = program.compilerOptions.options?.["@azure-tools/typespec-autorest"] ?? {};
  const { "emitter-output-dir": emitterOutputDir, ...options } = autorestOptions;
  const resolved = resolveAutorestOptions(program, emitterOutputDir ?? program.projectRoot, {
    ...options,
    "omit-unreachable-types": false,
  });
  const fullService = (await getAllServicesAtAllVersions(program, resolved))[0];
  const definitionsByVersion = new Map(fullService.versions.map(({ version, document }) => [
    version,
    document.definitions,
  ]));

  for (const { version: apiVersion, mutator } of versioning.snapshots) {
    const version = apiVersion.value;
    const projected = unsafe_mutateSubgraphWithNamespace(program, [mutator], service.type).type;
    const file = resolvePath(
      program.projectRoot,
      version.includes("preview") ? "preview" : "stable",
      version,
      "fleets.json",
    );
    const document = JSON.parse((await program.host.readFile(file)).text);
    const fullDefinitions = definitionsByVersion.get(version);
    for (const parameter of Object.values(document.parameters ?? {})) {
      const metadata = parameter["x-fleet-filter"];
      if (!metadata) continue;

      const fields = projected.models.get(metadata.fieldModel);
      if (!fields || fields.properties.size === 0) {
        delete parameter["x-fleet-filter"];
        continue;
      }
      const keys = projected.enums.get(metadata.keyEnum);
      if (!keys || !fullDefinitions?.[metadata.keyEnum] || !fullDefinitions[metadata.operatorEnum]) {
        throw new Error(`Missing filter enum definitions in ${version}: ${metadata.keyEnum}, ${metadata.operatorEnum}`);
      }
      const valueSchemas = {};
      for (const key of keys.members.values()) {
        const field = fields.properties.get(key.value);
        if (!field) throw new Error(`Missing value type for filter key ${key.value} in ${version}`);
        // String values need no override; they are the default for filter keys.
        if (field.type.kind !== "Scalar" || field.type.name !== "string") {
          valueSchemas[key.name] = { $ref: `#/definitions/${field.type.name}` };
        }
      }
      if (keys.members.size !== fields.properties.size) {
        throw new Error(`Filter key and value type counts differ in ${version}: ${metadata.keyEnum}`);
      }

      document.definitions[metadata.keyEnum] = fullDefinitions[metadata.keyEnum];
      document.definitions[metadata.operatorEnum] = fullDefinitions[metadata.operatorEnum];
      parameter["x-fleet-filter"] = {
        keys: { $ref: `#/definitions/${metadata.keyEnum}` },
        operator: { $ref: `#/definitions/${metadata.operatorEnum}` },
        ...(Object.keys(valueSchemas).length ? { valueSchemas } : {}),
      };
    }
    await emitFile(program, { path: file, content: `${JSON.stringify(document, null, 2)}\n` });
  }
}
