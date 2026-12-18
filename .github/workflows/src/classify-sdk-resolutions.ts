import { parse, SyntaxKind, visitChildren } from "@typespec/compiler/ast";
import type { Node } from "@typespec/compiler/ast";

const LANGUAGES: Record<string, string> = {
  go: "Go",
  java: "Java",
  javascript: "JavaScript",
  python: "Python",
  csharp: ".NET",
  rust: "Rust",
};

export function sdkLanguage(repository: string): string {
  const emitter = repository.replace(/^azure-sdk-for-/, "");
  return (
    LANGUAGES[emitter === "js" ? "javascript" : emitter === "net" ? "csharp" : emitter] ?? "unknown"
  );
}

export function classifySuppression(message: string): string {
  const rules: [RegExp, string][] = [
    [/default value.*chang/i, "parameter default change"],
    [/(new signature|signature.*chang)/i, "operation signature change"],
    [/(type.*chang|chang.*type)/i, "type change"],
    [/(required|optional)/i, "requiredness change"],
    [/(enum value|from enum)/i, "enum value removal or rename"],
    [/(instance variable|^Field\b|property|parameter)/i, "member removal or rename"],
    [/(^Function\b|^Operation\b|method)/i, "operation removal or rename"],
    [/(model|^Struct\b|class)/i, "model removal or rename"],
    [/\benum\b/i, "enum removal or rename"],
  ];
  return rules.find(([pattern]) => pattern.test(message))?.[1] ?? "unknown";
}

// Scope indexes exclude the target parameter, as in the parser's decorator arguments.
const DECORATORS: Record<string, { kind: string; scopeIndex: number }> = {
  clientName: { kind: "SDK name change", scopeIndex: 1 },
  clientNamespace: { kind: "SDK namespace change", scopeIndex: 1 },
  flattenProperty: { kind: "model property flattening", scopeIndex: 0 },
  access: { kind: "SDK visibility change", scopeIndex: 1 },
  usage: { kind: "model input/output usage change", scopeIndex: 1 },
  scope: { kind: "SDK member availability change", scopeIndex: 0 },
  override: { kind: "operation signature change", scopeIndex: 1 },
  alternateType: { kind: "SDK type change", scopeIndex: 1 },
  client: { kind: "client structure change", scopeIndex: 1 },
  operationGroup: { kind: "operation grouping change", scopeIndex: 0 },
  clientInitialization: { kind: "client constructor change", scopeIndex: 1 },
  convenientAPI: { kind: "operation method surface change", scopeIndex: 1 },
  protocolAPI: { kind: "operation method surface change", scopeIndex: 1 },
  useSystemTextJsonConverter: { kind: "model serialization compatibility", scopeIndex: 0 },
  markAsLro: { kind: "long-running operation shape change", scopeIndex: 0 },
};

export interface ClientCustomization {
  path: string;
  action: "mitigate";
  verification: "inferred";
  kind: string;
  target: string;
  languages: string[];
  scope: string | null;
  changeType: "added" | "modified" | "removed";
  beforeCode: string | null;
  code: string | null;
}

interface CustomizationNode {
  key: string;
  fingerprint: string;
  kind: string;
  target: string;
  scope: string | null;
  languages: string[];
  code: string;
}

function fingerprint(node: Node): string {
  const parts: (string | number | boolean)[] = [node.kind];
  if (node.kind === SyntaxKind.Identifier) parts.push(node.sv);
  if (node.kind === SyntaxKind.StringLiteral) parts.push(node.value);
  if (node.kind === SyntaxKind.NumericLiteral) parts.push(node.valueAsString);
  if (node.kind === SyntaxKind.BooleanLiteral) parts.push(node.value);
  if ("optional" in node) parts.push(node.optional);
  if (node.kind === SyntaxKind.MemberExpression) parts.push(node.selector);
  visitChildren(node, (child) => {
    if (child.kind === SyntaxKind.DirectiveExpression || child.kind === SyntaxKind.Doc) return;
    if (
      child.kind === SyntaxKind.DecoratorExpression &&
      ["doc", "summary", "example"].includes(
        child.target.kind === SyntaxKind.Identifier ? child.target.sv : child.target.id.sv,
      )
    )
      return;
    parts.push(fingerprint(child));
  });
  return JSON.stringify(parts);
}

function scopeValue(node: Node | undefined): string | null {
  if (!node) return null;
  if (node.kind === SyntaxKind.StringLiteral) return node.value;
  if (node.kind === SyntaxKind.ModelExpression || node.kind === SyntaxKind.ObjectLiteral) {
    for (const property of node.properties) {
      if (
        (property.kind === SyntaxKind.ModelProperty ||
          property.kind === SyntaxKind.ObjectLiteralProperty) &&
        property.id.sv === "scope"
      ) {
        const value = property.value;
        return value?.kind === SyntaxKind.StringLiteral ? value.value : "unknown";
      }
    }
    if (
      node.properties.some(
        (property) =>
          property.kind === SyntaxKind.ModelSpreadProperty ||
          property.kind === SyntaxKind.ObjectLiteralSpreadProperty,
      )
    )
      return "unknown";
    return null;
  }
  return "unknown";
}

function scopeLanguages(scope: string | null): string[] {
  if (scope === null || scope === "*") return ["All SDKs (unscoped)"];
  const negated = /^!\s*(?:\(([^)]+)\)|([a-z]+))$/i.exec(scope.trim());
  const tokens = (negated ? (negated[1] ?? negated[2]) : scope)
    .split(",")
    .map((value) => value.trim());
  if (tokens.some((token) => !LANGUAGES[token])) return ["unknown"];
  return negated
    ? [`All SDKs except ${tokens.map((token) => LANGUAGES[token]).join(", ")}`]
    : [...new Set(tokens.map((token) => LANGUAGES[token]))];
}

function customizationNodes(path: string, content: string): CustomizationNode[] {
  const tree = parse(content);
  const errors = tree.parseDiagnostics.filter((diagnostic) => diagnostic.severity === "error");
  if (errors.length > 0) {
    throw new Error(
      `Cannot parse ${path}: ${errors.map((diagnostic) => diagnostic.message).join("; ")}`,
    );
  }
  const result: CustomizationNode[] = [];
  const targetName = (ancestors: Node[]): string =>
    ancestors
      .flatMap((ancestor) =>
        ancestor.kind !== SyntaxKind.TypeSpecScript && "id" in ancestor && ancestor.id
          ? [ancestor.id.sv]
          : [],
      )
      .join(".");
  const declarationKinds = {
    [SyntaxKind.OperationStatement]: "operation signature change",
    [SyntaxKind.ModelStatement]: "model shape change",
    [SyntaxKind.EnumStatement]: "enum shape change",
    [SyntaxKind.UnionStatement]: "union shape change",
    [SyntaxKind.InterfaceStatement]: "client interface change",
  };
  const visit = (node: Node, ancestors: Node[]): void => {
    if (
      node.kind === SyntaxKind.OperationStatement ||
      node.kind === SyntaxKind.ModelStatement ||
      node.kind === SyntaxKind.EnumStatement ||
      node.kind === SyntaxKind.UnionStatement ||
      node.kind === SyntaxKind.InterfaceStatement
    ) {
      if (
        !node.decorators.some(
          (decorator) =>
            DECORATORS[
              decorator.target.kind === SyntaxKind.Identifier
                ? decorator.target.sv
                : decorator.target.id.sv
            ],
        )
      ) {
        const target = targetName([...ancestors, node]);
        result.push({
          key: JSON.stringify([node.kind, target]),
          fingerprint: fingerprint(node),
          kind: declarationKinds[node.kind],
          target,
          scope: "unknown",
          languages: ["unknown"],
          code: content.slice(node.pos, node.end),
        });
      }
    }
    if (
      node.kind === SyntaxKind.AugmentDecoratorStatement ||
      node.kind === SyntaxKind.DecoratorExpression
    ) {
      const name = node.target.kind === SyntaxKind.Identifier ? node.target.sv : node.target.id.sv;
      const definition = DECORATORS[name];
      if (
        definition ||
        (node.kind === SyntaxKind.AugmentDecoratorStatement &&
          !["doc", "summary", "example"].includes(name))
      ) {
        const parent = ancestors.at(-1);
        const owner = node.kind === SyntaxKind.AugmentDecoratorStatement ? node : (parent ?? node);
        const target =
          node.kind === SyntaxKind.AugmentDecoratorStatement
            ? content.slice(node.targetType.pos, node.targetType.end)
            : targetName(ancestors);
        const scope =
          (definition ? scopeValue(node.arguments[definition.scopeIndex]) : "unknown") ??
          (name === "client" || name === "clientInitialization"
            ? scopeValue(node.arguments[0])
            : null);
        result.push({
          key: JSON.stringify([
            name,
            node.kind === SyntaxKind.AugmentDecoratorStatement
              ? fingerprint(node.targetType)
              : target,
            scope,
          ]),
          fingerprint: fingerprint(owner),
          kind: definition?.kind ?? "unknown client customization",
          target,
          scope,
          languages:
            name === "useSystemTextJsonConverter" && scope === null
              ? [".NET"]
              : scopeLanguages(scope),
          code: content.slice(owner.pos, owner.end),
        });
      }
    }
    visitChildren(node, (child) => {
      visit(child, [...ancestors, node]);
    });
  };
  visit(tree, []);
  return result;
}

export function clientCustomizationChanges(
  path: string,
  before: string,
  after: string,
): ClientCustomization[] {
  const previous = customizationNodes(path, before);
  const current = customizationNodes(path, after);
  const changes: ClientCustomization[] = [];
  const used = new Set<CustomizationNode>();
  for (const node of current) {
    const old = previous.find((candidate) => !used.has(candidate) && candidate.key === node.key);
    if (old) used.add(old);
    if (old?.fingerprint === node.fingerprint) continue;
    changes.push({
      path,
      action: "mitigate",
      verification: "inferred",
      kind: node.kind,
      target: node.target,
      languages: node.languages,
      scope: node.scope,
      changeType: old ? "modified" : "added",
      beforeCode: old?.code ?? null,
      code: node.code,
    });
  }
  for (const node of previous.filter((candidate) => !used.has(candidate))) {
    changes.push({
      path,
      action: "mitigate",
      verification: "inferred",
      kind: node.kind,
      target: node.target,
      languages: node.languages,
      scope: node.scope,
      changeType: "removed",
      beforeCode: node.code,
      code: null,
    });
  }
  return changes;
}
