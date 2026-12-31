import { assert, test, vi } from "vitest";
import fs from "node:fs";
import path from "node:path";
import { spawnSync } from "node:child_process";
import { fileURLToPath } from "node:url";
import {
  verifyAssessmentRuntime,
  verifyRuntimePhaseProvenance,
} from "../scripts/assessment-runtime.ts";
import { buildAgentWorkspace } from "../scripts/build-agent-workspace.ts";
import { finalizeAssessment } from "../scripts/finalize-assessment.ts";
import { readJson, readJsonObject, writeJson } from "../scripts/cli.ts";
import {
  materializeSourceReviews,
  materializeAssessmentResults,
  validateCompactDecisions,
} from "../scripts/materialize-assessment-results.ts";
import { readWorkflowState, transitionWorkflowState } from "../scripts/workflow-state.ts";

type CatalogScore = import("../scripts/agent-decisions.schema.js").CatalogScore;

type FetchedDocument = import("../scripts/agent-decisions.schema.js").FetchedDocument;

type AssessmentJudgment =
  import("../scripts/assessment-judgment.schema.js").TypeSpecAssessmentJudgment;

type ComplianceSearchEvidence =
  import("../scripts/compliance-search-evidence.schema.js").TypeSpecAzureGuidelinesSearchEvidence;

type AssessmentModelInput = import("../scripts/runtime-types.ts").AssessmentModelInput;

type TestAgentDecisions = {
  catalogScores: CatalogScore[];
  fetchedDocuments: FetchedDocument[];
  overallConfidence: "high" | "medium" | "low";
  [key: string]: unknown;
};

function fixture({
  inference = false,
  pipelineVersion,
  assessmentMode,
}: { inference?: boolean; pipelineVersion?: 2; assessmentMode?: "full" | "fast" } = {}) {
  const work = fs.mkdtempSync(path.join(process.cwd(), ".materializer & ' test-"));
  writeJson(path.join(work, "preparation-manifest.json"), {
    schemaVersion: 1,
    ...(assessmentMode ? { assessmentMode } : {}),
    repository: { remoteUrl: "https://github.com/Azure/azure-rest-api-specs" },
    comparison: {
      mergeBaseCommit: "base",
      headCommit: "head",
      baseRef: "main",
      workingTree: { staged: false, unstaged: false, untracked: false },
    },
    projects: [],
    blockers: [],
    changedFiles: [],
  });
  writeJson(path.join(work, "source", "source-index.json"), {
    sourceChanges: [],
  });
  writeJson(path.join(work, "dimensions", "semantic-intents-input.json"), {
    status: "ready",
    reviewUnits: [],
    facts: {},
    blockers: [],
  });
  writeJson(path.join(work, "dimensions", "rest-breaking-input.json"), {
    status: "ready",
    candidates: [],
    facts: {},
    blockers: [],
  });
  writeJson(path.join(work, "dimensions", "downstream-breaking-input.json"), {
    status: "ready",
    candidates: [],
    facts: {},
    blockers: [],
  });
  writeJson(path.join(work, "dimensions", "document-quality-input.json"), {
    schemaVersion: 4,
    status: "ready",
    reviewUnits: [],
    blockers: [],
  });
  writeJson(path.join(work, "model-input.json"), {
    schemaVersion: 2,
    ...(assessmentMode ? { assessmentMode } : {}),
    ...(pipelineVersion === 2 ? { pipelineVersion } : {}),
    context: {
      sourceComparison: {
        baseCommit: "base",
        headCommit: "head",
        baseRef: "main",
        workingTree: { staged: false, unstaged: false, untracked: false },
      },
      projects: [],
    },
    artifactReferences: {
      sourceIndex: "source/source-index.json",
      semanticReviewUnits: "dimensions/semantic-intents-input.json",
      restCandidates: "dimensions/rest-breaking-input.json",
      downstreamCandidates: "dimensions/downstream-breaking-input.json",
    },
    evidenceSets: {},
    facts: {},
    semanticReviewUnits: [],
    restCandidates: [],
    downstreamCandidates: [],
    ...(pipelineVersion === 2 ? {} : { sourceReviewDeclarations: [], sourceReviewRequests: [] }),
    complianceSearchRequests: [],
    inferenceRequests: inference
      ? [
          {
            requestId: "inference-request-1",
            reviewUnitId: "semantic-1",
            sourceChangeId: "source-1",
            hunkId: "hunk-1",
            relatedOperationIds: [],
            allowedDimensions: ["rest"],
          },
        ]
      : [],
    blockers: [],
  });
  buildAgentWorkspace({ work });
  return work;
}

function verifyZeroBreakingCompletion(assessmentMode: "full" | "fast") {
  const work = fixture({ pipelineVersion: 2, assessmentMode });
  try {
    const model = readJson(path.join(work, "model-input.json")) as AssessmentModelInput;
    model.restCandidates = [{ id: "rest-rejected", evidenceSetId: "evidence-rejected" }];
    model.evidenceSets = {
      "evidence-rejected": {
        sourceChangeIds: [],
        hunkIds: [],
        declarationIds: [],
        evidenceFactIds: [],
      },
    };
    writeJson(path.join(work, "model-input.json"), model);
    writeJson(path.join(work, "dimensions", "rest-breaking-input.json"), {
      status: "ready",
      facts: {},
      blockers: [],
      candidates: [
        {
          id: "rest-rejected",
          rule: "operation-removed",
          defaultSeverity: "high",
          actual: "Removed.",
          expected: "Preserved.",
          sourceChangeIds: [],
          hunkIds: [],
          declarationIds: [],
          evidenceFactIds: [],
          operationIds: ["Example_Get"],
          reviewRequired: true,
          contractChange: { rule: "operation-removed" },
        },
      ],
    });
    buildAgentWorkspace({ work });
    const decisions = completedDecisions(work);
    decisions.restDecisions = [
      { candidateId: "rest-rejected", decision: "reject", rationale: "No confirmed breaking." },
    ];
    assert.equal(decisions.schemaVersion, 2);
    assert.equal("sourceReviews" in decisions, false);
    writeJson(path.join(work, "agent-workspace", "agent-decisions.json"), decisions);
    const result = materializeAssessmentResults({ work });
    assert.equal(result.status, "ready-for-finalization");
    assert.equal(result.sourceAssociationRequired, false);
    assert.equal(result.itemCount, 0);
    assert.equal(result.guidelineEvidencePath === null, assessmentMode === "fast");
    const judgment = readJson(result.judgmentPath) as AssessmentJudgment;
    assert.equal(judgment.pipelineVersion, 2);
    assert.equal("sourceReview" in judgment.restDecisions[0], false);
    const state = readJson(path.join(work, "workflow-state.json")) as {
      state: string;
      judgmentArtifactHashes: Record<string, string>;
    };
    assert.equal(state.state, "ready-for-finalization");
    assert.ok(state.judgmentArtifactHashes["assessment-judgment.json"]);
    assert.equal(
      (readJson(path.join(work, "source-association.json")) as { status: string }).status,
      "not-applicable",
    );
    const finalized = finalizeAssessment({ work });
    assert.equal(fs.existsSync(finalized.reportPath), true);
    const assessment = readJsonObject(finalized.assessmentPath);
    assert.equal(assessment.assessmentMode, assessmentMode);
    const runtime = verifyAssessmentRuntime(work, import.meta.url);
    const provenance = verifyRuntimePhaseProvenance(work, "materialization", runtime);
    assert.ok(provenance.outputHashes["assessment-judgment.json"]);
    assert.equal(
      Boolean(provenance.outputHashes["compliance-search-evidence.json"]),
      assessmentMode === "full",
    );
    if (assessmentMode === "fast") {
      const state = readWorkflowState(work);
      assert.ok(state?.runtimePhases?.materialization);
      delete state.runtimePhases.materialization.outputHashes["assessment-judgment.json"];
      writeJson(path.join(work, "workflow-state.json"), state);
      assert.throws(() => finalizeAssessment({ work }), /materialization runtime provenance/);
    }
  } finally {
    fs.rmSync(work, { recursive: true, force: true });
  }
}

void test.each(["full", "fast"] as const)(
  "materializes and freezes judgment without source decisions in pipeline 2 (%s)",
  verifyZeroBreakingCompletion,
);

void test("judgment schema requires source reviews only for the legacy pipeline", () => {
  const schema = readJsonObject(
    fileURLToPath(new URL("../scripts/assessment-judgment.schema.json", import.meta.url)),
  ) as {
    $defs: { decisions: { items: { required: string[] } } };
    if: unknown;
    then: unknown;
  };
  assert.notInclude(schema.$defs.decisions.items.required, "sourceReview");
  assert.deepEqual(schema.if, { not: { required: ["pipelineVersion"] } });
  assert.deepEqual(schema.then, {
    properties: {
      restDecisions: { items: { required: ["sourceReview"] } },
      downstreamDecisions: { items: { required: ["sourceReview"] } },
    },
  });
});

function completedDecisions(work: string) {
  const decisions = readJson(
    path.join(work, "agent-workspace", "agent-decisions.draft.json"),
  ) as TestAgentDecisions;
  decisions.catalogScores = decisions.catalogScores.map((score) => ({
    ...score,
    rationale: "No changed semantic intent requires this document.",
  }));
  decisions.fetchedDocuments = decisions.catalogScores.slice(0, 4).map(({ catalogId }) => ({
    catalogId,
    retrievedAt: "2026-09-18T00:00:00.000Z",
    contentHash: `sha256:${"0".repeat(64)}`,
    bytes: 0,
    guidance: [],
    noRelevantGuidance: true,
  }));
  decisions.overallConfidence = "high";
  return decisions;
}

void test("materializes guideline evidence and judgment without inference", () => {
  const work = fixture();
  try {
    writeJson(path.join(work, "agent-workspace", "agent-decisions.json"), completedDecisions(work));
    const result = materializeAssessmentResults({ work });
    assert.equal(result.inferencePath, null);
    assert.equal(fs.existsSync(path.join(work, "compliance-search-evidence.json")), true);
    const judgment = readJson(result.judgmentPath) as AssessmentJudgment;
    assert.equal(judgment.schemaVersion, 1);
    assert.deepEqual(judgment.complianceDecisions, []);
    const evidence = readJson(
      path.join(work, "compliance-search-evidence.json"),
    ) as ComplianceSearchEvidence;
    assert.lengthOf(evidence.catalogRanking, 0);
    assert.lengthOf(evidence.rankedDocuments, 0);
    assert.equal(evidence.inputAccounting.catalogEntriesScored, 0);
    assert.equal(
      JSON.stringify(readJson(path.join(work, "workflow-state.json"))).includes("guideline"),
      true,
    );
    const runtime = verifyAssessmentRuntime(
      work,
      new URL("../scripts/materialize-assessment-results.ts", import.meta.url).href,
    );
    const provenance = verifyRuntimePhaseProvenance(work, "materialization", runtime);
    assert.deepEqual(provenance.runtime, runtime);
    assert.deepEqual(Object.keys(provenance.outputHashes), [
      "assessment-judgment.json",
      "compliance-search-evidence.json",
    ]);
    assert.deepEqual(readWorkflowState(work)?.runtimePhases?.materialization, provenance);
  } finally {
    fs.rmSync(work, { recursive: true, force: true });
  }
});

void test("the indexed materialization command runs the pinned script with Windows-safe arguments", () => {
  const work = fixture();
  try {
    const { index } = buildAgentWorkspace({ work });
    writeJson(path.join(work, "agent-workspace", "agent-decisions.json"), completedDecisions(work));
    const { executable, args } = index.materialization.command;
    const result = spawnSync(executable, args, { encoding: "utf8", shell: false });
    assert.equal(result.status, 0, result.stderr);
    assert.ok(fs.existsSync(path.join(work, "assessment-judgment.json")));
    assert.ok(readWorkflowState(work)?.runtimePhases?.materialization);
  } finally {
    fs.rmSync(work, { recursive: true, force: true });
  }
});

void test("materialization rejects a mismatched runtime before changing existing output or decisions", () => {
  const work = fixture();
  try {
    const { index, indexPath } = buildAgentWorkspace({ work });
    const decisionsPath = path.join(work, "agent-workspace", "agent-decisions.json");
    writeJson(decisionsPath, completedDecisions(work));
    const judgmentPath = path.join(work, "assessment-judgment.json");
    fs.writeFileSync(judgmentPath, "existing output");
    const decisions = fs.readFileSync(decisionsPath, "utf8");
    for (const runtime of [
      { ...index.runtime, root: path.join(work, "other-runtime") },
      { ...index.runtime, fingerprint: `sha256:${"0".repeat(64)}` },
    ]) {
      writeJson(indexPath, { ...index, runtime });
      assert.throws(
        () => materializeAssessmentResults({ work }),
        /Assessment runtime tooling error/,
      );
      assert.equal(fs.readFileSync(judgmentPath, "utf8"), "existing output");
      assert.equal(fs.readFileSync(decisionsPath, "utf8"), decisions);
      assert.equal(
        (readWorkflowState(work)?.failure as { code: string } | undefined)?.code,
        "runtime-tooling-error",
      );
      assert.isUndefined(readWorkflowState(work)?.runtimePhases?.materialization);
    }
  } finally {
    fs.rmSync(work, { recursive: true, force: true });
  }
});

void test("rejects unknown fields in compact decisions", () => {
  assert.throws(
    () =>
      validateCompactDecisions({
        schemaVersion: 1,
        semanticSummaries: [],
        restDecisions: [],
        downstreamDecisions: [],
        catalogScores: [],
        fetchedDocuments: [],
        failedRetrievals: [],
        searchBlockers: [],
        complianceJudgments: [],
        overallConfidence: "high",
        blockers: [],
        complianceDecisions: [],
      }),
    /unknown fields: complianceDecisions/,
  );
});

void test("rejects changed canonical input before materialization", () => {
  const work = fixture();
  try {
    writeJson(path.join(work, "agent-workspace", "agent-decisions.json"), completedDecisions(work));
    const input = readJson(path.join(work, "model-input.json")) as AssessmentModelInput;
    (input.blockers as unknown[]).push("changed");
    writeJson(path.join(work, "model-input.json"), input);
    assert.throws(
      () => materializeAssessmentResults({ work }),
      /Canonical assessment inputs changed/,
    );
  } finally {
    fs.rmSync(work, { recursive: true, force: true });
  }
});

void test("source review materialization enforces deterministic selection outcomes", () => {
  const sourceChanges = [
    {
      id: "source-1",
      path: "main.tsp",
      status: "modified",
      origins: [],
      hunks: [],
      declarations: [
        {
          id: "declaration-1",
          kind: "model",
          qualifiedName: "Service.Request",
          decorators: [],
          versionedMembers: [],
          hunkIds: ["hunk-1"],
          source: { revision: "current", startLine: 10, endLine: 14 },
        },
        {
          id: "declaration-2",
          kind: "operation",
          qualifiedName: "Service.create",
          decorators: [],
          versionedMembers: [],
          hunkIds: ["hunk-1"],
          source: { revision: "current", startLine: 16, endLine: 18 },
        },
      ],
    },
  ] as import("../scripts/runtime-types.ts").SourceChange[];
  const modelInput = {
    sourceReviewDeclarations: [
      {
        declarationId: "declaration-1",
        sourceChangeId: "source-1",
        qualifiedName: "Service.Request",
        kind: "model",
        revision: "current",
        startLine: 10,
        endLine: 14,
        hunkIds: ["hunk-1"],
      },
      {
        declarationId: "declaration-2",
        sourceChangeId: "source-1",
        qualifiedName: "Service.create",
        kind: "operation",
        revision: "current",
        startLine: 16,
        endLine: 18,
        hunkIds: ["hunk-1"],
      },
    ],
    sourceReviewRequests: [
      {
        candidateId: "rest-1",
        dimension: "rest",
        evidenceSetId: "evidence-1",
        deterministicStatus: "associated",
        deterministicDeclarationIds: ["declaration-1"],
        availableDeclarationIds: ["declaration-1", "declaration-2"],
        sourceChangeIds: ["source-1"],
        hunkIds: ["hunk-1"],
      },
    ],
  } as AssessmentModelInput;
  const decisions = [
    {
      candidateId: "rest-1",
      decision: "approve" as const,
      severity: "high" as const,
      rationale: "Breaking.",
    },
  ];

  const kept = materializeSourceReviews(
    [
      {
        candidateId: "rest-1",
        outcome: "keep",
        selectedDeclarationIds: ["declaration-1"],
        rationale: "The deterministic request model is complete.",
      },
    ],
    decisions,
    modelInput,
    [],
    sourceChanges,
  );
  assert.deepEqual(
    kept.get("rest-1")?.selectedDeclarations.map((item) => item.qualifiedName),
    ["Service.Request"],
  );

  const refined = materializeSourceReviews(
    [
      {
        candidateId: "rest-1",
        outcome: "refine",
        selectedDeclarationIds: ["declaration-1", "declaration-2"],
        rationale: "The operation makes the request model use clear.",
      },
    ],
    decisions,
    modelInput,
    [],
    sourceChanges,
  );
  assert.equal(refined.get("rest-1")?.selectedDeclarations.length, 2);

  assert.throws(
    () =>
      materializeSourceReviews(
        [
          {
            candidateId: "rest-1",
            outcome: "associate",
            selectedDeclarationIds: ["declaration-2"],
            rationale: "Invalid replacement.",
          },
        ],
        decisions,
        modelInput,
        [],
        sourceChanges,
      ),
    /must use refine/,
  );
  assert.throws(
    () =>
      materializeSourceReviews(
        [
          {
            candidateId: "rest-1",
            outcome: "keep",
            selectedDeclarationIds: ["declaration-2"],
            rationale: "Wrong deterministic set.",
          },
        ],
        decisions,
        modelInput,
        [],
        sourceChanges,
      ),
    /deterministic proposal coverage mismatch/,
  );
});

function verifyBreakingCompletion(assessmentMode: "full" | "fast") {
  const work = fixture({ pipelineVersion: 2, assessmentMode });
  try {
    fs.rmSync(path.join(work, "dimensions", "document-quality-input.json"), { force: true });
    writeJson(path.join(work, "source", "source-index.json"), {
      sourceChanges: [
        {
          id: "source-1",
          path: "specification/contoso/main.tsp",
          hunks: [
            {
              id: "hunk-1",
              oldStart: 1,
              oldLines: 2,
              newStart: 1,
              newLines: 4,
              header: "@@ -1,2 +1,4 @@",
              lines: [" model Widget {", "+  requiredTag: string;", " }"],
            },
          ],
          declarations: [
            {
              id: "decl-widget",
              kind: "model",
              name: "Widget",
              qualifiedName: "Contoso.Widget",
              decorators: [],
              versionedMembers: [],
              hunkIds: ["hunk-1"],
              source: {
                revision: "current",
                startLine: 1,
                endLine: 4,
                link: "https://github.com/Azure/azure-rest-api-specs/blob/head/specification/contoso/main.tsp#L1-L4",
              },
              sourceSnippet: {
                startLine: 1,
                endLine: 4,
                lines: ["model Widget {", "  requiredTag: string;", "}"],
                truncated: false,
              },
            },
          ],
        },
      ],
    });
    writeJson(path.join(work, "dimensions", "semantic-intents-input.json"), {
      status: "ready",
      facts: {},
      reviewUnits: [
        {
          id: "semantic-1",
          action: "modify",
          sourceChangeIds: ["source-1"],
          hunkIds: ["hunk-1"],
          operationIds: [],
        },
      ],
      blockers: [],
    });
    writeJson(path.join(work, "dimensions", "compliance-search-requests.json"), {
      schemaVersion: 1,
      requests:
        assessmentMode === "fast"
          ? []
          : [
              {
                requestId: "compliance-1",
                reviewUnitId: "semantic-1",
                sourceChangeIds: ["source-1"],
                hunkIds: ["hunk-1"],
                declarationIds: [],
                queryProfile: { servicePlane: "data-plane" },
              },
            ],
    });
    const opFact = {
      id: "fact-op-target",
      projectId: "project-1",
      comparisonRole: "target",
      operationId: "Widgets_Create",
      method: "put",
      path: "/widgets/{name}",
      parameters: [],
      request: {
        kind: "body",
        schema: {
          kind: "object",
          reference: "#/definitions/Contoso.Widget",
          properties: [
            { name: "requiredTag", required: true, schema: { kind: "string", type: "string" } },
          ],
        },
      },
      responses: [],
    };
    writeJson(path.join(work, "dimensions", "rest-breaking-input.json"), {
      status: "ready",
      facts: { "fact-op-target": opFact },
      candidates: [
        {
          id: "rest-1",
          projectId: "project-1",
          rule: "property-required",
          defaultSeverity: "high",
          actual: "Request property requiredTag became required.",
          expected: "Keep request properties optional.",
          contractChange: { rule: "property-required", location: "request body.requiredTag" },
          operationIds: ["Widgets_Create"],
          sourceChangeIds: ["source-1"],
          declarationIds: ["decl-widget"],
          hunkIds: ["hunk-1"],
          evidenceFactIds: ["fact-op-target"],
          reviewRequired: true,
        },
      ],
      blockers: [],
    });
    const model = readJson(path.join(work, "model-input.json")) as Record<string, unknown>;
    model.artifactReferences = {
      ...(model.artifactReferences as Record<string, unknown>),
      complianceSearchRequests: "dimensions/compliance-search-requests.json",
    };
    model.facts = { "fact-op-target": opFact };
    model.evidenceSets = {
      "evidence-1": {
        sourceChangeIds: ["source-1"],
        hunkIds: ["hunk-1"],
        declarationIds: ["decl-widget"],
        declarationCount: 1,
        evidenceFactIds: ["fact-op-target"],
      },
    };
    model.semanticReviewUnits = [{ reviewUnitId: "semantic-1", evidenceSetId: "evidence-1" }];
    model.complianceSearchRequests =
      assessmentMode === "fast"
        ? []
        : [
            {
              requestId: "compliance-1",
              reviewUnitId: "semantic-1",
              evidenceSetId: "evidence-1",
            },
          ];
    model.restCandidates = [
      {
        id: "rest-1",
        operationIds: ["Widgets_Create"],
        evidenceSetId: "evidence-1",
      },
    ];
    writeJson(path.join(work, "model-input.json"), model);

    buildAgentWorkspace({ work });
    const decisions = completedDecisions(work) as Record<string, unknown>;
    decisions.semanticSummaries = [
      {
        reviewUnitId: "semantic-1",
        title: "Require requiredTag on Widget",
        summary: "Makes requiredTag mandatory on Widget.",
      },
    ];
    decisions.complianceJudgments =
      assessmentMode === "fast"
        ? []
        : [
            {
              reviewUnitId: "semantic-1",
              applicableGuidance: [],
              declarationNames: [],
              decision: "no-applicable-guidance",
              actual: "Updates Widget request properties.",
              rationale: "No applicable guidance.",
            },
          ];
    decisions.restDecisions = [
      {
        candidateId: "rest-1",
        decision: "approve",
        severity: "high",
        rationale: "Existing callers omitting requiredTag fail validation.",
      },
    ];
    writeJson(path.join(work, "agent-workspace", "agent-decisions.json"), decisions);

    const step2a = materializeAssessmentResults({ work });
    assert.equal(step2a.status, "awaiting-source-association");
    assert.equal(step2a.sourceAssociationRequired, true);
    assert.equal(step2a.itemCount, 1);
    assert.equal(step2a.guidelineEvidencePath === null, assessmentMode === "fast");
    assert.throws(() => finalizeAssessment({ work }), /Source association is incomplete/);
    assert.equal(readWorkflowState(work)?.state, "awaiting-source-association");
    const frozenBefore = fs.readFileSync(path.join(work, "assessment-judgment.json"), "utf8");

    const saInput = readJson(
      path.join(work, "agent-workspace", "source-association-input.json"),
    ) as {
      judgmentHash: string;
      sourceIndexHash: string;
      items: Array<{ id: string; proposal: { declarationIds: string[] } }>;
    };
    writeJson(path.join(work, "agent-workspace", "source-association-decisions.json"), {
      schemaVersion: 1,
      judgmentHash: saInput.judgmentHash,
      sourceIndexHash: saInput.sourceIndexHash,
      selections: [
        {
          itemId: saInput.items[0].id,
          outcome: "keep",
          selectedDeclarationIds: saInput.items[0].proposal.declarationIds,
        },
      ],
    });
    const entry = fileURLToPath(
      new URL("../scripts/materialize-assessment-results.ts", import.meta.url),
    );
    const step2b = spawnSync(process.execPath, [entry, "--work", work, "--source-association"], {
      encoding: "utf8",
    });
    assert.equal(step2b.status, 0, step2b.stderr);
    assert.equal(
      (JSON.parse(step2b.stdout) as { status: string }).status,
      "ready-for-finalization",
    );
    assert.equal(
      fs.readFileSync(path.join(work, "assessment-judgment.json"), "utf8"),
      frozenBefore,
    );
    const finalized = finalizeAssessment({ work });
    assert.ok(fs.existsSync(finalized.assessmentPath));
    assert.ok(fs.existsSync(finalized.reportPath));
    const finalJson = readJson(finalized.assessmentPath) as {
      provenance: { sourceAssociationInput?: string };
      dimensions: {
        rest: {
          findings: Array<{ sourceReview?: { outcome: string }; displaySources?: unknown[] }>;
        };
      };
    };
    assert.equal(
      finalJson.provenance.sourceAssociationInput,
      "agent-workspace/source-association-input.json",
    );
    assert.equal(finalJson.dimensions.rest.findings[0].sourceReview?.outcome, "keep");
    assert.equal(finalJson.dimensions.rest.findings[0].displaySources?.length, 1);
    if (assessmentMode === "fast") {
      const assessment = readJsonObject(
        finalized.assessmentPath,
      ) as unknown as import("../scripts/runtime-types.ts").AssessmentOutput;
      assert.deepEqual(assessment.dimensions.compliance.coverage, {
        semanticIntentCount: 1,
        assessedIntentCount: 0,
        selectedDocumentCount: 0,
        unassessedIntentIds: ["semantic-1"],
      });
      assert.equal(assessment.dimensions.compliance.status, "not-assessed");
      assert.equal(assessment.dimensions.compliance.skippedReason, "fast-mode");
      const html = fs.readFileSync(finalized.reportPath, "utf8");
      assert.equal((html.match(/class="summary-card"/g) ?? []).length, 3);
      assert.match(html, /requiredTag/);
      assert.match(
        html,
        /https:\/\/github.com\/Azure\/azure-rest-api-specs\/blob\/head\/specification\/contoso\/main.tsp#L/,
      );
      assert.notMatch(
        html,
        /(?:id|href)="(?:#)?(?:semantic-intents|intent-|azure-compliance|compliance-search-evidence)/,
      );
      assert.notMatch(html, /Guidance fetched/);
      assert.match(html, /This is not a Guidelines pass/);
    }
  } finally {
    fs.rmSync(work, { recursive: true, force: true });
  }
}

void test.each(["full", "fast"] as const)(
  "pipeline 2 performs >0-breaking handoff and guards premature finalization (%s)",
  verifyBreakingCompletion,
);

void test("fast preparation, materialization, and finalization never read the Guidelines catalog", () => {
  const originalRead = fs.readFileSync;
  const guard = vi
    .spyOn(fs, "readFileSync")
    .mockImplementation((...args: Parameters<typeof fs.readFileSync>) => {
      if (
        String(args[0]).replaceAll("\\", "/").endsWith("/references/reference-document-links.md")
      ) {
        throw new Error("Guidelines catalog must not be read in fast mode.");
      }
      return originalRead(...args);
    });
  let work: string | undefined;
  try {
    work = fixture({ pipelineVersion: 2, assessmentMode: "fast" });
    writeJson(path.join(work, "agent-workspace", "agent-decisions.json"), completedDecisions(work));
    materializeAssessmentResults({ work });
    finalizeAssessment({ work });
    assert.equal(fs.existsSync(path.join(work, "compliance-search-evidence.json")), false);
  } finally {
    guard.mockRestore();
    if (work) fs.rmSync(work, { recursive: true, force: true });
  }
});

void test.each([
  "catalogScores",
  "fetchedDocuments",
  "failedRetrievals",
  "searchBlockers",
  "complianceJudgments",
  "requests",
  "canonicalRequests",
  "evidence",
])("fast mode rejects supplied Guidelines %s", (field) => {
  const work = fixture({ pipelineVersion: 2, assessmentMode: "fast" });
  try {
    const decisions = completedDecisions(work);
    if (field === "requests") {
      const model = readJsonObject(path.join(work, "model-input.json"));
      model.complianceSearchRequests = [{ requestId: "unexpected" }];
      writeJson(path.join(work, "model-input.json"), model);
      assert.throws(() => buildAgentWorkspace({ work }), /Fast mode rejects/);
      return;
    }
    if (field === "canonicalRequests") {
      const model = readJsonObject(
        path.join(work, "model-input.json"),
      ) as unknown as AssessmentModelInput;
      model.artifactReferences.complianceSearchRequests =
        "dimensions/compliance-search-requests.json";
      writeJson(path.join(work, "dimensions", "compliance-search-requests.json"), {
        requests: [{ requestId: "unexpected" }],
      });
      writeJson(path.join(work, "model-input.json"), model);
      buildAgentWorkspace({ work });
    } else if (field === "evidence") {
      writeJson(path.join(work, "compliance-search-evidence.json"), {});
    } else {
      decisions[field] = field === "searchBlockers" ? ["unexpected"] : [{}];
    }
    writeJson(path.join(work, "agent-workspace", "agent-decisions.json"), decisions);
    assert.throws(() => materializeAssessmentResults({ work }), /Fast mode rejects/);
  } finally {
    fs.rmSync(work, { recursive: true, force: true });
  }
});

void test("normalizes relative --decisions paths and requires inference.json provenance when applicable", () => {
  const work = fixture({ inference: true, pipelineVersion: 2 });
  try {
    const decisions = completedDecisions(work);
    decisions.inferenceResults = [
      {
        requestId: "inference-request-1",
        decision: "no-impact",
        rationale: "No wire compatibility impact.",
        candidates: [],
      },
    ];
    writeJson(path.join(work, "agent-workspace", "agent-decisions.json"), decisions);

    materializeAssessmentResults({
      work,
      decisions: ".\\agent-workspace\\agent-decisions.json",
    });
    const runtime = verifyAssessmentRuntime(
      work,
      new URL("../scripts/materialize-assessment-results.ts", import.meta.url).href,
    );
    const provenance = verifyRuntimePhaseProvenance(work, "materialization", runtime);
    assert.ok(provenance.inputHashes["agent-workspace/agent-decisions.json"]);
    assert.isUndefined(provenance.inputHashes["./agent-workspace/agent-decisions.json"]);
    assert.ok(provenance.outputHashes["inference.json"]);

    const state = readWorkflowState(work);
    const materialization = state?.runtimePhases?.materialization;
    assert.ok(materialization);
    const { ["inference.json"]: _omittedInference, ...outputHashesWithoutInference } =
      materialization.outputHashes;
    transitionWorkflowState(work, "ready-for-finalization", {
      runtimePhases: {
        ...state?.runtimePhases,
        materialization: {
          ...materialization,
          outputHashes: outputHashesWithoutInference,
        },
      },
    });
    assert.throws(
      () => verifyRuntimePhaseProvenance(work, "materialization", runtime),
      /Missing or unsupported successful materialization runtime provenance/,
    );
  } finally {
    fs.rmSync(work, { recursive: true, force: true });
  }
});
