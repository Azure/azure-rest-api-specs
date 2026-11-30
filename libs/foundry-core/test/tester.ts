import { getSourceLocation, type Diagnostic } from "@typespec/compiler";
import { createTester, mockFile } from "@typespec/compiler/testing";
import { resolve } from "node:path";
import { expect } from "vitest";
import { $lib, $linter } from "../src/index.ts";

const tester = createTester(resolve(import.meta.dirname, ".."), {
  libraries: ["@typespec/http"],
}).files({
  [`node_modules/${$lib.name}/package.json`]: JSON.stringify({
    name: $lib.name,
    version: "0.1.0",
    main: "index.js",
  }),
  [`node_modules/${$lib.name}/index.js`]: mockFile.js({ $lib, $linter }),
});

/** Minimal stand-ins for the Foundry spec's shared templates in `servicepatterns.tsp`. */
export const foundryTemplates = `
  op FoundryDataPlaneOperation<Params extends Reflection.Model, Response>(
    ...Params,
    @query("api-version") apiVersion: string,
  ): Response;

  model AgentsPagedResult<T> {
    @pageItems data: T[];
    first_id?: string;
    @continuationToken last_id?: string;
    has_more: boolean;
  }

  alias CommonPageQueryParameters = {
    @query limit?: int32;
    @query order?: "asc" | "desc";
    @query @continuationToken after?: string;
    @query before?: string;
  };

  model JobLike<TResult = never, TInputs = never> {
    @visibility(Lifecycle.Read) id: string;
    inputs?: TInputs;
    @visibility(Lifecycle.Read) result?: TResult;
    @visibility(Lifecycle.Read) status: string;
  }

  @post op postJob<TJob extends Reflection.Model>
    is FoundryDataPlaneOperation<{ @body job: TJob }, TJob>;
  @get op queryJobStatus<TJob extends Reflection.Model>
    is FoundryDataPlaneOperation<{ @path jobId: string }, TJob>;
  @get @list op listJobs<TJob extends Reflection.Model>
    is FoundryDataPlaneOperation<CommonPageQueryParameters, AgentsPagedResult<TJob>>;
  @post op cancelJob<TJob extends Reflection.Model>
    is FoundryDataPlaneOperation<{ @path jobId: string }, TJob>;
  @delete op deleteJob is FoundryDataPlaneOperation<{ @path jobId: string }, void>;
`;

export interface LintResult {
  rule: string;
  message: string;
  /** Source text of the diagnostic target, such as a property or operation name. */
  target: string | undefined;
}

function getPosition(diagnostic: Diagnostic): number {
  return getSourceLocation(diagnostic.target, { locateId: true })?.pos ?? -1;
}

function toResult(diagnostic: Diagnostic): LintResult {
  const location = getSourceLocation(diagnostic.target, { locateId: true });
  return {
    rule: diagnostic.code.slice($lib.name.length + 1),
    message: diagnostic.message,
    target: location?.file.text.slice(location.pos, location.end),
  };
}

/**
 * Compiles `code` after the HTTP library imports and returns Foundry Core lint findings for the
 * given rule in source order. Throws if the code produces diagnostics from anything else.
 */
export async function lint(
  rule: string,
  code: string,
  options: boolean | Record<string, unknown> = true,
): Promise<LintResult[]> {
  const diagnostics = await diagnose(rule, code, options);
  const unexpected = diagnostics.filter(
    (diagnostic) => !diagnostic.code.startsWith(`${$lib.name}/`),
  );
  if (unexpected.length > 0) {
    throw new Error(
      unexpected.map((diagnostic) => `${diagnostic.code}: ${diagnostic.message}`).join("\n"),
    );
  }
  return [...diagnostics].sort((a, b) => getPosition(a) - getPosition(b)).map(toResult);
}

/** Compiles `code` with the given ruleset and returns Foundry Core findings in source order. */
export async function lintWithRuleSet(code: string, ruleSet: string): Promise<LintResult[]> {
  const diagnostics = await tester.diagnose(`import "@typespec/http";\nusing Http;\n${code}`, {
    compilerOptions: { linterRuleSet: { extends: [`${$lib.name}/${ruleSet}`] } },
  });
  return [...diagnostics].sort((a, b) => getPosition(a) - getPosition(b)).map(toResult);
}

/** Compiles `code` with one rule enabled and returns every diagnostic. */
export async function diagnose(
  rule: string,
  code: string,
  options: boolean | Record<string, unknown> = true,
): Promise<readonly Diagnostic[]> {
  return tester.diagnose(`import "@typespec/http";\nusing Http;\n${code}`, {
    compilerOptions: { linterRuleSet: { enable: { [`${$lib.name}/${rule}`]: options } } },
  });
}

/** Returns the targets of the findings, which keeps most expectations short. */
export async function lintTargets(rule: string, code: string): Promise<(string | undefined)[]> {
  return (await lint(rule, code)).map((result) => result.target);
}

/** Asserts the finding targets in source order and that each message contains its fragment. */
export function expectFindings(
  results: LintResult[],
  expected: [target: string | undefined, messageFragment?: string][],
): void {
  expect(results.map((result) => result.target)).toEqual(expected.map(([target]) => target));
  expected.forEach(([, fragment], index) => {
    if (fragment !== undefined) expect(results[index].message).toContain(fragment);
  });
}
