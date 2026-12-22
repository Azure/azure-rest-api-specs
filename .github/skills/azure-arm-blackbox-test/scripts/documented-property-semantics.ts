const EXPLICIT_SECRET_DOC_PATTERNS = [
  /\b(?:the\s+)?value\s+of\s+(?:the\s+)?(?:secret|password|credential)\b/i,
  /\b(?:secret|password|credential|private key|access key|api key|shared key|connection string|sas token|client secret)\s+(?:value|material|contents?)\b/i,
  /\b(?:sensitive|confidential)\s+(?:value|data|material|information|contents?)\b/i,
  /\bmust\s+(?:be\s+)?(?:kept|remain)\s+(?:a\s+)?secret\b/i,
];

const EXPLICIT_NOT_RETURNED_DOC_PATTERNS = [
  /\b(?:will|must|is|are)\s+(?:never\s+|not\s+)(?:be\s+)?returned\b/i,
  /\b(?:will|must)\s+not\s+appear\s+in\s+(?:a\s+)?response\b/i,
  /\bwrite[- ]only\b/i,
];

const EXPLICIT_SECRET_NEGATION_RE =
  /\b(?:not|isn't|is\s+not|are\s+not)\s+(?:a\s+)?(?:secret|sensitive|confidential)(?:\s+(?:value|data|material|information|contents?))?\b/i;

export interface DocumentedPropertySemantics {
  documentation?: string;
  documentedSecret: boolean;
  documentedNotReturned: boolean;
}

export function normalizePropertyDocumentation(documentation: string | undefined): string {
  return (documentation ?? "").replace(/\s+/g, " ").trim();
}

export function classifyDocumentedPropertySemantics(
  documentation: string | undefined,
): DocumentedPropertySemantics {
  const normalized = normalizePropertyDocumentation(documentation);
  const explicitlyNegatedSecret = EXPLICIT_SECRET_NEGATION_RE.test(normalized);
  return {
    ...(normalized ? { documentation: normalized } : {}),
    documentedSecret:
      !explicitlyNegatedSecret &&
      EXPLICIT_SECRET_DOC_PATTERNS.some((pattern) => pattern.test(normalized)),
    documentedNotReturned: EXPLICIT_NOT_RETURNED_DOC_PATTERNS.some((pattern) =>
      pattern.test(normalized),
    ),
  };
}
