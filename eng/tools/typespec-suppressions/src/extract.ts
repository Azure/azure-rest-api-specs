import { createSourceFile } from "@typespec/compiler";
import {
  collectSuppressions,
  parse,
  SyntaxKind,
  type Suppression,
  type SuppressionScope,
} from "@typespec/compiler/ast";
import path from "node:path";
import { isMap, LineCounter, parseDocument } from "yaml";
import { normalizeRepoPath } from "./path-utils.ts";
import type { SuppressionRecord } from "./types.ts";

type YamlNodeLike = {
  toJSON?: () => unknown;
  range?: number[];
};

function stringifyYamlValue(value: unknown): string {
  if (typeof value === "string") {
    return value;
  }

  if (typeof value === "number" || typeof value === "boolean") {
    return `${value}`;
  }

  return "";
}

function getScopeSegment({ node, name = "<anonymous>" }: SuppressionScope): string {
  switch (node.kind) {
    case SyntaxKind.NamespaceStatement:
      return `namespace:${name}`;
    case SyntaxKind.ModelStatement:
      return `model:${name}`;
    case SyntaxKind.ModelProperty:
      return `property:${name}`;
    case SyntaxKind.InterfaceStatement:
      return `interface:${name}`;
    case SyntaxKind.OperationStatement:
      return `op:${name}`;
    case SyntaxKind.UnionStatement:
      return `union:${name}`;
    case SyntaxKind.UnionVariant:
      return `variant:${name}`;
    case SyntaxKind.EnumStatement:
      return `enum:${name}`;
    case SyntaxKind.EnumMember:
      return `member:${name}`;
    case SyntaxKind.ScalarStatement:
      return `scalar:${name}`;
    case SyntaxKind.AliasStatement:
      return `alias:${name}`;
    default:
      return `${SyntaxKind[node.kind]}:${name}`;
  }
}

function compareSuppressions(left: SuppressionRecord, right: SuppressionRecord): number {
  return (
    left.sourceFile.localeCompare(right.sourceFile) ||
    left.location.line - right.location.line ||
    left.location.column - right.location.column ||
    left.ruleName.localeCompare(right.ruleName) ||
    left.anchorPath.localeCompare(right.anchorPath)
  );
}

function toInlineSuppressionRecord(
  suppression: Suppression,
  specPath: string,
  sourcePath: string,
): SuppressionRecord {
  const { directive, location, scope } = suppression;
  const { line, character } = location.file.getLineAndCharacterOfPosition(location.pos);
  const segments: string[] = [];
  for (const entry of scope) {
    const segment = getScopeSegment(entry);
    if (
      entry.node.kind === SyntaxKind.NamespaceStatement &&
      segments.at(-1)?.startsWith("namespace:")
    ) {
      segments[segments.length - 1] += `.${entry.name}`;
    } else {
      segments.push(segment);
    }
  }
  return {
    specPath,
    sourceKind: "inline",
    ruleName: directive.code,
    justification: directive.message ?? "",
    sourceFile: normalizeRepoPath(sourcePath),
    anchorPath:
      segments.length > 0
        ? segments.join("/")
        : `source:${normalizeRepoPath(sourcePath)}@${line + 1}:${character + 1}`,
    location: { line: line + 1, column: character + 1 },
    rawText: location.file.text.slice(location.pos, location.end).trim(),
  };
}

export function extractInlineSuppressions(
  specPath: string,
  sourcePath: string,
  text: string,
): SuppressionRecord[] {
  const sourceFile = createSourceFile(text, sourcePath);
  const script = parse(sourceFile);
  return collectSuppressions(script)
    .map((suppression) => toInlineSuppressionRecord(suppression, specPath, sourcePath))
    .sort(compareSuppressions);
}

export function extractTspconfigSuppressions(
  specPath: string,
  sourcePath: string,
  text: string,
): SuppressionRecord[] {
  const lineCounter = new LineCounter();
  const document = parseDocument(text, { lineCounter });

  if (document.errors.length > 0) {
    throw new Error(
      `Failed to parse ${sourcePath}: ${document.errors.map((error) => error.message).join("; ")}`,
    );
  }

  const linter = document.get("linter", true);
  if (!isMap(linter)) {
    return [];
  }

  const disable = linter.get("disable", true);
  if (!isMap(disable)) {
    return [];
  }

  const suppressions: SuppressionRecord[] = [];
  for (const item of disable.items) {
    const key = item.key as YamlNodeLike | null | undefined;
    const value = item.value as YamlNodeLike | null | undefined;
    const ruleName = stringifyYamlValue(key?.toJSON?.());
    const justification = stringifyYamlValue(value?.toJSON?.());
    if (!ruleName) {
      continue;
    }

    const keyStart = key?.range?.[0] ?? 0;
    const location = lineCounter.linePos(keyStart);
    suppressions.push({
      specPath,
      sourceKind: "tspconfig",
      ruleName,
      justification,
      sourceFile: normalizeRepoPath(sourcePath),
      anchorPath: `tspconfig:linter.disable.${ruleName}`,
      location: {
        line: location.line,
        column: location.col,
      },
      rawText: `${ruleName}: ${justification}`,
    });
  }

  return suppressions.sort(compareSuppressions);
}

export function isTypeSpecSourceFile(filePath: string): boolean {
  return filePath.endsWith(".tsp");
}

export function isTypeSpecConfigFile(filePath: string): boolean {
  return path.posix.basename(filePath) === "tspconfig.yaml";
}
