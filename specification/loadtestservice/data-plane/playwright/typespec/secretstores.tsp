import "@typespec/rest";
import "@typespec/http";
import "@typespec/versioning";
import "@azure-tools/typespec-azure-core";
import "./models.tsp";
import "./systemdata.tsp";
import "./identity.tsp";

using Azure.Core;
using TypeSpec.Http;
using TypeSpec.Rest;
using TypeSpec.Versioning;

namespace Playwright;

@doc("A secret store that groups Azure Key Vault secret references by domain.")
@added(Versions.v2026_12_01_preview)
@resource("secret-stores")
model SecretStore {
  @doc("The secret store ID in GUID format.")
  @key("secretStoreId")
  @visibility(Lifecycle.Read)
  id: Azure.Core.uuid;

  @doc("The secret store name.")
  @maxLength(24)
  @pattern("^[a-zA-Z0-9][a-zA-Z0-9-]{1,22}[a-zA-Z0-9]$")
  @visibility(Lifecycle.Read, Lifecycle.Create, Lifecycle.Update)
  name: string;

  @doc("The secret store description.")
  @maxLength(200)
  @visibility(Lifecycle.Read, Lifecycle.Create, Lifecycle.Update)
  description?: string;

  @doc("The secret references grouped by domain.")
  @visibility(Lifecycle.Read, Lifecycle.Create, Lifecycle.Update)
  domainSecrets: Record<DomainSecrets>;

  @doc("The managed identity used to read the Azure Key Vault secrets referenced by this secret store.")
  @visibility(Lifecycle.Read, Lifecycle.Create, Lifecycle.Update)
  keyVaultReferenceIdentity: ManagedIdentity;

  @doc("The read-only creation and modification metadata.")
  @visibility(Lifecycle.Read)
  systemData: SystemData;
}

@doc("The Azure Key Vault secret references for a single domain.")
@added(Versions.v2026_12_01_preview)
model DomainSecrets {
  @doc("The Azure Key Vault secret URIs keyed by secret name.")
  @visibility(Lifecycle.Read, Lifecycle.Create, Lifecycle.Update)
  secrets: Record<url>;
}

// Operations ////////////////////

@doc("Operations for secret stores. Requires Microsoft Entra authentication and Playwright workspace access.")
@added(Versions.v2026_12_01_preview)
interface SecretStores {
  @doc("Creates or updates a secret store and returns it.")
  createOrUpdate is Operations.ResourceCreateOrUpdate<SecretStore>;

  @doc("Gets a secret store.")
  get is Operations.ResourceRead<SecretStore>;

  @doc("Deletes a secret store.")
  delete is Operations.ResourceDelete<SecretStore>;

  @doc("Lists secret stores. Default page size is 10. Use nextLink in response to fetch additional results.")
  list is Operations.ResourceList<SecretStore>;
}
