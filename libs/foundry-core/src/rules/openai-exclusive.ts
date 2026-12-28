import {
  NoTarget,
  type DiagnosticTarget,
  type Operation,
  type Program,
  type Type,
} from "@typespec/compiler";
import type { Node } from "@typespec/compiler/ast";
import { getOperationAnalysis } from "./operation-analysis.ts";
import { getOperationLineage } from "./templates.ts";
import { collectReachable } from "./type-reachability.ts";

type TargetFilter = (target: DiagnosticTarget | typeof NoTarget) => boolean;

const filterCache = new WeakMap<Program, TargetFilter>();

/**
 * Returns a predicate that identifies diagnostics targeting declarations used only by
 * OpenAI-compatible operations. Declarations that a Foundry operation also uses, and declarations
 * that no operation uses, are not exclusive.
 */
export function getOpenAIExclusiveTargetFilter(program: Program): TargetFilter {
  let filter = filterCache.get(program);
  if (filter === undefined) {
    filter = createFilter(program);
    filterCache.set(program, filter);
  }
  return filter;
}

function createFilter(program: Program): TargetFilter {
  const operations = getOperationAnalysis(program);
  const declarations = (list: readonly { operation: Operation }[]) =>
    collectReachable(
      program,
      list.flatMap(({ operation }) => getOperationLineage(operation)),
      {
        kind: "declarations",
      },
    );
  const foundry = declarations(operations.foundry);
  const openAI = declarations(operations.openAI);
  const isExclusive = (type: Type) => {
    const owner = getOwner(type);
    return openAI.has(owner) && !foundry.has(owner);
  };

  // Template instances share the nodes of their declaration, so a node is exclusive only when every
  // used type declared by it is.
  const nodeTypes = new Map<Node, Type[]>();
  for (const type of new Set([...foundry, ...openAI])) {
    const nodes = [type.node, ...("decorators" in type ? type.decorators.map((d) => d.node) : [])];
    for (const node of nodes) {
      if (node === undefined) continue;
      const types = nodeTypes.get(node);
      if (types === undefined) nodeTypes.set(node, [type]);
      else types.push(type);
    }
  }
  const isExclusiveNode = (node: Node | undefined, mapper?: unknown): boolean => {
    for (let current = node; current !== undefined; current = current.parent) {
      const types = nodeTypes.get(current);
      if (types === undefined) continue;
      const instances = types.filter(
        (type) => "templateMapper" in type && type.templateMapper === mapper,
      );
      return (mapper !== undefined && instances.length > 0 ? instances : types).every(isExclusive);
    }
    return false;
  };

  return (target) => {
    if (target === NoTarget) return false;
    if ("entityKind" in target) return target.entityKind === "Type" && isExclusive(target);
    // Wrapped rules report semantic types or AST nodes, not raw source spans.
    if ("file" in target) return false;
    if ("templateMapper" in target) return isExclusiveNode(target.node, target.templateMapper);
    if ("declarations" in target) {
      return (
        target.declarations.length > 0 &&
        target.declarations.every((declaration) => isExclusiveNode(declaration))
      );
    }
    return isExclusiveNode(target);
  };
}

/** Members, properties and variants are used wherever their parent declaration is. */
function getOwner(type: Type): Type {
  switch (type.kind) {
    case "ModelProperty":
      return type.model ?? type;
    case "EnumMember":
      return type.enum;
    case "UnionVariant":
      return type.union;
    default:
      return type;
  }
}
