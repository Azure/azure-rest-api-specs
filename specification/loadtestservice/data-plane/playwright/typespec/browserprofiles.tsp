import "@typespec/rest";
import "@typespec/http";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-core";
import "./models.tsp";
import "./systemdata.tsp";

using Azure.Core;
using TypeSpec.Http;
using TypeSpec.Rest;
using TypeSpec.Versioning;

namespace Playwright;

@doc("A reusable browser profile that stores saved browser state for browser sessions.")
@added(Versions.v2026_12_01_preview)
@resource("browser-profiles")
model BrowserProfile {
  @doc("The browser profile ID in GUID format.")
  @key("browserProfileId")
  @visibility(Lifecycle.Read)
  id: Azure.Core.uuid;

  @doc("The browser profile name.")
  @maxLength(24)
  @pattern("^[a-zA-Z0-9][a-zA-Z0-9-]{1,22}[a-zA-Z0-9]$")
  @visibility(Lifecycle.Read, Lifecycle.Create, Lifecycle.Update)
  name: string;

  @doc("The browser profile description.")
  @maxLength(200)
  @visibility(Lifecycle.Read, Lifecycle.Create, Lifecycle.Update)
  description?: string;

  @doc("The browser type the profile was created for. Can only be set at creation.")
  @visibility(Lifecycle.Read, Lifecycle.Create)
  browserType?: BrowserType;

  @doc("The operating system the profile was created for. Can only be set at creation.")
  @visibility(Lifecycle.Read, Lifecycle.Create)
  operatingSystem?: OS;

  @doc("The time in UTC when browser state was last saved to the profile.")
  @visibility(Lifecycle.Read)
  lastSavedAt?: utcDateTime;

  @doc("The ID of the browser session that last saved its changes to the profile.")
  @visibility(Lifecycle.Read)
  lastSavedSessionId?: string;

  @doc("The URI of the archive that holds the saved browser state.")
  @visibility(Lifecycle.Read)
  archiveUri?: url;

  @doc("The SHA-256 hash of the archive that holds the saved browser state.")
  @visibility(Lifecycle.Read)
  archiveSha256?: string;

  @doc("The read-only creation and modification metadata.")
  @visibility(Lifecycle.Read)
  systemData: SystemData;
}

// Operations ////////////////////

@doc("Operations for browser profiles. Requires Microsoft Entra authentication and Playwright workspace access.")
@added(Versions.v2026_12_01_preview)
interface BrowserProfiles {
  @doc("Creates or updates a browser profile and returns it.")
  createOrUpdate is Operations.ResourceCreateOrUpdate<BrowserProfile>;

  @doc("Gets a browser profile.")
  get is Operations.ResourceRead<BrowserProfile>;

  @doc("Deletes a browser profile.")
  delete is Operations.ResourceDelete<BrowserProfile>;

  @doc("Lists browser profiles. Default page size is 10. Use nextLink in response to fetch additional results.")
  list is Operations.ResourceList<BrowserProfile>;
}
