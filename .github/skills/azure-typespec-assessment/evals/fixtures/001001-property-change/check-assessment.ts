import assert from "node:assert/strict";
import { readFileSync } from "node:fs";

const dimension = process.argv[2];
const input = process.argv[3] === "-" ? 0 : (process.argv[3] ?? "assessment-work/assessment.json");
const assessment = JSON.parse(readFileSync(input, "utf8"));

switch (dimension) {
  case "semantic": {
    const result = assessment.dimensions?.semantic;
    assert.equal(result?.status, "assessed");
    const facts = result.items.flatMap((item) => item.changeFacts ?? []);
    const has = (name, action) =>
      facts.some(
        (fact) =>
          (fact.qualifiedName === name || fact.qualifiedName?.endsWith(`.${name}`)) &&
          fact.action === action,
      );
    assert.ok(has("EmployeeProperties.age", "remove"), "Missing age removal");
    assert.ok(has("EmployeeProperties.city", "add"), "Missing city addition");
    break;
  }
  case "rest": {
    const result = assessment.dimensions?.rest;
    assert.equal(result?.status, "failed");
    assert.equal(result.coverage, "complete");
    assert.ok(
      Array.isArray(result.findings) &&
        result.findings.some(
          (finding) =>
            finding.rule === "serialized-property-removed" &&
            finding.contractChange?.location?.endsWith(".properties.age"),
        ),
      "Missing REST age-removal finding",
    );
    break;
  }
  case "downstream": {
    const result = assessment.dimensions?.downstream;
    assert.equal(result?.status, "failed");
    assert.equal(result.coverage, "complete");
    assert.ok(
      Array.isArray(result.findings) &&
        result.findings.some((finding) => {
          if (
            finding.rule !== "model-property-removed" ||
            finding.crossLanguageDefinitionId !== "Microsoft.Widget.EmployeeProperties"
          ) {
            return false;
          }
          const model = (role) =>
            finding.evidence?.find(
              (evidence) =>
                evidence.comparisonRole === role &&
                evidence.factKind === "model" &&
                evidence.crossLanguageDefinitionId === finding.crossLanguageDefinitionId,
            );
          const before = model("baseline");
          const after = model("target");
          return (
            before?.properties?.some((property) => property.name === "age") &&
            Array.isArray(after?.properties) &&
            !after.properties.some((property) => property.name === "age")
          );
        }),
      "Missing SDK model age-removal finding",
    );
    break;
  }
  case "documentQuality": {
    const result = assessment.dimensions?.documentQuality;
    assert.equal(result?.status, "not-applicable");
    assert.ok(Array.isArray(result.findings));
    assert.equal(result.findings.length, 0);
    assert.equal(result.coverage?.declarationCount, 0);
    break;
  }
  default:
    throw new Error(`Unknown assessment dimension: ${dimension}`);
}