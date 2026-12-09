import { readdir } from "node:fs/promises";
import { fileURLToPath } from "node:url";
import { compile, NodeHost } from "@typespec/compiler";
import { getHttpService } from "@typespec/http";
import { beforeAll, describe, expect, it } from "vitest";

const samplesDir = fileURLToPath(new URL("../samples/", import.meta.url));

const sampleFiles = (await readdir(samplesDir)).filter((file) => file.endsWith(".tsp"));

describe("samples", () => {
  it("has at least one sample", () => {
    expect(sampleFiles.length).toBeGreaterThan(0);
  });

  describe("specialized job contracts", () => {
    let operations: ReturnType<typeof getHttpService>[0]["operations"];

    beforeAll(async () => {
      const program = await compile(NodeHost, `${samplesDir}specialized-jobs.tsp`, {
        noEmit: true,
      });
      expect(program.diagnostics.filter((diagnostic) => diagnostic.severity === "error")).toEqual(
        [],
      );
      const namespace = program.getGlobalNamespaceType().namespaces.get("SpecializedJobsSample")!;
      const [service, diagnostics] = getHttpService(program, namespace);
      expect(diagnostics).toEqual([]);
      operations = service.operations;
    });

    it.each([
      ["create", "put", 201],
      ["submit", "post", 201],
      ["get", "get", 200],
      ["cancel", "post", 202],
      ["delete", "delete", 202],
    ] as const)(
      "preserves custom %s parameters and responses in stable and preview templates",
      (name, verb, status) => {
        for (const suffix of ["", "Preview"]) {
          const operation = operations.find(
            (operation) => operation.operation.name === `${name}${suffix}`,
          )!;
          expect(operation.verb).toBe(verb);
          expect(operation.responses.some((response) => response.statusCodes === status)).toBe(
            true,
          );
          const parameters = operation.parameters.parameters;
          expect(
            parameters
              .filter((parameter) => parameter.type === "path")
              .map((parameter) => parameter.name),
          ).toEqual(["owner", "name"]);
          expect(
            parameters.some((parameter) => parameter.name.toLowerCase() === "operation-id"),
          ).toBe(false);
          if (name === "create" || name === "submit") {
            expect(operation.parameters.body?.property?.name).toBe("payload");
          }
          expect(
            operation.responses.some(
              (response) => response.type.kind === "Model" && response.type.name === "JobError",
            ),
          ).toBe(true);
          const preview = parameters.find((parameter) => parameter.name === "Foundry-Features");
          if (suffix) {
            expect(preview?.param.optional).toBe(false);
          } else {
            expect(preview).toBeUndefined();
          }
        }
      },
    );
  });

  it("preserves versioned routes, custom body parameters, and service-selected errors", async () => {
    const program = await compile(NodeHost, `${samplesDir}versioned-resources.tsp`, {
      noEmit: true,
    });
    expect(program.diagnostics.filter((diagnostic) => diagnostic.severity === "error")).toEqual([]);
    const namespace = program.getGlobalNamespaceType().namespaces.get("VersionedResourcesSample")!;
    const [service, diagnostics] = getHttpService(program, namespace);
    expect(diagnostics).toEqual([]);
    const update = service.operations.find(
      (operation) => operation.operation.name === "createOrUpdateVersion",
    )!;
    expect(update.path).toBe("/widgets/{widgetName}/versions/{version}");
    expect(update.parameters.body?.property?.name).toBe("widget");
    expect(update.parameters.body?.contentTypes).toEqual(["application/merge-patch+json"]);
    for (const operation of service.operations) {
      expect(
        operation.responses.some(
          (response) => response.type.kind === "Model" && response.type.name === "WidgetError",
        ),
      ).toBe(true);
    }
  });

  it.each(sampleFiles)("%s compiles without errors", async (file) => {
    const program = await compile(NodeHost, `${samplesDir}${file}`, { noEmit: true });
    const errors = program.diagnostics.filter((diagnostic) => diagnostic.severity === "error");
    expect(errors).toEqual([]);
  });
});
