import {
  getDoc,
  getLifecycleVisibilityEnum,
  getLocationContext,
  getNamespaceFullName,
  isVisible,
  type DiagnosticMessages,
  type DiagnosticTarget,
  type LinterRuleContext,
  type LinterRuleDiagnosticReport,
  type Model,
  type ModelProperty,
  type Operation,
  type Program,
  type Type,
  type VisibilityFilter,
} from "@typespec/compiler";
import { SyntaxKind, type NamespaceStatementNode, type Node } from "@typespec/compiler/ast";
import {
  getAllHttpServices,
  isBody,
  isBodyRoot,
  isMetadata,
  type HttpOperation,
} from "@typespec/http";

/** Returns the documentation URL for a Foundry Core lint rule. */
export function getRuleUrl(ruleName: string): string {
  return `https://github.com/Azure/azure-rest-api-specs/blob/main/libs/foundry-core/docs/linter.md#${ruleName}`;
}

/** Returns true when the target is declared in the consuming project rather than a library. */
export function isInProject(program: Program, target: DiagnosticTarget): boolean {
  return getLocationContext(program, target).type === "project";
}

// #region Rule options and reporting

/** Options shared by every Foundry Core rule. */
export type ExcludeOptions = {
  /**
   * Declaration paths to skip, such as `Azure.AI.Projects.Widget` or
   * `Azure.AI.Projects.Widget.createdAt`. A path also excludes the declarations it contains.
   */
  exclude?: string[];
};

export const defaultExcludeOptions: ExcludeOptions = {};

export const excludeOptionSchema = {
  type: "object",
  additionalProperties: false,
  properties: {
    exclude: {
      type: "array",
      uniqueItems: true,
      items: { type: "string", minLength: 1, pattern: "^\\S+$" },
    },
  },
};

/**
 * Returns the dotted path of the declarations that contain a node, such as
 * `Azure.AI.Projects.Widgets.list.limit` for a parameter of operation `list` in interface
 * `Widgets`. Unnamed union variants and expressions contribute no segment.
 */
export function getDeclarationPath(node: Node): string {
  const names: string[] = [];
  let current: Node | undefined = node;
  for (; current; current = current.parent) {
    switch (current.kind) {
      case SyntaxKind.NamespaceStatement:
      case SyntaxKind.ModelStatement:
      case SyntaxKind.ModelProperty:
      case SyntaxKind.ScalarStatement:
      case SyntaxKind.InterfaceStatement:
      case SyntaxKind.OperationStatement:
      case SyntaxKind.UnionStatement:
      case SyntaxKind.EnumStatement:
      case SyntaxKind.EnumMember:
      case SyntaxKind.AliasStatement:
        names.unshift(current.id.sv);
        break;
      case SyntaxKind.UnionVariant:
        if (current.id) names.unshift(current.id.sv);
        break;
      case SyntaxKind.TypeSpecScript:
        // A blockless `namespace A.B;` must precede the file's declarations and contains them,
        // but they are children of the script rather than of the namespace statement.
        for (const statement of current.statements) {
          if (statement.kind !== SyntaxKind.NamespaceStatement) continue;
          const blockless = getBlocklessNamespaceName(statement);
          if (blockless !== undefined) names.unshift(...blockless);
        }
        break;
      default:
        break;
    }
  }
  return names.join(".");
}

function getBlocklessNamespaceName(namespace: NamespaceStatementNode): string[] | undefined {
  const names = [namespace.id.sv];
  let current = namespace;
  while (current.statements !== undefined && "kind" in current.statements) {
    current = current.statements;
    names.push(current.id.sv);
  }
  return current.statements === undefined ? names : undefined;
}

/** Returns true when the path is, or is contained by, one of the excluded declaration paths. */
export function isExcludedPath(path: string, exclude: readonly string[]): boolean {
  return exclude.some((entry) => path === entry || path.startsWith(`${entry}.`));
}

type TypeReport<DM extends DiagnosticMessages, M extends keyof DM> = LinterRuleDiagnosticReport<
  DM,
  M
> & { target: Type };

/**
 * Creates a reporter that reports each source declaration at most once and skips declarations
 * listed in the rule's `exclude` option.
 */
export function createReporter<DM extends DiagnosticMessages>(
  context: LinterRuleContext<DM, ExcludeOptions>,
): <M extends keyof DM>(report: TypeReport<DM, M>) => void {
  const exclude = context.options.exclude ?? [];
  const seen = new Set<Node>();
  return (report) => {
    const node = report.target.node;
    if (node !== undefined) {
      if (seen.has(node)) return;
      seen.add(node);
      if (exclude.length > 0 && isExcludedPath(getDeclarationPath(node), exclude)) return;
    }
    context.reportDiagnostic(report);
  };
}

// #endregion

// #region HTTP operations and routes

const httpOperationsCache = new WeakMap<Program, HttpOperation[]>();

/** Returns the HTTP operations of every service in the program, computed once per program. */
export function getHttpOperations(program: Program): HttpOperation[] {
  let operations = httpOperationsCache.get(program);
  if (operations === undefined) {
    const [services] = getAllHttpServices(program);
    operations = services.flatMap((service) => service.operations);
    httpOperationsCache.set(program, operations);
  }
  return operations;
}

/**
 * Foundry serves OpenAI-compatible APIs under `/openai/`. Their routes, models and values follow
 * the external OpenAI wire contract, which takes precedence over Foundry patterns.
 */
export function isOpenAICompatibleRoute(path: string): boolean {
  return /^\/?openai(?:\/|$)/i.test(path);
}

/** HTTP operations declared in the project, excluding OpenAI-compatible routes. */
export function getFoundryHttpOperations(program: Program): HttpOperation[] {
  return getHttpOperations(program).filter(
    (operation) =>
      !isOpenAICompatibleRoute(operation.path) && isInProject(program, operation.operation),
  );
}

export interface RouteSegment {
  kind: "static" | "parameter";
  /** The literal segment text, or the parameter name without braces. */
  value: string;
}

export interface ParsedRoute {
  segments: RouteSegment[];
  /** Action name after the `:` separator on the final segment, if any. */
  action?: string;
}

/** Splits an HTTP route path into static and parameter segments and its trailing `:action`. */
export function parseRoute(path: string): ParsedRoute {
  const rawSegments = path.split("/").filter((segment) => segment.length > 0);
  const segments: RouteSegment[] = [];
  let action: string | undefined;
  rawSegments.forEach((raw, index) => {
    let text = raw;
    if (index === rawSegments.length - 1) {
      const separator = findActionSeparator(text);
      if (separator >= 0) {
        action = text.slice(separator + 1);
        text = text.slice(0, separator);
      }
    }
    if (text.length === 0) return;
    const parameter = /^\{[+#./;?&]?([^}]*)\}$/.exec(text);
    segments.push(
      parameter ? { kind: "parameter", value: parameter[1] } : { kind: "static", value: text },
    );
  });
  return action === undefined ? { segments } : { segments, action };
}

function findActionSeparator(segment: string): number {
  let depth = 0;
  for (let index = 0; index < segment.length; index++) {
    const char = segment[index];
    if (char === "{") depth++;
    else if (char === "}") depth--;
    else if (char === ":" && depth === 0) return index;
  }
  return -1;
}

/** Formats route segments as a path, such as `/widgets/{widget_id}`. */
export function formatRoute(segments: readonly RouteSegment[]): string {
  return `/${segments
    .map((segment) => (segment.kind === "static" ? segment.value : `{${segment.value}}`))
    .join("/")}`;
}

// #endregion

// #region Operation templates

/** Returns the operation and every operation it was declared from with `is`, nearest first. */
export function getOperationLineage(operation: Operation): Operation[] {
  const lineage: Operation[] = [operation];
  for (let source = operation.sourceOperation; source; source = source.sourceOperation) {
    lineage.push(source);
  }
  return lineage;
}

/** The namespace-qualified name of an operation, including its interface when present. */
export function getOperationQualifiedName(operation: Operation): string {
  const namespace = operation.namespace ? getNamespaceFullName(operation.namespace) : "";
  const local = operation.interface
    ? `${operation.interface.name}.${operation.name}`
    : operation.name;
  return namespace ? `${namespace}.${local}` : local;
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
    .find(
      (source) =>
        reference.names.includes(source.name) ||
        reference.qualifiedNames.includes(getOperationQualifiedName(source)),
    );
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

// #endregion

// #region Wire usage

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
 * operations, following properties visible in each direction, base and derived models, array and
 * record elements, union variants and template arguments.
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
  const operations = getHttpOperations(program);
  const foundry = operations.filter((operation) => !isOpenAICompatibleRoute(operation.path));
  const openAI = operations.filter((operation) => isOpenAICompatibleRoute(operation.path));
  const requests = (list: HttpOperation[]) =>
    collectReachable(
      program,
      list.map((operation) => operation.operation.parameters),
      requestFilter,
    );
  const responses = (list: HttpOperation[]) =>
    collectReachable(
      program,
      list.map((operation) => operation.operation.returnType),
      responseFilter,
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

function collectReachable(program: Program, roots: Type[], filter: VisibilityFilter): Set<Type> {
  const reached = new Set<Type>();
  const pending = [...roots];
  for (let type = pending.pop(); type !== undefined; type = pending.pop()) {
    if (reached.has(type)) continue;
    reached.add(type);
    switch (type.kind) {
      case "Model":
        for (const property of type.properties.values()) {
          if (isVisible(program, property, filter)) pending.push(property);
        }
        if (type.baseModel) pending.push(type.baseModel);
        pending.push(...type.derivedModels);
        if (type.indexer) pending.push(type.indexer.value);
        for (const argument of type.templateMapper?.args ?? []) {
          if (argument.entityKind === "Type") pending.push(argument);
        }
        break;
      case "ModelProperty":
        pending.push(type.type);
        break;
      case "Union":
        pending.push(...type.variants.values());
        break;
      case "UnionVariant":
        pending.push(type.type);
        break;
      case "Enum":
        pending.push(...type.members.values());
        break;
      case "Tuple":
        pending.push(...type.values);
        break;
      case "Scalar":
        if (type.baseScalar) pending.push(type.baseScalar);
        break;
      default:
        break;
    }
  }
  return reached;
}

// #endregion

// #region Properties and text

/** Returns true when the property carries HTTP metadata or is the HTTP body itself. */
export function isHttpMetadataOrBody(program: Program, property: ModelProperty): boolean {
  return (
    isMetadata(program, property) || isBody(program, property) || isBodyRoot(program, property)
  );
}

/** Returns the documentation text of a type, or an empty string. */
export function getDocText(program: Program, target: Type): string {
  return getDoc(program, target) ?? "";
}

/** `snake_case`: lowercase words separated by single underscores. */
export const snakeCasePattern = /^[a-z][a-z0-9]*(?:_[a-z0-9]+)*$/;

/** Converts camelCase, PascalCase, kebab-case or spaced text to `snake_case`. */
export function toSnakeCase(text: string): string {
  return text
    .replace(/([a-z0-9])([A-Z])/g, "$1_$2")
    .replace(/([A-Z]+)([A-Z][a-z])/g, "$1_$2")
    .replace(/[-\s.]+/g, "_")
    .replace(/_+/g, "_")
    .replace(/^_|_$/g, "")
    .toLowerCase();
}

// #endregion
