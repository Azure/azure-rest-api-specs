import { setTimeout as delay } from "node:timers/promises";
import {
  assertTrustedArmOrigin,
  getArmBearerToken,
  parseRetryAfterMs,
  resolveArmRelativeOrAbsoluteUrl,
} from "./auth-and-http.ts";
import type { CoverageLedger, ProviderRegistrationRecord } from "./types.ts";

const PROVIDER_API_VERSION = "2021-04-01";
const PROVIDER_NAMESPACE_RE = /^[A-Za-z0-9.]+$/;
const DEFAULT_TIMEOUT_MS = 10 * 60_000;
const DEFAULT_POLL_INTERVAL_MS = 3_000;

export interface EnsureProviderRegisteredOptions {
  subscriptionId: string;
  providerNamespace: string;
  armBaseUrl: string;
  armTokenResource?: string;
  allowedArmOrigins?: string[];
  bearerToken?: string;
  timeoutMs?: number;
  pollIntervalMs?: number;
}

interface ProviderStateResponse {
  namespace?: string;
  registrationState?: string;
}

function validateProviderRegistrationTarget(options: EnsureProviderRegisteredOptions): void {
  if (!options.subscriptionId.trim()) {
    throw new Error("Provider registration requires a non-empty subscriptionId.");
  }
  if (!PROVIDER_NAMESPACE_RE.test(options.providerNamespace)) {
    throw new Error(
      `Invalid provider namespace "${options.providerNamespace}": expected letters, digits, and dots only.`,
    );
  }
}

function providerMetadataPath(subscriptionId: string, providerNamespace: string): string {
  return `/subscriptions/${encodeURIComponent(subscriptionId)}/providers/${encodeURIComponent(providerNamespace)}?api-version=${PROVIDER_API_VERSION}`;
}

function providerRegisterPath(subscriptionId: string, providerNamespace: string): string {
  return `/subscriptions/${encodeURIComponent(subscriptionId)}/providers/${encodeURIComponent(providerNamespace)}/register?api-version=${PROVIDER_API_VERSION}`;
}

function headersToRecord(headers: Headers): Record<string, string> {
  const result: Record<string, string> = {};
  headers.forEach((value, key) => {
    result[key.toLowerCase()] = value;
  });
  return result;
}

async function readResponseBody(resp: Response): Promise<unknown> {
  const text = await resp.text();
  if (!text) {
    return undefined;
  }
  try {
    return JSON.parse(text) as unknown;
  } catch {
    return text;
  }
}

function formatArmFailure(action: string, namespace: string, status: number, body: unknown): Error {
  return new Error(
    `${action} for provider "${namespace}" failed: HTTP ${status} ${JSON.stringify(body ?? "")}`,
  );
}

async function requestProviderState(
  options: EnsureProviderRegisteredOptions,
): Promise<{ state: string; headers: Record<string, string> }> {
  const url = resolveArmRelativeOrAbsoluteUrl(
    options.armBaseUrl,
    providerMetadataPath(options.subscriptionId, options.providerNamespace),
  );
  assertTrustedArmOrigin(url, options.armBaseUrl, options.allowedArmOrigins);
  const token = getArmBearerToken({
    explicitToken: options.bearerToken,
    subscriptionId: options.subscriptionId,
    armBaseUrl: options.armBaseUrl,
    tokenResource: options.armTokenResource,
  });
  const resp = await fetch(url, {
    method: "GET",
    headers: {
      Accept: "application/json",
      Authorization: `Bearer ${token}`,
    },
    signal: AbortSignal.timeout(30_000),
  });
  const body = await readResponseBody(resp);
  if (!resp.ok) {
    throw formatArmFailure(
      "Provider registration state query",
      options.providerNamespace,
      resp.status,
      body,
    );
  }
  const stateBody = body as ProviderStateResponse | undefined;
  const state = stateBody?.registrationState?.trim();
  if (!state) {
    throw new Error(
      `Provider registration state query for "${options.providerNamespace}" returned no registrationState.`,
    );
  }
  return { state, headers: headersToRecord(resp.headers) };
}

async function submitProviderRegistration(
  options: EnsureProviderRegisteredOptions,
): Promise<Record<string, string>> {
  const url = resolveArmRelativeOrAbsoluteUrl(
    options.armBaseUrl,
    providerRegisterPath(options.subscriptionId, options.providerNamespace),
  );
  assertTrustedArmOrigin(url, options.armBaseUrl, options.allowedArmOrigins);
  const token = getArmBearerToken({
    explicitToken: options.bearerToken,
    subscriptionId: options.subscriptionId,
    armBaseUrl: options.armBaseUrl,
    tokenResource: options.armTokenResource,
  });
  const resp = await fetch(url, {
    method: "POST",
    headers: {
      Accept: "application/json",
      Authorization: `Bearer ${token}`,
      "Content-Length": "0",
    },
    signal: AbortSignal.timeout(30_000),
  });
  const body = await readResponseBody(resp);
  if (!resp.ok) {
    throw formatArmFailure("Provider registration", options.providerNamespace, resp.status, body);
  }
  return headersToRecord(resp.headers);
}

export async function ensureProviderRegistered(
  options: EnsureProviderRegisteredOptions,
): Promise<ProviderRegistrationRecord> {
  validateProviderRegistrationTarget(options);
  const startedAt = new Date().toISOString();
  const timeoutMs = options.timeoutMs ?? DEFAULT_TIMEOUT_MS;
  const pollIntervalMs = options.pollIntervalMs ?? DEFAULT_POLL_INTERVAL_MS;
  const deadline = Date.now() + timeoutMs;
  let attemptCount = 1;
  let { state: initialState, headers } = await requestProviderState(options);
  const originalInitialState = initialState;
  const normalizedInitial = initialState.toLowerCase();

  if (normalizedInitial === "registered") {
    return {
      providerNamespace: options.providerNamespace,
      initialState,
      finalState: initialState,
      action: "already_registered",
      startedAt,
      completedAt: new Date().toISOString(),
      attemptCount,
    };
  }

  let action: ProviderRegistrationRecord["action"];
  if (normalizedInitial === "registering") {
    action = "waited_for_existing_registration";
  } else {
    action = "registered";
    headers = await submitProviderRegistration(options);
    attemptCount++;
  }

  while (Date.now() < deadline) {
    const waitMs = parseRetryAfterMs(headers, pollIntervalMs);
    await delay(Math.min(waitMs, Math.max(0, deadline - Date.now())));
    if (Date.now() >= deadline) {
      break;
    }
    const current = await requestProviderState(options);
    attemptCount++;
    initialState = current.state;
    headers = current.headers;
    if (initialState.toLowerCase() === "registered") {
      return {
        providerNamespace: options.providerNamespace,
        initialState: originalInitialState,
        finalState: initialState,
        action,
        startedAt,
        completedAt: new Date().toISOString(),
        attemptCount,
      };
    }
  }

  throw new Error(
    `Provider registration for "${options.providerNamespace}" timed out after ${timeoutMs}ms; last state was "${initialState}".`,
  );
}

export function upsertProviderRegistrationRecord(
  ledger: CoverageLedger,
  record: ProviderRegistrationRecord,
): void {
  const records = ledger.providerRegistrations ?? [];
  const idx = records.findIndex(
    (item) => item.providerNamespace.toLowerCase() === record.providerNamespace.toLowerCase(),
  );
  if (idx >= 0) {
    const existing = records[idx];
    if (record.action !== "already_registered" || existing.action === "already_registered") {
      records[idx] = record;
    }
  } else {
    records.push(record);
  }
  ledger.providerRegistrations = records;
}

export function resolveFixtureProviderNamespace(
  kind: string,
  customResourcePath?: string,
): string | undefined {
  switch (kind) {
    case "managed-identity":
      return "Microsoft.ManagedIdentity";
    case "vnet-subnet":
    case "private-endpoint":
      return "Microsoft.Network";
    case "storage-account":
      return "Microsoft.Storage";
    case "log-analytics":
      return "Microsoft.OperationalInsights";
    case "key-vault":
      return "Microsoft.KeyVault";
    case "custom":
    case "generic-arm-resource": {
      if (!customResourcePath) {
        return undefined;
      }
      const match = /(?:^|\/)providers\/([^/]+)(?:\/|$)/i.exec(customResourcePath.trim());
      return match?.[1];
    }
    default:
      return undefined;
  }
}
