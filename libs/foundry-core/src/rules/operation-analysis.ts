import type { Operation, Program } from "@typespec/compiler";
import { getAllHttpServices, type HttpOperation } from "@typespec/http";
import { classifyJobOperation, type JobLifecycleOperation } from "./jobs.ts";
import { parseRoute, type ParsedRoute } from "./routes.ts";
import { isInProject } from "./rule-helpers.ts";

export interface FoundryOperation {
  httpOperation: HttpOperation;
  route: ParsedRoute;
  job: JobLifecycleOperation | undefined;
}

interface OperationAnalysis {
  all: readonly HttpOperation[];
  foundry: readonly HttpOperation[];
  openAI: readonly HttpOperation[];
  project: readonly FoundryOperation[];
  byOperation: ReadonlyMap<Operation, readonly FoundryOperation[]>;
}

const cache = new WeakMap<Program, OperationAnalysis>();

/**
 * Foundry serves OpenAI-compatible APIs under `/openai/`. Their wire contract takes precedence
 * over Foundry patterns. Type reachability includes operations inherited from libraries, while
 * Foundry route and job checks apply only to operations declared in the project.
 */
export function getOperationAnalysis(program: Program): OperationAnalysis {
  const cached = cache.get(program);
  if (cached !== undefined) return cached;

  const [services] = getAllHttpServices(program);
  const all = services.flatMap((service) => service.operations);
  const foundry: HttpOperation[] = [];
  const openAI: HttpOperation[] = [];
  const project: FoundryOperation[] = [];
  const byOperation = new Map<Operation, FoundryOperation[]>();
  for (const httpOperation of all) {
    if (/^\/?openai(?:\/|$)/i.test(httpOperation.path)) {
      openAI.push(httpOperation);
      continue;
    }
    foundry.push(httpOperation);
    if (isInProject(program, httpOperation.operation)) {
      const route = parseRoute(httpOperation.path);
      const entry = { httpOperation, route, job: classifyJobOperation(httpOperation, route) };
      project.push(entry);
      const entries = byOperation.get(httpOperation.operation);
      if (entries) entries.push(entry);
      else byOperation.set(httpOperation.operation, [entry]);
    }
  }
  const analysis = { all, foundry, openAI, project, byOperation };
  cache.set(program, analysis);
  return analysis;
}
