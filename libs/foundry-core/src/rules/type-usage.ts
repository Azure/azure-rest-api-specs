import {
  getLifecycleVisibilityEnum,
  type Program,
  type Type,
  type VisibilityFilter,
} from "@typespec/compiler";
import type { HttpOperation } from "@typespec/http";
import { getOperationAnalysis } from "./operation-analysis.ts";
import { collectReachable } from "./type-reachability.ts";

export interface TypeUsage {
  /** Types, properties and variants that can appear in Foundry request parameters or bodies. */
  input: ReadonlySet<Type>;
  /** Types, properties and variants that can appear in Foundry responses. */
  output: ReadonlySet<Type>;
  /** Types, properties and variants used only by OpenAI-compatible operations. */
  openAIOnly: ReadonlySet<Type>;
}

const usageCache = new WeakMap<Program, TypeUsage>();

/**
 * Returns the types reachable from request parameters and from responses of the Foundry
 * operations, following properties visible in each direction, base models, the derived models of
 * a model that is referenced directly, array and record elements, and union variants.
 */
export function getTypeUsage(program: Program): TypeUsage {
  const cached = usageCache.get(program);
  if (cached !== undefined) return cached;
  const lifecycle = getLifecycleVisibilityEnum(program);
  const filterFor = (names: string[]): VisibilityFilter => ({
    any: new Set(
      names.flatMap((name) => {
        const member = lifecycle.members.get(name);
        return member ? [member] : [];
      }),
    ),
  });
  const requestFilter = filterFor(["Create", "Update", "Delete", "Query"]);
  const responseFilter = filterFor(["Read"]);
  const { foundry, openAI } = getOperationAnalysis(program);
  const requests = (list: readonly HttpOperation[]) =>
    collectReachable(
      program,
      list.map(({ operation }) => operation.parameters),
      { kind: "wire", visibility: requestFilter },
    );
  const responses = (list: readonly HttpOperation[]) =>
    collectReachable(
      program,
      list.map(({ operation }) => operation.returnType),
      { kind: "wire", visibility: responseFilter },
    );
  const input = requests(foundry);
  const output = responses(foundry);
  const openAIOnly = new Set<Type>();
  for (const type of [...requests(openAI), ...responses(openAI)]) {
    if (!input.has(type) && !output.has(type)) openAIOnly.add(type);
  }
  const usage = { input, output, openAIOnly };
  usageCache.set(program, usage);
  return usage;
}
