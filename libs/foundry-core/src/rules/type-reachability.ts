import {
  isVisible,
  type Model,
  type Program,
  type Type,
  type VisibilityFilter,
} from "@typespec/compiler";
import { getReturnTypeChangedFrom, getTypeChangedFrom } from "@typespec/versioning";

type ReachabilityScope = { kind: "wire"; visibility: VisibilityFilter } | { kind: "declarations" };

/**
 * Wire usage follows visible properties and current types. OpenAI exemptions apply to whole
 * declarations, including historical types, copied/spread models and owners of referenced members.
 * Neither scope follows template arguments: those can include types that never reach the wire.
 */
export function collectReachable(
  program: Program,
  roots: Iterable<Type>,
  scope: ReachabilityScope,
): Set<Type> {
  const reached = new Set<Type>();
  const expanded = new Set<Model>();
  const pending: [type: Type, fromDerived: boolean][] = [];
  const push = (...types: Type[]) => {
    for (const type of types) pending.push([type, false]);
  };
  for (const root of roots) push(root);

  for (let entry = pending.pop(); entry !== undefined; entry = pending.pop()) {
    const [type, fromDerived] = entry;
    // A base reached only through a derived model must not introduce its siblings.
    if (type.kind === "Model" && !fromDerived && !expanded.has(type)) {
      expanded.add(type);
      push(...type.derivedModels);
    }
    if (reached.has(type)) continue;
    reached.add(type);
    switch (type.kind) {
      case "Operation":
        if (scope.kind === "declarations") {
          push(
            type.parameters,
            type.returnType,
            ...(getReturnTypeChangedFrom(program, type)?.values() ?? []),
          );
        }
        break;
      case "Model":
        for (const property of type.properties.values()) {
          if (scope.kind === "declarations" || isVisible(program, property, scope.visibility)) {
            push(property);
          }
        }
        if (scope.kind === "declarations") {
          push(...type.sourceModels.map((source) => source.model));
          if (type.sourceModel) push(type.sourceModel);
        }
        if (type.baseModel) pending.push([type.baseModel, true]);
        if (type.indexer) push(type.indexer.value);
        break;
      case "ModelProperty":
        push(type.type);
        if (scope.kind === "declarations")
          push(...(getTypeChangedFrom(program, type)?.values() ?? []));
        break;
      case "Union":
        push(...type.variants.values());
        break;
      case "UnionVariant":
        push(type.type);
        if (scope.kind === "declarations") push(type.union);
        break;
      case "Enum":
        push(...type.members.values());
        break;
      case "EnumMember":
        if (scope.kind === "declarations") push(type.enum);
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
