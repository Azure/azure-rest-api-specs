import { describe, expect, it } from "vitest";
import {
  parseProjectReviewTables,
  projectReviewMarker,
  reviewProject,
  type ProjectNamespaceResult,
  type ProjectReviewTable,
} from "../../src/package-name-approval/project-reviews.ts";

const project: ProjectNamespaceResult = {
  typespecPath: "specification/ai-foundry/data-plane/Foundry/src/responses",
  namespacesFound: { dotnet: "Azure.AI.Responses" },
  namespaces: {},
  allConfiguredPackageNames: { dotnet: "Azure.AI.Responses" },
  allConfiguredNamespaces: {},
  formatResults: [],
  isMgmt: false,
  isDataPlane: true,
};
const approved: ProjectReviewTable = new Map([
  ["dotnet", { namespace: "Azure.AI.Responses", status: "✅ Approved by reviewer" }],
  ["python", { namespace: null, status: "✅ Approved by reviewer" }],
]);

describe("project reviews", () => {
  it("preserves approved configured and unconfigured language rows", () => {
    expect(reviewProject(project, ["dotnet", "python"], approved).pendingLanguages).toEqual([]);
  });

  it("resets naming alignment within the changed project, not another project's rows", () => {
    const changed = { ...project, namespacesFound: { dotnet: "Azure.AI.NewResponses" } };
    expect(reviewProject(changed, ["dotnet", "python"], approved).resetLanguages).toEqual([
      "dotnet",
      "python",
    ]);
    expect(reviewProject(project, ["dotnet", "python"], approved).pendingLanguages).toEqual([]);
  });

  it("requires newly configured languages without resetting unchanged approved names", () => {
    const configured = {
      ...project,
      namespacesFound: { ...project.namespacesFound, python: "azure-ai-responses" },
    };
    const result = reviewProject(configured, ["dotnet", "python"], approved);
    expect(result.pendingLanguages).toEqual(["python"]);
    expect(result.preservedApprovals.has("dotnet")).toBe(true);
  });

  it("does not grant a newly required language an existing language's approval", () => {
    expect(reviewProject(project, ["dotnet", "python", "java"], approved).pendingLanguages).toEqual(
      ["java"],
    );
  });

  it("keeps identical names in different paths separate, regardless of table order", () => {
    const otherPath = `${project.typespecPath}-renamed`;
    const body = [
      projectReviewMarker(otherPath),
      "| dotnet | `Azure.AI.Responses` | — | — | ⏳ Pending | reviewer |",
      projectReviewMarker(project.typespecPath),
      "| dotnet | `Azure.AI.Responses` | — | — | ✅ Approved by reviewer | reviewer |",
      "| python | _(not yet configured)_ | — | — | ✅ Approved by reviewer | reviewer |",
    ].join("\n");
    const previous = parseProjectReviewTables(body);
    expect(
      reviewProject(project, ["dotnet", "python"], previous.get(project.typespecPath))
        .pendingLanguages,
    ).toEqual([]);
    expect(
      reviewProject({ ...project, typespecPath: otherPath }, ["dotnet"], previous.get(otherPath))
        .pendingLanguages,
    ).toEqual(["dotnet"]);
    expect(reviewProject(project, ["dotnet"], previous.get("new-path")).pendingLanguages).toEqual([
      "dotnet",
    ]);
  });

  it("rejects ambiguous duplicate project identities", () => {
    expect(() =>
      parseProjectReviewTables(
        [projectReviewMarker(project.typespecPath), projectReviewMarker(project.typespecPath)].join(
          "\n",
        ),
      ),
    ).toThrow("Duplicate package-name review project");
  });
});
