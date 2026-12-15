import {
  getSourceLocation,
  NoTarget,
  type DiagnosticTarget,
  type Model,
  type Operation,
  type Program,
  type SourceLocation,
  type Type,
} from "@typespec/compiler";
import type { Node } from "@typespec/compiler/ast";
import { getReturnTypeChangedFrom, getTypeChangedFrom } from "@typespec/versioning";
import { getHttpOperations, getOperationLineage, isOpenAICompatibleRoute } from "./utils.ts";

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
  const operations = getHttpOperations(program);
  const foundry = collectDeclarations(
    program,
    operations.filter((operation) => !isOpenAICompatibleRoute(operation.path)),
  );
  const openAI = collectDeclarations(
    program,
    operations.filter((operation) => isOpenAICompatibleRoute(operation.path)),
  );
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
  let locations: [location: SourceLocation, node: Node][] | undefined;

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

  const isExclusiveLocation = (target: SourceLocation): boolean => {
    locations ??= [...nodeTypes.keys()].flatMap((node): [SourceLocation, Node][] => {
      const location = getSourceLocation(node);
      return location === undefined ? [] : [[location, node]];
    });
    let innermost: [SourceLocation, Node] | undefined;
    for (const entry of locations) {
      const [location] = entry;
      if (location.file !== target.file || location.pos > target.pos || location.end < target.end) {
        continue;
      }
      if (
        innermost === undefined ||
        location.end - location.pos < innermost[0].end - innermost[0].pos
      ) {
        innermost = entry;
      }
    }
    return innermost !== undefined && isExclusiveNode(innermost[1]);
  };

  return (target) => {
    if (target === NoTarget) return false;
    if ("entityKind" in target) return target.entityKind === "Type" && isExclusive(target);
    if ("file" in target) return isExclusiveLocation(target);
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

/**
 * Returns the operations, including the operations they were declared from, and every type they
 * use in any direction or API version. Unlike `getTypeUsage`, this ignores property visibility,
 * because exemptions apply to whole declarations, and follows the types of earlier API versions,
 * the models a model was copied or spread from, and the parents of referenced members.
 */
function collectDeclarations(
  program: Program,
  operations: readonly { operation: Operation }[],
): Set<Type> {
  const reached = new Set<Type>();
  // Models whose derived models have been added. A base model reached only from one of its derived
  // models does not make the other derived models reachable.
  const expanded = new Set<Model>();
  const pending: [type: Type, fromDerived: boolean][] = [];
  const push = (...types: Type[]) => {
    for (const type of types) pending.push([type, false]);
  };
  const previous = (versions: Map<unknown, Type> | undefined) => [...(versions?.values() ?? [])];
  for (const { operation } of operations) push(...getOperationLineage(operation));
  for (let entry = pending.pop(); entry !== undefined; entry = pending.pop()) {
    const [type, fromDerived] = entry;
    if (type.kind === "Model" && !fromDerived && !expanded.has(type)) {
      expanded.add(type);
      push(...type.derivedModels);
    }
    if (reached.has(type)) continue;
    reached.add(type);
    switch (type.kind) {
      case "Operation":
        push(
          type.parameters,
          type.returnType,
          ...previous(getReturnTypeChangedFrom(program, type)),
        );
        break;
      case "Model":
        push(...type.properties.values(), ...type.sourceModels.map((source) => source.model));
        if (type.baseModel) pending.push([type.baseModel, true]);
        if (type.sourceModel) push(type.sourceModel);
        if (type.indexer) push(type.indexer.value);
        break;
      case "ModelProperty":
        push(type.type, ...previous(getTypeChangedFrom(program, type)));
        break;
      case "Union":
        push(...type.variants.values());
        break;
      case "UnionVariant":
        push(type.type, type.union);
        break;
      case "Enum":
        push(...type.members.values());
        break;
      case "EnumMember":
        push(type.enum);
        break;
      case "Tuple":
        push(...type.values);
        break;
      case "Scalar":
        if (type.baseScalar) push(type.baseScalar);
        break;
      default:
        break;
    }
  }
  return reached;
}
