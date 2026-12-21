import { getLroMetadata, getUnionAsEnum } from "@azure-tools/typespec-azure-core";
import {
  getDiscriminatedUnion,
  getDiscriminatedUnionFromInheritance,
  getDiscriminator,
  getEncode,
  getMaxItems,
  getMaxLength,
  getMaxValue,
  getMaxValueExclusive,
  getMinItems,
  getMinLength,
  getMinValue,
  getMinValueExclusive,
  getPattern,
  isArrayModelType,
  isNullType,
  isRecordModelType,
  isSecret,
  isUnknownType,
  isVoidType,
  resolveEncodedName,
  walkPropertiesInherited,
  type Enum,
  type Model,
  type ModelProperty,
  type Program,
  type Scalar,
  type Tuple,
  type Type,
  type Union,
} from "@typespec/compiler";
import {
  createMetadataInfo,
  getPatchOptions,
  resolveRequestVisibility,
  Visibility,
  type HttpOperationResponse,
  type MetadataInfo,
} from "@typespec/http";
import { findHeaderCaseInsensitive, safeDecodeUriSegment } from "./auth-and-http.ts";
import {
  extractTypeSpecSourceLocation,
  resolveBodyParameterName,
  type LoadedTypeSpecService,
} from "./typespec-loader.ts";
import type { TypeSpecSchemaIssue, TypeSpecSourceLocation, WireHttpExchange } from "./types.ts";

const SECRET_DIAGNOSTIC_NAME_RE =
  /(password|secret|connectionstring|primarykey|secondarykey|accesskey|apikey|sastoken|sharedkey|clientsecret|privatekey|token)/i;

interface ValidationContext {
  program: Program;
  metadataInfo: MetadataInfo;
  visibility: Visibility;
  isPatchImplicitOptional: boolean;
  strictEnumCase: boolean;
  inSecretSubtree?: boolean;
  currentProperty?: {
    symbol: string;
    location?: TypeSpecSourceLocation;
  };
  issues: TypeSpecSchemaIssue[];
  activePairs: Set<string>;
}

function recordValidationIssue(ctx: ValidationContext, issue: TypeSpecSchemaIssue): void {
  const propLoc = issue.propertyLocation ?? ctx.currentProperty?.location;
  const propSym = issue.propertySymbol ?? ctx.currentProperty?.symbol;
  ctx.issues.push({
    ...issue,
    ...(issue.sourceLocation
      ? { sourceLocation: issue.sourceLocation }
      : propLoc
        ? { sourceLocation: propLoc }
        : {}),
    ...(issue.symbolName
      ? { symbolName: issue.symbolName }
      : propSym
        ? { symbolName: propSym }
        : {}),
    ...(propLoc ? { propertyLocation: propLoc } : {}),
    ...(propSym ? { propertySymbol: propSym } : {}),
  });
}

function formatDiagnosticSample(value: unknown, isSecretValue = false, maxLen = 60): string {
  if (isSecretValue) {
    return '"<redacted>"';
  }
  if (typeof value === "string") {
    return JSON.stringify(value.length > maxLen ? `${value.slice(0, maxLen)}...` : value);
  }
  return JSON.stringify(value);
}

function getRootScalarName(scalar: Scalar): string {
  let current: Scalar | undefined = scalar;
  while (current?.baseScalar) {
    current = current.baseScalar;
  }
  return current?.name ?? scalar.name;
}

function findScalarConstraint<T>(
  program: Program,
  scalar: Scalar,
  getter: (p: Program, t: Scalar) => T | undefined,
): T | undefined {
  let current: Scalar | undefined = scalar;
  while (current) {
    const val = getter(program, current);
    if (val !== undefined) {
      return val;
    }
    current = current.baseScalar;
  }
  return undefined;
}

const NUMERIC_SCALARS = new Set([
  "numeric",
  "integer",
  "float",
  "int8",
  "int16",
  "int32",
  "int64",
  "safeint",
  "uint8",
  "uint16",
  "uint32",
  "uint64",
  "float32",
  "float64",
  "decimal",
  "decimal128",
]);

const INTEGER_SCALARS = new Set([
  "integer",
  "int8",
  "int16",
  "int32",
  "int64",
  "safeint",
  "uint8",
  "uint16",
  "uint32",
  "uint64",
]);

function hasScalarAncestorInSet(scalar: Scalar, names: Set<string>): boolean {
  let current: Scalar | undefined = scalar;
  while (current) {
    if (names.has(current.name)) {
      return true;
    }
    current = current.baseScalar;
  }
  return false;
}

function validatePropertyLevelConstraints(
  propVal: unknown,
  prop: ModelProperty,
  wireName: string,
  jsonPath: string,
  ctx: ValidationContext,
): void {
  const isPropSecret =
    Boolean(ctx.inSecretSubtree) ||
    isSecret(ctx.program, prop) ||
    isSecret(ctx.program, prop.type) ||
    SECRET_DIAGNOSTIC_NAME_RE.test(wireName) ||
    SECRET_DIAGNOSTIC_NAME_RE.test(prop.name);

  if (typeof propVal === "string") {
    const pMinLen = getMinLength(ctx.program, prop);
    if (pMinLen !== undefined && propVal.length < pMinLen) {
      ctx.issues.push({
        code: "MIN_LENGTH_VIOLATION",
        message: `Property "${wireName}" length is less than @minLength(${pMinLen}) at ${jsonPath}.`,
        path: jsonPath,
        severity: "error",
      });
    }
    const pMaxLen = getMaxLength(ctx.program, prop);
    if (pMaxLen !== undefined && propVal.length > pMaxLen) {
      ctx.issues.push({
        code: "MAX_LENGTH_VIOLATION",
        message: `Property "${wireName}" length exceeds @maxLength(${pMaxLen}) at ${jsonPath}.`,
        path: jsonPath,
        severity: "error",
      });
    }
    const pPattern = getPattern(ctx.program, prop);
    if (pPattern !== undefined) {
      try {
        if (!new RegExp(pPattern).test(propVal)) {
          ctx.issues.push({
            code: "PATTERN_VIOLATION",
            message: `Property "${wireName}" value ${formatDiagnosticSample(propVal, isPropSecret)} does not match @pattern(${JSON.stringify(pPattern)}) at ${jsonPath}.`,
            path: jsonPath,
            severity: "error",
          });
        }
      } catch {
        // Ignore non-JS regex dialects in upstream specs.
      }
    }
  } else if (typeof propVal === "number" && Number.isFinite(propVal)) {
    const shownNum = isPropSecret ? "<redacted>" : String(propVal);
    const pMinVal = getMinValue(ctx.program, prop);
    if (pMinVal !== undefined && propVal < pMinVal) {
      ctx.issues.push({
        code: "MIN_VALUE_VIOLATION",
        message: `Property "${wireName}" value ${shownNum} is less than @minValue(${pMinVal}) at ${jsonPath}.`,
        path: jsonPath,
        severity: "error",
      });
    }
    const pMaxVal = getMaxValue(ctx.program, prop);
    if (pMaxVal !== undefined && propVal > pMaxVal) {
      ctx.issues.push({
        code: "MAX_VALUE_VIOLATION",
        message: `Property "${wireName}" value ${shownNum} exceeds @maxValue(${pMaxVal}) at ${jsonPath}.`,
        path: jsonPath,
        severity: "error",
      });
    }
    const pMinEx = getMinValueExclusive(ctx.program, prop);
    if (pMinEx !== undefined && propVal <= pMinEx) {
      ctx.issues.push({
        code: "MIN_VALUE_EXCLUSIVE_VIOLATION",
        message: `Property "${wireName}" value ${shownNum} must be > @minValueExclusive(${pMinEx}) at ${jsonPath}.`,
        path: jsonPath,
        severity: "error",
      });
    }
    const pMaxEx = getMaxValueExclusive(ctx.program, prop);
    if (pMaxEx !== undefined && propVal >= pMaxEx) {
      ctx.issues.push({
        code: "MAX_VALUE_EXCLUSIVE_VIOLATION",
        message: `Property "${wireName}" value ${shownNum} must be < @maxValueExclusive(${pMaxEx}) at ${jsonPath}.`,
        path: jsonPath,
        severity: "error",
      });
    }
  } else if (Array.isArray(propVal)) {
    const pMinItems = getMinItems(ctx.program, prop);
    if (pMinItems !== undefined && propVal.length < pMinItems) {
      ctx.issues.push({
        code: "MIN_ITEMS_VIOLATION",
        message: `Property "${wireName}" length ${propVal.length} is less than @minItems(${pMinItems}) at ${jsonPath}.`,
        path: jsonPath,
        severity: "error",
      });
    }
    const pMaxItems = getMaxItems(ctx.program, prop);
    if (pMaxItems !== undefined && propVal.length > pMaxItems) {
      ctx.issues.push({
        code: "MAX_ITEMS_VIOLATION",
        message: `Property "${wireName}" length ${propVal.length} exceeds @maxItems(${pMaxItems}) at ${jsonPath}.`,
        path: jsonPath,
        severity: "error",
      });
    }
  }
}

function validateScalarValue(
  value: unknown,
  scalar: Scalar,
  jsonPath: string,
  ctx: ValidationContext,
): void {
  const isScalarSecret = Boolean(ctx.inSecretSubtree) || isSecret(ctx.program, scalar);
  // Honor scalar-level @encode(encoding, wireType) overrides (#8261).
  const scalarEncode =
    getEncode(ctx.program, scalar) ?? findScalarConstraint(ctx.program, scalar, getEncode);
  if (scalarEncode && scalarEncode.type !== scalar) {
    validateScalarValue(
      value,
      scalarEncode.type,
      jsonPath,
      isScalarSecret ? { ...ctx, inSecretSubtree: true } : ctx,
    );
    return;
  }

  const rootName = getRootScalarName(scalar);

  if (
    rootName === "string" ||
    rootName === "url" ||
    rootName === "utcDateTime" ||
    rootName === "offsetDateTime" ||
    rootName === "plainDate" ||
    rootName === "plainTime" ||
    rootName === "duration" ||
    rootName === "bytes"
  ) {
    if (typeof value !== "string") {
      ctx.issues.push({
        code: "INVALID_SCALAR_TYPE",
        message: `Expected string (TypeSpec scalar "${scalar.name}") at ${jsonPath}, got ${typeof value}.`,
        path: jsonPath,
        severity: "error",
      });
      return;
    }
    const minLen =
      getMinLength(ctx.program, scalar) ?? findScalarConstraint(ctx.program, scalar, getMinLength);
    if (minLen !== undefined && value.length < minLen) {
      ctx.issues.push({
        code: "MIN_LENGTH_VIOLATION",
        message: `String length is less than @minLength(${minLen}) at ${jsonPath}.`,
        path: jsonPath,
        severity: "error",
      });
    }
    const maxLen =
      getMaxLength(ctx.program, scalar) ?? findScalarConstraint(ctx.program, scalar, getMaxLength);
    if (maxLen !== undefined && value.length > maxLen) {
      ctx.issues.push({
        code: "MAX_LENGTH_VIOLATION",
        message: `String length exceeds @maxLength(${maxLen}) at ${jsonPath}.`,
        path: jsonPath,
        severity: "error",
      });
    }
    const pattern =
      getPattern(ctx.program, scalar) ?? findScalarConstraint(ctx.program, scalar, getPattern);
    if (pattern) {
      try {
        const re = new RegExp(pattern);
        if (!re.test(value)) {
          ctx.issues.push({
            code: "PATTERN_VIOLATION",
            message: `Value ${formatDiagnosticSample(value, isScalarSecret)} does not match @pattern("${pattern}") at ${jsonPath}.`,
            path: jsonPath,
            severity: "error",
          });
        }
      } catch {
        // Ignore non-JS regex dialects.
      }
    }
    return;
  }

  if (hasScalarAncestorInSet(scalar, NUMERIC_SCALARS)) {
    if (typeof value !== "number" || !Number.isFinite(value)) {
      ctx.issues.push({
        code: "INVALID_SCALAR_TYPE",
        message: `Expected number (TypeSpec scalar "${scalar.name}") at ${jsonPath}, got ${typeof value}.`,
        path: jsonPath,
        severity: "error",
      });
      return;
    }
    const shownNum = isScalarSecret ? "<redacted>" : String(value);
    // Walk full scalar ancestry so custom scalars like `scalar HourInDay extends int32` enforce integer bounds (#8279)!
    if (hasScalarAncestorInSet(scalar, INTEGER_SCALARS) && !Number.isInteger(value)) {
      ctx.issues.push({
        code: "INVALID_INTEGER",
        message: `Expected integer (TypeSpec scalar "${scalar.name}") at ${jsonPath}, got ${shownNum}.`,
        path: jsonPath,
        severity: "error",
      });
    }
    const minVal =
      getMinValue(ctx.program, scalar) ?? findScalarConstraint(ctx.program, scalar, getMinValue);
    if (minVal !== undefined && value < minVal) {
      ctx.issues.push({
        code: "MIN_VALUE_VIOLATION",
        message: `Value ${shownNum} is less than @minValue(${minVal}) at ${jsonPath}.`,
        path: jsonPath,
        severity: "error",
      });
    }
    const maxVal =
      getMaxValue(ctx.program, scalar) ?? findScalarConstraint(ctx.program, scalar, getMaxValue);
    if (maxVal !== undefined && value > maxVal) {
      ctx.issues.push({
        code: "MAX_VALUE_VIOLATION",
        message: `Value ${shownNum} exceeds @maxValue(${maxVal}) at ${jsonPath}.`,
        path: jsonPath,
        severity: "error",
      });
    }
    return;
  }

  if (rootName === "boolean") {
    if (typeof value !== "boolean") {
      ctx.issues.push({
        code: "INVALID_SCALAR_TYPE",
        message: `Expected boolean at ${jsonPath}, got ${typeof value}.`,
        path: jsonPath,
        severity: "error",
      });
    }
  }
}

function validateEnumValue(
  value: unknown,
  enumType: Enum,
  jsonPath: string,
  ctx: ValidationContext,
): void {
  const allowed = [...enumType.members.values()].map((m) => m.value ?? m.name);
  if (!allowed.includes(value as string | number)) {
    recordValidationIssue(ctx, {
      code: "INVALID_ENUM_VALUE",
      message: `Value ${formatDiagnosticSample(value, ctx.inSecretSubtree)} is not a valid member of closed enum "${enumType.name}" ([${allowed.join(", ")}]) at ${jsonPath}.`,
      path: jsonPath,
      severity: "error",
      sourceLocation: extractTypeSpecSourceLocation(enumType),
      symbolName: enumType.name,
    });
  }
}

function validateUnionValue(
  value: unknown,
  unionType: Union,
  jsonPath: string,
  ctx: ValidationContext,
): void {
  const variants = [...unionType.variants.values()];
  const allowsNull = variants.some((v) => isNullType(v.type));
  if (value === null) {
    if (!allowsNull) {
      recordValidationIssue(ctx, {
        code: "UNEXPECTED_NULL",
        message: `Null is not permitted at ${jsonPath}.`,
        path: jsonPath,
        severity: "warning",
      });
    }
    return;
  }

  const nonNullVariants = variants.filter((v) => !isNullType(v.type));
  if (nonNullVariants.length === 1) {
    validateValueAgainstType(value, nonNullVariants[0].type, jsonPath, ctx);
    return;
  }

  const [unionEnum] = getUnionAsEnum(unionType);
  if (unionEnum) {
    const members = [...unionEnum.flattenedMembers.values()];
    const memberValues = members.map((m) => m.value);
    if (!unionEnum.nullable && value === null) {
      recordValidationIssue(ctx, {
        code: "UNEXPECTED_NULL",
        message: `Null is not permitted at ${jsonPath}.`,
        path: jsonPath,
        severity: "warning",
      });
      return;
    }
    if (memberValues.includes(value as string | number)) {
      return;
    }
    if (!unionEnum.open) {
      recordValidationIssue(ctx, {
        code: "INVALID_UNION_ENUM_VALUE",
        message: `Value ${formatDiagnosticSample(value, ctx.inSecretSubtree)} is not in closed union "${unionType.name ?? "union"}" ([${memberValues.join(", ")}]) at ${jsonPath}.`,
        path: jsonPath,
        severity: "error",
        sourceLocation: extractTypeSpecSourceLocation(unionType),
        symbolName: unionType.name || undefined,
      });
      return;
    }
    // Open extensible union (e.g. `union Foo { string, Key: "Key" }`).
    if (typeof value === "string") {
      const caseInsensitiveMember = members.find(
        (m) =>
          typeof m.value === "string" &&
          m.value.toLowerCase() === value.toLowerCase() &&
          m.value !== value,
      );
      if (caseInsensitiveMember !== undefined) {
        const variantNode = caseInsensitiveMember.type;
        const variantLoc =
          extractTypeSpecSourceLocation(variantNode) ?? extractTypeSpecSourceLocation(unionType);
        const variantName =
          typeof variantNode.name === "string" && variantNode.name.length > 0
            ? variantNode.name
            : String(caseInsensitiveMember.value);
        const variantSymbol = unionType.name ? `${unionType.name}.${variantName}` : variantName;
        recordValidationIssue(ctx, {
          code: "UNION_CASE_MISMATCH",
          message: `Value ${formatDiagnosticSample(value, ctx.inSecretSubtree)} differs in casing from declared TypeSpec union variant "${String(caseInsensitiveMember.value)}" at ${jsonPath}.`,
          path: jsonPath,
          severity: ctx.strictEnumCase ? "error" : "warning",
          sourceLocation: variantLoc,
          symbolName: variantSymbol,
        });
      }
      return;
    }
  }

  // Discriminated union check.
  const [discUnion] = getDiscriminatedUnion(ctx.program, unionType);
  if (discUnion && value && typeof value === "object" && !Array.isArray(value)) {
    const discProp = discUnion.options.discriminatorPropertyName;
    const discVal = (value as Record<string, unknown>)[discProp];
    if (typeof discVal === "string") {
      const matchedModel = discUnion.variants.get(discVal);
      if (matchedModel) {
        validateValueAgainstType(value, matchedModel, jsonPath, ctx);
        return;
      }
    }
  }

  // Fallback general union: try each variant and accept if any succeeds with 0 errors.
  for (const variant of nonNullVariants) {
    const probeCtx: ValidationContext = {
      ...ctx,
      issues: [],
      activePairs: new Set(ctx.activePairs),
    };
    validateValueAgainstType(value, variant.type, jsonPath, probeCtx);
    const hasError = probeCtx.issues.some((i) => i.severity === "error");
    if (!hasError) {
      ctx.issues.push(...probeCtx.issues);
      return;
    }
  }

  ctx.issues.push({
    code: "UNION_NO_MATCH",
    message: `Value at ${jsonPath} did not match any variant of TypeSpec union "${unionType.name ?? "anonymous"}".`,
    path: jsonPath,
    severity: "error",
  });
}

function validateTupleValue(
  value: unknown,
  tuple: Tuple,
  jsonPath: string,
  ctx: ValidationContext,
): void {
  if (!Array.isArray(value)) {
    ctx.issues.push({
      code: "INVALID_TUPLE",
      message: `Expected array tuple at ${jsonPath}, got ${typeof value}.`,
      path: jsonPath,
      severity: "error",
    });
    return;
  }
  const len = Math.min(value.length, tuple.values.length);
  for (let i = 0; i < len; i++) {
    validateValueAgainstType(value[i], tuple.values[i], `${jsonPath}[${i}]`, ctx);
  }
}

function validateModelValue(
  value: unknown,
  model: Model,
  jsonPath: string,
  ctx: ValidationContext,
): void {
  if (isArrayModelType(ctx.program, model)) {
    if (!Array.isArray(value)) {
      ctx.issues.push({
        code: "INVALID_ARRAY_TYPE",
        message: `Expected JSON array at ${jsonPath}, got ${value === null ? "null" : typeof value}.`,
        path: jsonPath,
        severity: "error",
      });
      return;
    }
    const minItems = getMinItems(ctx.program, model);
    if (minItems !== undefined && value.length < minItems) {
      ctx.issues.push({
        code: "MIN_ITEMS_VIOLATION",
        message: `Array length ${value.length} is less than @minItems(${minItems}) at ${jsonPath}.`,
        path: jsonPath,
        severity: "error",
      });
    }
    const maxItems = getMaxItems(ctx.program, model);
    if (maxItems !== undefined && value.length > maxItems) {
      ctx.issues.push({
        code: "MAX_ITEMS_VIOLATION",
        message: `Array length ${value.length} exceeds @maxItems(${maxItems}) at ${jsonPath}.`,
        path: jsonPath,
        severity: "error",
      });
    }
    const itemCtx: ValidationContext = {
      ...ctx,
      visibility: ctx.visibility | Visibility.Item,
    };
    for (let i = 0; i < value.length; i++) {
      validateValueAgainstType(value[i], model.indexer.value, `${jsonPath}[${i}]`, itemCtx);
    }
    return;
  }

  if (isRecordModelType(ctx.program, model)) {
    if (!value || typeof value !== "object" || Array.isArray(value)) {
      ctx.issues.push({
        code: "INVALID_OBJECT_TYPE",
        message: `Expected JSON object record at ${jsonPath}, got ${value === null ? "null" : Array.isArray(value) ? "array" : typeof value}.`,
        path: jsonPath,
        severity: "error",
      });
      return;
    }
    const itemCtx: ValidationContext = {
      ...ctx,
      visibility: ctx.visibility | Visibility.Item,
    };
    for (const [k, v] of Object.entries(value as Record<string, unknown>)) {
      if (v !== null && v !== undefined) {
        validateValueAgainstType(v, model.indexer.value, `${jsonPath}.${k}`, itemCtx);
      }
    }
    return;
  }

  if (!value || typeof value !== "object" || Array.isArray(value)) {
    ctx.issues.push({
      code: "INVALID_OBJECT_TYPE",
      message: `Expected JSON object (TypeSpec model "${model.name || "object"}") at ${jsonPath}, got ${value === null ? "null" : Array.isArray(value) ? "array" : typeof value}.`,
      path: jsonPath,
      severity: "error",
    });
    return;
  }

  let effectiveModel = model;
  const disc = getDiscriminator(ctx.program, model);
  if (disc) {
    const [inhDisc] = getDiscriminatedUnionFromInheritance(model, disc);
    const discVal = (value as Record<string, unknown>)[inhDisc.propertyName];
    if (typeof discVal === "string") {
      const derived = inhDisc.variants.get(discVal);
      if (derived) {
        effectiveModel = derived;
      }
    }
  }

  const obj = value as Record<string, unknown>;
  const knownWireProps = new Set<string>();

  for (const prop of walkPropertiesInherited(effectiveModel)) {
    if (!ctx.metadataInfo.isPayloadProperty(prop, ctx.visibility)) {
      continue;
    }
    const wireName = resolveEncodedName(ctx.program, prop, "application/json");
    knownWireProps.add(wireName);

    const ownerName = prop.model?.name || effectiveModel.name || "Model";
    const propProvenance = {
      symbol: `${ownerName}.${prop.name}`,
      location: extractTypeSpecSourceLocation(prop),
    };
    const isOptional =
      ctx.isPatchImplicitOptional ||
      prop.optional ||
      ctx.metadataInfo.isOptional(prop, ctx.visibility);
    const propVal = obj[wireName];

    if (propVal === undefined) {
      if (!isOptional) {
        recordValidationIssue(ctx, {
          code: "MISSING_REQUIRED_PROPERTY",
          message: `Missing required property "${wireName}" on model "${effectiveModel.name || "object"}" at ${jsonPath}.${wireName}.`,
          path: `${jsonPath}.${wireName}`,
          severity: "error",
          sourceLocation: propProvenance.location,
          symbolName: propProvenance.symbol,
          propertyLocation: propProvenance.location,
          propertySymbol: propProvenance.symbol,
        });
      }
      continue;
    }

    const propBaseCtx: ValidationContext = {
      ...ctx,
      currentProperty: propProvenance,
    };

    if (propVal === null) {
      // ARM services commonly serialize unset optional complex/string fields as null on wire.
      if (prop.type.kind === "Union") {
        validateUnionValue(propVal, prop.type, `${jsonPath}.${wireName}`, propBaseCtx);
      } else if (!isOptional) {
        recordValidationIssue(propBaseCtx, {
          code: "NULL_REQUIRED_PROPERTY",
          message: `Required property "${wireName}" is null at ${jsonPath}.${wireName}.`,
          path: `${jsonPath}.${wireName}`,
          severity: "error",
        });
      }
      continue;
    }

    // Honor property-level @encode(encoding, wireType) overrides (#8261) and validate property-level constraints (#28/#29).
    const propSecret =
      Boolean(ctx.inSecretSubtree) ||
      isSecret(ctx.program, prop) ||
      isSecret(ctx.program, prop.type) ||
      SECRET_DIAGNOSTIC_NAME_RE.test(wireName) ||
      SECRET_DIAGNOSTIC_NAME_RE.test(prop.name);
    const propCtx = propSecret ? { ...propBaseCtx, inSecretSubtree: true } : propBaseCtx;
    const beforeIssueCount = ctx.issues.length;
    validatePropertyLevelConstraints(propVal, prop, wireName, `${jsonPath}.${wireName}`, propCtx);
    const propEncode = getEncode(ctx.program, prop);
    const effectivePropType = propEncode ? propEncode.type : prop.type;
    validateValueAgainstType(propVal, effectivePropType, `${jsonPath}.${wireName}`, propCtx);
    // Backfill property provenance on any child issue emitted without an explicit location (e.g. scalar/array/constraint checks).
    for (let i = beforeIssueCount; i < ctx.issues.length; i++) {
      const iss = ctx.issues[i];
      if (!iss.sourceLocation && propProvenance.location) {
        iss.sourceLocation = propProvenance.location;
        iss.symbolName ??= propProvenance.symbol;
      }
      if (!iss.propertyLocation && propProvenance.location) {
        iss.propertyLocation = propProvenance.location;
        iss.propertySymbol ??= propProvenance.symbol;
      }
    }
  }

  if (effectiveModel.indexer) {
    const indexerSecret =
      Boolean(ctx.inSecretSubtree) || isSecret(ctx.program, effectiveModel.indexer.value);
    const itemCtx: ValidationContext = {
      ...ctx,
      visibility: ctx.visibility | Visibility.Item,
      ...(indexerSecret ? { inSecretSubtree: true } : {}),
    };
    for (const [k, v] of Object.entries(obj)) {
      if (!knownWireProps.has(k) && v !== undefined && v !== null) {
        validateValueAgainstType(v, effectiveModel.indexer.value, `${jsonPath}.${k}`, itemCtx);
      }
    }
  }
}

export function validateValueAgainstType(
  value: unknown,
  type: Type,
  jsonPath: string,
  ctx: ValidationContext,
): void {
  if (isUnknownType(type) || isVoidType(type)) {
    return;
  }

  if (type.kind === "Intrinsic") {
    if (isNullType(type) && value !== null) {
      ctx.issues.push({
        code: "EXPECTED_NULL",
        message: `Expected null at ${jsonPath}, got ${typeof value}.`,
        path: jsonPath,
        severity: "error",
      });
    }
    return;
  }

  if (type.kind === "String") {
    if (value !== type.value) {
      ctx.issues.push({
        code: "LITERAL_MISMATCH",
        message: `Expected string literal "${type.value}" at ${jsonPath}, got ${formatDiagnosticSample(value, ctx.inSecretSubtree)}.`,
        path: jsonPath,
        severity: "error",
      });
    }
    return;
  }

  if (type.kind === "Number") {
    if (value !== type.value) {
      ctx.issues.push({
        code: "LITERAL_MISMATCH",
        message: `Expected numeric literal ${type.value} at ${jsonPath}, got ${formatDiagnosticSample(value, ctx.inSecretSubtree)}.`,
        path: jsonPath,
        severity: "error",
      });
    }
    return;
  }

  if (type.kind === "Boolean") {
    if (value !== type.value) {
      ctx.issues.push({
        code: "LITERAL_MISMATCH",
        message: `Expected boolean literal ${String(type.value)} at ${jsonPath}, got ${formatDiagnosticSample(value, ctx.inSecretSubtree)}.`,
        path: jsonPath,
        severity: "error",
      });
    }
    return;
  }

  if (type.kind === "Scalar") {
    validateScalarValue(value, type, jsonPath, ctx);
    return;
  }

  if (type.kind === "Enum") {
    validateEnumValue(value, type, jsonPath, ctx);
    return;
  }

  if (type.kind === "Union") {
    validateUnionValue(value, type, jsonPath, ctx);
    return;
  }

  if (type.kind === "Tuple") {
    validateTupleValue(value, type, jsonPath, ctx);
    return;
  }

  if (type.kind === "Model") {
    const cycleKey = `${jsonPath}::${type.name || "anon"}`;
    if (ctx.activePairs.has(cycleKey)) {
      return;
    }
    ctx.activePairs.add(cycleKey);
    const modelCtx =
      isSecret(ctx.program, type) && !ctx.inSecretSubtree ? { ...ctx, inSecretSubtree: true } : ctx;
    validateModelValue(value, type, jsonPath, modelCtx);
    ctx.activePairs.delete(cycleKey);
  }
}

function hasWireJsonPayload(
  program: Program,
  metadataInfo: MetadataInfo,
  type: Type | undefined,
  visibility: Visibility,
): boolean {
  if (!type || isVoidType(type)) {
    return false;
  }
  if (type.kind !== "Model") {
    return true;
  }
  if (
    isArrayModelType(program, type) ||
    isRecordModelType(program, type) ||
    Boolean(type.indexer)
  ) {
    return true;
  }
  for (const prop of walkPropertiesInherited(type)) {
    if (metadataInfo.isPayloadProperty(prop, visibility)) {
      return true;
    }
  }
  return false;
}

function extractPathParamsForValidation(
  pathTemplate: string,
  actualUrl: string,
): Record<string, string> {
  const cleanTemplate = pathTemplate.split("?")[0].replace(/^\/+|\/+$/g, "");
  let rawPathname = new URL(actualUrl).pathname.replace(/^\/+|\/+$/g, "");
  // Strip any Canary proxy base-path prefix before `/subscriptions/` or `/providers/` when template starts there.
  const firstTemplateStatic = cleanTemplate.split("/")[0]?.toLowerCase();
  if (firstTemplateStatic === "subscriptions" || firstTemplateStatic === "providers") {
    const markerIdx = rawPathname.toLowerCase().indexOf(`${firstTemplateStatic}/`);
    if (markerIdx > 0) {
      rawPathname = rawPathname.slice(markerIdx);
    }
  }
  const templateSegs = cleanTemplate.split("/");
  const actualSegs = rawPathname.split("/");
  const extracted: Record<string, string> = {};

  if (templateSegs.length === actualSegs.length) {
    for (let i = 0; i < templateSegs.length; i++) {
      const m = /^\{([^}]+)\}$/.exec(templateSegs[i]);
      if (m) {
        extracted[m[1]] = safeDecodeUriSegment(actualSegs[i]);
      }
    }
    return extracted;
  }

  const paramNames: string[] = [];
  const regexStr = templateSegs
    .map((seg) => {
      const m = /^\{([^}]+)\}$/.exec(seg);
      if (m) {
        paramNames.push(m[1]);
        return "(.+?)";
      }
      return seg.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
    })
    .join("\\/");
  const match = new RegExp(`^${regexStr}$`, "i").exec(rawPathname);
  if (match) {
    paramNames.forEach((name, idx) => {
      extracted[name] = safeDecodeUriSegment(match[idx + 1]);
    });
  }
  return extracted;
}

function coerceHttpWireScalarString(rawVal: unknown, effectiveType: Type): unknown {
  if (typeof rawVal !== "string") {
    return rawVal;
  }
  if (effectiveType.kind === "Scalar") {
    if (hasScalarAncestorInSet(effectiveType, NUMERIC_SCALARS)) {
      if (/^[+-]?(?:\d+\.?\d*|\.\d+)(?:e[+-]?\d+)?$/i.test(rawVal.trim())) {
        return Number(rawVal);
      }
      return rawVal;
    }
    if (getRootScalarName(effectiveType) === "boolean") {
      if (rawVal === "true") return true;
      if (rawVal === "false") return false;
      return rawVal;
    }
  } else if (effectiveType.kind === "Number") {
    if (/^[+-]?(?:\d+\.?\d*|\.\d+)$/.test(rawVal.trim())) {
      return Number(rawVal);
    }
  } else if (effectiveType.kind === "Boolean") {
    if (rawVal === "true") return true;
    if (rawVal === "false") return false;
  } else if (effectiveType.kind === "Enum") {
    const members = [...effectiveType.members.values()];
    if (
      members.some((m) => typeof m.value === "number") &&
      /^[+-]?\d+(\.\d+)?$/.test(rawVal.trim())
    ) {
      return Number(rawVal);
    }
  } else if (effectiveType.kind === "Union") {
    for (const v of effectiveType.variants.values()) {
      const coerced = coerceHttpWireScalarString(rawVal, v.type);
      if (coerced !== rawVal) {
        return coerced;
      }
    }
  }
  return rawVal;
}

function validateSuppliedHttpParameter(
  rawVal: unknown,
  paramProp: ModelProperty,
  wireName: string,
  jsonPath: string,
  ctx: ValidationContext,
  coerceFromWireString: boolean,
  allowRedactedSecretBypass = true,
): void {
  const isParamSecret =
    Boolean(ctx.inSecretSubtree) ||
    isSecret(ctx.program, paramProp) ||
    isSecret(ctx.program, paramProp.type) ||
    SECRET_DIAGNOSTIC_NAME_RE.test(wireName) ||
    SECRET_DIAGNOSTIC_NAME_RE.test(paramProp.name);
  // Redacted secret values in wire traces (<redacted>) replace raw secret material;
  // generated examples pass allowRedactedSecretBypass=false so @pattern/@minLength/@maxLength are enforced!
  if (allowRedactedSecretBypass && rawVal === "<redacted>" && isParamSecret) {
    return;
  }
  const paramCtx = isParamSecret ? { ...ctx, inSecretSubtree: true } : ctx;
  const propEncode = getEncode(ctx.program, paramProp);
  const effectiveType = propEncode ? propEncode.type : paramProp.type;
  const coerced = coerceFromWireString ? coerceHttpWireScalarString(rawVal, effectiveType) : rawVal;

  validatePropertyLevelConstraints(coerced, paramProp, wireName, jsonPath, paramCtx);
  validateValueAgainstType(coerced, effectiveType, jsonPath, paramCtx);
}

export function validateStatusMonitorResultAgainstTypeSpec(
  service: LoadedTypeSpecService,
  operationId: string,
  monitorBody: unknown,
): TypeSpecSchemaIssue[] {
  const httpOp = service.operationsById.get(operationId);
  if (!httpOp) {
    return [];
  }

  const metadataInfo = createMetadataInfo(service.program);
  const respCtx: ValidationContext = {
    program: service.program,
    metadataInfo,
    visibility: Visibility.Read,
    isPatchImplicitOptional: false,
    strictEnumCase: false,
    issues: [],
    activePairs: new Set(),
  };

  const lroMeta = getLroMetadata(service.program, httpOp.operation);
  const okResp = matchHttpResponseForStatus(httpOp.responses, 200);
  const declaredOkBodyType = okResp?.responses.find((c) => c.body !== undefined)?.body?.type;
  const targetResultType = lroMeta?.logicalResult ?? declaredOkBodyType;

  if (!targetResultType || isVoidType(targetResultType)) {
    return [];
  }

  const monitorObj =
    monitorBody && typeof monitorBody === "object" && !Array.isArray(monitorBody)
      ? (monitorBody as Record<string, unknown>)
      : undefined;
  const logicalPath = lroMeta?.logicalPath;
  const unwrapped = monitorObj
    ? logicalPath && logicalPath in monitorObj
      ? monitorObj[logicalPath]
      : monitorObj.result !== undefined
        ? monitorObj.result
        : monitorObj.properties
    : undefined;

  if (unwrapped === undefined) {
    respCtx.issues.push({
      code: "MISSING_LRO_MONITOR_RESULT",
      message: `LRO status monitor for "${operationId}" completed without delivering required result payload.`,
      path: "$.monitor.result",
      severity: "error",
    });
    return respCtx.issues;
  }

  validateValueAgainstType(unwrapped, targetResultType, "$.monitor.result", respCtx);
  return respCtx.issues;
}

function matchHttpResponseForStatus(
  responses: HttpOperationResponse[],
  statusCode: number,
): HttpOperationResponse | undefined {
  for (const r of responses) {
    if (r.statusCodes === statusCode) {
      return r;
    }
  }
  for (const r of responses) {
    if (
      typeof r.statusCodes === "object" &&
      statusCode >= r.statusCodes.start &&
      statusCode <= r.statusCodes.end
    ) {
      return r;
    }
  }
  if (statusCode >= 400) {
    return responses.find((r) => r.statusCodes === "*");
  }
  return undefined;
}

export function validateWireExchangeAgainstTypeSpec(
  service: LoadedTypeSpecService,
  operationId: string,
  exchange: WireHttpExchange,
): {
  requestErrors: TypeSpecSchemaIssue[];
  responseErrors: TypeSpecSchemaIssue[];
} {
  const httpOp = service.operationsById.get(operationId);
  if (!httpOp) {
    return {
      requestErrors: [],
      responseErrors: [
        {
          code: "UNKNOWN_OPERATION",
          message: `Operation "${operationId}" not found in projected TypeSpec service.`,
          path: "$",
          severity: "error",
        },
      ],
    };
  }

  const metadataInfo = createMetadataInfo(service.program);
  const reqVisibility = resolveRequestVisibility(service.program, httpOp.operation, httpOp.verb);
  const patchOpts =
    httpOp.verb === "patch" ? getPatchOptions(service.program, httpOp.operation) : undefined;
  const isPatchImplicitOptional =
    httpOp.verb === "patch" && patchOpts?.implicitOptionality !== false;

  const reqCtx: ValidationContext = {
    program: service.program,
    metadataInfo,
    visibility: reqVisibility,
    isPatchImplicitOptional,
    strictEnumCase: false,
    issues: [],
    activePairs: new Set(),
  };

  // Validate path, query & header parameters on initial step (#8300).
  if (exchange.step === "initial") {
    const parsedUrl = new URL(exchange.request.url);
    const extractedPathParams = extractPathParamsForValidation(httpOp.path, exchange.request.url);
    for (const p of httpOp.parameters.parameters) {
      if (p.type === "path") {
        const pathVal =
          extractedPathParams[p.name] ??
          Object.entries(extractedPathParams).find(
            ([k]) => k.toLowerCase() === p.name.toLowerCase(),
          )?.[1];
        if (pathVal === undefined || pathVal === "") {
          if (!p.param.optional) {
            reqCtx.issues.push({
              code: "MISSING_REQUIRED_PATH_PARAM",
              message: `Missing required path parameter "${p.name}".`,
              path: `$.path.${p.name}`,
              severity: "error",
            });
          }
        } else {
          validateSuppliedHttpParameter(pathVal, p.param, p.name, `$.path.${p.name}`, reqCtx, true);
        }
      } else if (p.type === "query") {
        const val = parsedUrl.searchParams.get(p.name);
        if (val === null) {
          if (!p.param.optional) {
            reqCtx.issues.push({
              code: "MISSING_REQUIRED_QUERY_PARAM",
              message: `Missing required query parameter "${p.name}".`,
              path: `$.query.${p.name}`,
              severity: "error",
            });
          }
        } else {
          validateSuppliedHttpParameter(val, p.param, p.name, `$.query.${p.name}`, reqCtx, true);
        }
      } else if (p.type === "header" && p.name.toLowerCase() !== "content-type") {
        const val = findHeaderCaseInsensitive(exchange.request.headers, p.name);
        if (val === undefined) {
          if (!p.param.optional) {
            reqCtx.issues.push({
              code: "MISSING_REQUIRED_HEADER_PARAM",
              message: `Missing required request header "${p.name}".`,
              path: `$.headers.${p.name}`,
              severity: "error",
            });
          }
        } else {
          validateSuppliedHttpParameter(val, p.param, p.name, `$.headers.${p.name}`, reqCtx, true);
        }
      }
    }

    const reqBody = httpOp.parameters.body;
    if (reqBody && hasWireJsonPayload(service.program, metadataInfo, reqBody.type, reqVisibility)) {
      const bodyOptional = reqBody.property ? reqBody.property.optional : false;
      if (exchange.request.body === undefined) {
        if (!bodyOptional) {
          reqCtx.issues.push({
            code: "MISSING_REQUIRED_BODY",
            message: `Missing required request body on ${operationId}.`,
            path: "$.body",
            severity: "error",
          });
        }
      } else {
        const isBodySecret =
          (reqBody.property ? isSecret(service.program, reqBody.property) : false) ||
          isSecret(service.program, reqBody.type);
        validateValueAgainstType(
          exchange.request.body,
          reqBody.type,
          "$.body",
          isBodySecret ? { ...reqCtx, inSecretSubtree: true } : reqCtx,
        );
      }
    }
  }

  const respCtx: ValidationContext = {
    program: service.program,
    metadataInfo,
    visibility: Visibility.Read,
    isPatchImplicitOptional: false,
    strictEnumCase: false,
    issues: [],
    activePairs: new Set(),
  };

  // For follow-up resource GETs on PUT/PATCH (final-get or resource-get poll), find the matching GET operation on the same route if available.
  let targetRespOp = httpOp;
  if (
    (exchange.step === "final-get" || exchange.step === "poll") &&
    exchange.request.method === "GET" &&
    (httpOp.verb === "put" || httpOp.verb === "patch")
  ) {
    const siblingGet = service.httpOperations.find(
      (candidate) => candidate.verb === "get" && candidate.path === httpOp.path,
    );
    if (siblingGet) {
      targetRespOp = siblingGet;
    }
  }

  const matchedResp = matchHttpResponseForStatus(targetRespOp.responses, exchange.response.status);
  if (!matchedResp || (matchedResp.statusCodes === "*" && exchange.response.status < 400)) {
    // Report undeclared response statuses on non-error responses or follow-up LRO/page exchanges (#8322).
    if (exchange.response.status < 400 || exchange.step !== "initial") {
      respCtx.issues.push({
        code: "UNDECLARED_RESPONSE_STATUS",
        message: `HTTP ${exchange.response.status} on "${operationId}" (${exchange.step}) is not declared in TypeSpec response contract.`,
        path: "$.response.status",
        severity: "error",
      });
    }
  } else {
    const respBody = matchedResp.responses.find((c) => c.body !== undefined)?.body;
    const allowsEmptyBody =
      matchedResp.responses.length === 0 ||
      matchedResp.responses.some(
        (c) =>
          !c.body ||
          isVoidType(c.body.type) ||
          isNullType(c.body.type) ||
          Boolean(c.body.property?.optional) ||
          (c.body.type.kind === "Union" &&
            [...c.body.type.variants.values()].some(
              (v) => isVoidType(v.type) || isNullType(v.type),
            )),
      );

    if (respBody && !isVoidType(respBody.type)) {
      if (exchange.response.body !== undefined) {
        const isRespBodySecret =
          (respBody.property ? isSecret(service.program, respBody.property) : false) ||
          isSecret(service.program, respBody.type);
        validateValueAgainstType(
          exchange.response.body,
          respBody.type,
          "$.response.body",
          isRespBodySecret ? { ...respCtx, inSecretSubtree: true } : respCtx,
        );
      } else if (exchange.response.rawTextSnippet !== undefined) {
        respCtx.issues.push({
          code: "INVALID_JSON_RESPONSE_BODY",
          message: `HTTP ${exchange.response.status} on "${operationId}" (${exchange.step}) returned non-JSON text when TypeSpec declares a JSON response model.`,
          path: "$.response.body",
          severity: "error",
        });
      } else if (!allowsEmptyBody) {
        respCtx.issues.push({
          code: "MISSING_REQUIRED_RESPONSE_BODY",
          message: `HTTP ${exchange.response.status} on "${operationId}" (${exchange.step}) returned an empty body, but TypeSpec requires a response body.`,
          path: "$.response.body",
          severity: "error",
        });
      }
    }
  }

  return {
    requestErrors: reqCtx.issues,
    responseErrors: respCtx.issues,
  };
}

export interface TypeSpecExampleDocument {
  title?: string;
  operationId?: string;
  parameters?: Record<string, unknown>;
  responses?: Record<
    string,
    {
      headers?: Record<string, string>;
      body?: unknown;
    }
  >;
}

export function validateExampleAgainstTypeSpec(
  service: LoadedTypeSpecService,
  operationId: string,
  exampleDoc: TypeSpecExampleDocument,
): TypeSpecSchemaIssue[] {
  const issues: TypeSpecSchemaIssue[] = [];
  const httpOp = service.operationsById.get(operationId);
  if (!httpOp) {
    issues.push({
      code: "UNKNOWN_OPERATION",
      message: `Operation "${operationId}" does not exist in TypeSpec for version ${service.apiVersion}.`,
      path: "$.operationId",
      severity: "error",
    });
    return issues;
  }

  const metadataInfo = createMetadataInfo(service.program);
  const reqVisibility = resolveRequestVisibility(service.program, httpOp.operation, httpOp.verb);
  const patchOpts =
    httpOp.verb === "patch" ? getPatchOptions(service.program, httpOp.operation) : undefined;
  const isPatchImplicitOptional =
    httpOp.verb === "patch" && patchOpts?.implicitOptionality !== false;

  const params = exampleDoc.parameters ?? {};

  const paramValidationCtx: ValidationContext = {
    program: service.program,
    metadataInfo,
    visibility: reqVisibility,
    isPatchImplicitOptional,
    strictEnumCase: true,
    issues,
    activePairs: new Set(),
  };

  for (const p of httpOp.parameters.parameters) {
    if (p.type === "header" && p.name.toLowerCase() === "content-type") {
      continue;
    }
    const wireParamName = p.name;
    const val = params[wireParamName] ?? params[p.param.name];
    if (val === undefined) {
      if (!p.param.optional) {
        issues.push({
          code: "MISSING_EXAMPLE_PARAMETER",
          message: `Example omits required ${p.type} parameter "${wireParamName}".`,
          path: `$.parameters.${wireParamName}`,
          severity: "error",
        });
      }
    } else {
      validateSuppliedHttpParameter(
        val,
        p.param,
        wireParamName,
        `$.parameters.${wireParamName}`,
        paramValidationCtx,
        true,
        false,
      );
    }
  }

  const reqBody = httpOp.parameters.body;
  if (reqBody && hasWireJsonPayload(service.program, metadataInfo, reqBody.type, reqVisibility)) {
    const bodyParamName = resolveBodyParameterName(service.tcgcContext, reqBody.property);
    const bodyVal = params[bodyParamName] ?? params.parameters ?? params.resource ?? params.body;
    const bodyOptional = reqBody.property ? reqBody.property.optional : false;
    if (bodyVal === undefined) {
      if (!bodyOptional) {
        issues.push({
          code: "MISSING_EXAMPLE_BODY",
          message: `Example omits required request body parameter "${bodyParamName}".`,
          path: `$.parameters.${bodyParamName}`,
          severity: "error",
        });
      }
    } else {
      const bodyCtx: ValidationContext = {
        program: service.program,
        metadataInfo,
        visibility: reqVisibility,
        isPatchImplicitOptional,
        strictEnumCase: true,
        issues,
        activePairs: new Set(),
      };
      validateValueAgainstType(bodyVal, reqBody.type, `$.parameters.${bodyParamName}`, bodyCtx);
    }
  }

  const responses = exampleDoc.responses ?? {};
  for (const [statusKey, respEntry] of Object.entries(responses)) {
    const statusNum = Number(statusKey);
    const matchedResp = Number.isFinite(statusNum)
      ? matchHttpResponseForStatus(httpOp.responses, statusNum)
      : undefined;
    if (!matchedResp || matchedResp.statusCodes === "*") {
      issues.push({
        code: "UNDOCUMENTED_EXAMPLE_STATUS",
        message: `Example response status "${statusKey}" is not declared on TypeSpec operation "${operationId}".`,
        path: `$.responses.${statusKey}`,
        severity: "error",
      });
      continue;
    }

    const exampleRespHeaders = respEntry?.headers ?? {};
    const exampleHeadersByLower = new Map<string, string>();
    for (const [hk, hv] of Object.entries(exampleRespHeaders)) {
      exampleHeadersByLower.set(hk.toLowerCase(), hv);
    }

    if (matchedResp.responses.length > 0) {
      const anyAltSatisfiesRequiredHeaders = matchedResp.responses.some((c) =>
        Object.entries(c.headers ?? {}).every(
          ([hWire, hProp]) => hProp.optional || exampleHeadersByLower.has(hWire.toLowerCase()),
        ),
      );
      if (!anyAltSatisfiesRequiredHeaders) {
        const missingRequired = Object.entries(matchedResp.responses[0].headers ?? {})
          .filter(
            ([hWire, hProp]) => !hProp.optional && !exampleHeadersByLower.has(hWire.toLowerCase()),
          )
          .map(([hWire]) => hWire);
        for (const miss of missingRequired) {
          issues.push({
            code: "MISSING_EXAMPLE_RESPONSE_HEADER",
            message: `Example response status "${statusKey}" on "${operationId}" omits required response header "${miss}".`,
            path: `$.responses.${statusKey}.headers.${miss}`,
            severity: "error",
          });
        }
      }

      const declaredHeadersByLower = new Map<
        string,
        {
          wireName: string;
          prop: (typeof matchedResp.responses)[number]["headers"] extends
            | Record<string, infer P>
            | undefined
            ? P
            : never;
        }
      >();
      for (const c of matchedResp.responses) {
        for (const [hWire, hProp] of Object.entries(c.headers ?? {})) {
          if (!declaredHeadersByLower.has(hWire.toLowerCase())) {
            declaredHeadersByLower.set(hWire.toLowerCase(), { wireName: hWire, prop: hProp });
          }
        }
      }

      const respHeaderCtx: ValidationContext = {
        program: service.program,
        metadataInfo,
        visibility: Visibility.Read,
        isPatchImplicitOptional: false,
        strictEnumCase: true,
        issues,
        activePairs: new Set(),
      };
      for (const [rawKey, rawVal] of Object.entries(exampleRespHeaders)) {
        const matchedHeader = declaredHeadersByLower.get(rawKey.toLowerCase());
        if (matchedHeader) {
          validateSuppliedHttpParameter(
            rawVal,
            matchedHeader.prop,
            matchedHeader.wireName,
            `$.responses.${statusKey}.headers.${matchedHeader.wireName}`,
            respHeaderCtx,
            true,
            false,
          );
        }
      }
    }

    const declaredBody = matchedResp.responses.find((c) => c.body !== undefined)?.body;
    const hasDeclaredBody = Boolean(declaredBody && !isVoidType(declaredBody.type));
    const allowsEmptyBody =
      matchedResp.responses.length === 0 ||
      matchedResp.responses.some(
        (c) =>
          !c.body ||
          isVoidType(c.body.type) ||
          isNullType(c.body.type) ||
          Boolean(c.body.property?.optional) ||
          (c.body.type.kind === "Union" &&
            [...c.body.type.variants.values()].some(
              (v) => isVoidType(v.type) || isNullType(v.type),
            )),
      );

    if (!hasDeclaredBody && respEntry?.body !== undefined) {
      issues.push({
        code: "RESPONSE_SCHEMA_NOT_IN_TYPESPEC",
        message: `Response status "${statusKey}" on "${operationId}" includes a JSON body in the live example, but TypeSpec declares no response body for ${statusKey}.`,
        path: `$.responses.${statusKey}.body`,
        severity: "error",
      });
      continue;
    }

    if (hasDeclaredBody && declaredBody) {
      if (respEntry?.body === undefined) {
        if (!allowsEmptyBody) {
          issues.push({
            code: "MISSING_EXAMPLE_RESPONSE_BODY",
            message: `Example response status "${statusKey}" on "${operationId}" omits required response body.`,
            path: `$.responses.${statusKey}.body`,
            severity: "error",
          });
        }
      } else {
        const respCtx: ValidationContext = {
          program: service.program,
          metadataInfo,
          visibility: Visibility.Read,
          isPatchImplicitOptional: false,
          strictEnumCase: true,
          issues,
          activePairs: new Set(),
        };
        validateValueAgainstType(
          respEntry.body,
          declaredBody.type,
          `$.responses.${statusKey}.body`,
          respCtx,
        );
      }
    }
  }

  return issues;
}
