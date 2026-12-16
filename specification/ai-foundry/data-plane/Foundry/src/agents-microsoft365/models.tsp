import "../agents/models.tsp";

using TypeSpec.Http;

namespace Azure.AI.Projects;

// ---------------------------------------------------------------------------
// Enums
// ---------------------------------------------------------------------------

/** The publish scope for the generated Microsoft Teams app. */
union Microsoft365PublishScope {
  string,

  /** Publish the app for the acting user only. */
  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  personal: "Personal",

  /** Publish the app to a shared scope within the organization. */
  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  shared: "Shared",

  /** Publish the app tenant-wide. */
  #suppress "@azure-tools/typespec-foundry-core/enum-value-casing" "Back compat: Existing wire value; changing it would break clients."
  tenant: "Tenant",
}

// ---------------------------------------------------------------------------
// Request models
// ---------------------------------------------------------------------------

/**
 * A set of delegated permission scopes requested from a single resource application.
 */
model Microsoft365PermissionScopes {
  /** Application id of the resource that exposes the requested delegated scopes. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  resourceAppId: string;

  /** Delegated scope names requested from the resource application. Must not be empty. */
  scopes: string[];
}

/**
 * Request body for publishing a Foundry agent to Microsoft 365 / Microsoft Teams. The agent is
 * identified by the `agent_name` in the route and resolved server-side, so the agent id, bot id, and
 * app-registration id are not supplied in the body.
 */
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Added for back compat."
model Microsoft365PublishRequest {
  /**
   * Display name used as the published Teams app name. When omitted, the agent name from the route is
   * used.
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  agentDisplayName?: string;

  /**
   * ARM resource id of the Azure Bot Service that fronts this agent in Microsoft Teams. Required for
   * workspaces on the default bot-based Teams backend; optional for workspaces on the API-based backend.
   * Must not be supplied when `publishAsAutopilot` is true.
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  botServiceArmId?: string;

  /**
   * When true, the agent is published as an autopilot (digital worker) agent: the bot id is taken from
   * the agent's blueprint identity and the generated Teams manifest is marked as a digital worker.
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  publishAsAutopilot?: boolean;

  /**
   * Activity-protocol access boundaries to apply to the agent when publishing as an autopilot agent.
   * An empty list clears the existing boundaries. When omitted, the existing boundaries are left
   * unchanged.
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  accessBoundaries?: ActivityProtocolAccessBoundary[];

  /**
   * Exact selection of delegated permission scopes to grant to the autopilot blueprint. May only be
   * supplied when `publishAsAutopilot` is true. When omitted or empty, the platform's default
   * permission set is used. Mandatory platform permissions are always granted and are not affected by
   * this value.
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  optionalPermissionScopes?: Microsoft365PermissionScopes[];

  /** Publish scope for the Teams app. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  publishScope: Microsoft365PublishScope;

  /**
   * Controls how the published agent responds to Teams messages: when true it responds to all messages
   * on its surfaces, when false only when it is at-mentioned. When omitted, the agent's existing Teams
   * message-notification setting is left unchanged.
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  canRespondWithoutMention?: boolean;

  /**
   * App version (for example `1.2.3`) written into the Teams manifest. May contain only digits and
   * periods, must not start with `0`, and must end with a digit. When omitted, a platform default is
   * used.
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  appVersion?: string;

  /** Short, one-line description shown in the Teams app listing. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  shortDescription?: string;

  /** Full description shown on the Teams app details page. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  fullDescription?: string;

  /** Display name of the developer / publisher shown in the Teams app listing. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  developerName?: string;

  /** Developer / publisher website URL shown in the Teams app listing. Must be an https URL. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  #suppress "@azure-tools/typespec-client-generator-core/csharp-no-url-suffix" "Wire field name uses the 'Url' suffix; renaming would break the documented contract."
  developerWebsiteUrl?: url;

  /** Privacy policy URL shown in the Teams app listing. Must be an http or https URL. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  #suppress "@azure-tools/typespec-client-generator-core/csharp-no-url-suffix" "Wire field name uses the 'Url' suffix; renaming would break the documented contract."
  privacyUrl?: url;

  /** Terms-of-use URL shown in the Teams app listing. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  #suppress "@azure-tools/typespec-client-generator-core/csharp-no-url-suffix" "Wire field name uses the 'Url' suffix; renaming would break the documented contract."
  termsOfUseUrl?: url;

  /**
   * Optional base64-encoded PNG used as the color (full-bleed) icon in the Teams app package. Must be a
   * 192x192 PNG (perfect square, no border or rounded corners). Max 1 MB after decode. When omitted, the
   * platform default color icon is used.
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  colorIconBase64?: string;

  /**
   * Optional base64-encoded PNG used as the outline icon in the Teams app package. Must be a 32x32 PNG.
   * Max 1 MB after decode. When omitted, the platform default outline icon is used.
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  outlineIconBase64?: string;
}

// ---------------------------------------------------------------------------
// Response models
// ---------------------------------------------------------------------------

/** Response from publishing an agent to Microsoft 365 / Microsoft Teams. */
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Added for back compat."
model Microsoft365PublishResponse {
  /** The Microsoft 365 title id of the published app. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  titleId?: string;

  /** The Microsoft Teams app id of the published app. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  teamsAppId?: string;
}

/** The generated Microsoft 365 app package (Microsoft Teams app zip). */
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Added for back compat."
model Microsoft365AppPackageResponse {
  /** The media type of the returned package content. */
  @header("Content-Type")
  content_type: "application/zip";

  /** The Microsoft Teams app package zip content. */
  @body
  content: bytes;
}

/**
 * Default and previously-published values used to pre-populate a Microsoft 365 publish request for a
 * Foundry agent.
 */
model Microsoft365PublishDefaults {
  /** The publish scope. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  appPublishScope?: Microsoft365PublishScope;

  /** The agent name. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  agentName?: string;

  /**
   * The user-facing display name for the agent. Defaults to the agent name if not previously
   * overridden.
   */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  agentDisplayName?: string;

  /** The app-registration client id associated with the agent. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  appRegistrationClientId?: string;

  /** ARM resource id of the Azure Bot Service associated with the previously-published app, if any. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  botServiceArmId?: string;

  /** The most recently published app version. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  appVersion?: string;

  /** The recommended next app version (the most recent app version, incremented). */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  recommendedNextAppVersion?: string;

  /** The Microsoft 365 title id of the previously-published app, if any. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  titleId?: string;

  /** The Microsoft Teams app id of the previously-published app, if any. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  teamsAppId?: string;

  /** Short, one-line description shown in the Teams app listing. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  shortDescription?: string;

  /** Full description shown on the Teams app details page. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  fullDescription?: string;

  /** Display name of the developer / publisher. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  developerName?: string;

  /** Developer / publisher website URL. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  #suppress "@azure-tools/typespec-client-generator-core/csharp-no-url-suffix" "Wire field name uses the 'Url' suffix; renaming would break the documented contract."
  developerWebsiteUrl?: url;

  /** Privacy policy URL. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  #suppress "@azure-tools/typespec-client-generator-core/csharp-no-url-suffix" "Wire field name uses the 'Url' suffix; renaming would break the documented contract."
  privacyUrl?: url;

  /** Terms-of-use URL. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Back compat: Existing name predates the snake_case property convention; renaming it would change the wire or SDK contract."
  #suppress "@azure-tools/typespec-client-generator-core/csharp-no-url-suffix" "Wire field name uses the 'Url' suffix; renaming would break the documented contract."
  termsOfUseUrl?: url;
}
