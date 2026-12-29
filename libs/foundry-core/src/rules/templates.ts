import { getTypeName, type Model, type Operation, type Type } from "@typespec/compiler";

/** Returns the operation and every operation it was declared from with `is`, nearest first. */
export function getOperationLineage(operation: Operation): Operation[] {
  const lineage: Operation[] = [operation];
  for (let source = operation.sourceOperation; source; source = source.sourceOperation) {
    lineage.push(source);
  }
  return lineage;
}

/** Identifies an approved operation template in the Foundry spec or the Foundry Core library. */
export interface TemplateReference {
  /** Template names declared by the Foundry spec's shared `servicepatterns.tsp`. */
  names: readonly string[];
  /** Fully qualified template names declared by this library. */
  qualifiedNames: readonly string[];
}

/** Returns the nearest operation the given operation was declared from that matches a template. */
export function findTemplateInLineage(
  operation: Operation,
  reference: TemplateReference,
): Operation | undefined {
  return getOperationLineage(operation)
    .slice(1)
    .find((source) => {
      if (reference.names.includes(source.name)) return true;
      const name = getTypeName(source);
      // The compiler includes template parameters in the display name.
      return reference.qualifiedNames.some(
        (qualified) => name === qualified || name.startsWith(qualified + "<"),
      );
    });
}

/** Returns the type argument passed for a named template parameter of a template instance. */
export function getTemplateArgument(
  instance: Operation | Model,
  parameterName: string,
): Type | undefined {
  const node = instance.node;
  const mapper = instance.templateMapper;
  if (node === undefined || mapper === undefined || !("templateParameters" in node)) {
    return undefined;
  }
  const parameters = node.templateParameters;
  const index = parameters.findIndex((parameter) => parameter.id.sv === parameterName);
  // Arguments for enclosing templates, such as a templated interface, come first.
  const argument =
    index < 0 ? undefined : mapper.args[mapper.args.length - parameters.length + index];
  return argument !== undefined && argument.entityKind === "Type" ? argument : undefined;
}

/** Returns true when a model is, extends, or was copied from an instance of the named template. */
export function derivesFromModelTemplate(model: Model, templateName: string): boolean {
  const visited = new Set<Model>();
  const pending: Model[] = [model];
  while (pending.length > 0) {
    const current = pending.pop();
    if (current === undefined || visited.has(current)) continue;
    visited.add(current);
    if (current.name === templateName && current.templateMapper !== undefined) return true;
    if (current.baseModel) pending.push(current.baseModel);
    if (current.sourceModel) pending.push(current.sourceModel);
    for (const source of current.sourceModels) pending.push(source.model);
  }
  return false;
}
