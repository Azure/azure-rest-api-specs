// FIXME: Operations in this file are not detected as a resource operation, please confirm the conversion result manually

import "@azure-tools/typespec-azure-core";
import "@typespec/rest";
import "./models.tsp";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";

using TypeSpec.Rest;
using TypeSpec.Http;
using Azure.ResourceManager;
using TypeSpec.OpenAPI;
using TypeSpec.Versioning;

namespace Microsoft.Sql;

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@armResourceOperations(#{ omitTags: true })
@Azure.ResourceManager.Legacy.feature(Features.DeletedServers)
interface DeletedServersOperationGroup {
  /**
   * Gets a list of all deleted servers in a subscription.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped GET operation Microsoft.Sql.DeletedServersOperationGroup.list and its existing wire contract while ARM resource operation registration is migrated."
  @tag("DeletedServers")
  @autoRoute
  @get
  @action("deletedServers")
  @list
  list is ArmProviderActionSync<
    Response = ResourceListResult<DeletedServer>,
    Scope = SubscriptionActionScope
  >;
}

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@armResourceOperations(#{ omitTags: true })
@Azure.ResourceManager.Legacy.feature(Features.LocationCapabilities)
interface CapabilitiesOperationGroup {
  /**
   * Gets the subscription capabilities available for the specified location.
   */
  @tag("LocationCapabilities")
  @autoRoute
  @get
  @action("capabilities")
  listByLocation is ArmProviderActionSync<
    Response = LocationCapabilities,
    Scope = SubscriptionActionScope,
    Parameters = {
      /**
       * The location name whose capabilities are retrieved.
       */
      @path
      @segment("locations")
      locationName: Azure.Core.azureLocation;

      /**
       * If specified, restricts the response to only include the selected item.
       */
      @query("include")
      include?: CapabilityGroup;
    }
  >;
}

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@armResourceOperations(#{ omitTags: true })
@Azure.ResourceManager.Legacy.feature(Features.LongTermRetentionBackups)
interface LongTermRetentionBackupsOperationGroup {
  /**
   * Lists the long term retention backups for a given location.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped GET operation Microsoft.Sql.LongTermRetentionBackupsOperationGroup.listByLocation and its existing wire contract while ARM resource operation registration is migrated."
  @tag("LongTermRetentionBackups")
  @autoRoute
  @get
  @action("longTermRetentionBackups")
  @list
  listByLocation is ArmProviderActionSync<
    Response = LongTermRetentionBackupListResult,
    Scope = SubscriptionActionScope,
    Parameters = {
      /**
       * The location of the database
       */
      @path
      @segment("locations")
      locationName: Azure.Core.azureLocation;

      /**
       * Whether or not to only get the latest backup for each database.
       */
      @query("onlyLatestPerDatabase")
      onlyLatestPerDatabase?: boolean;

      /**
       * Whether to query against just live databases, just deleted databases, or all databases.
       */
      @query("databaseState")
      databaseState?: DatabaseState;

      /**
       * An opaque token that identifies a starting point in the collection.
       */
      @query("$skiptoken")
      @added(Versions.v2026_08_01_preview)
      $skiptoken?: string;

      /**
       * The number of elements to return from the collection.
       */
      @query("$top")
      @added(Versions.v2026_08_01_preview)
      $top?: int64;
    }
  >;
  /**
   * Lists the long term retention backups for a given server.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped GET operation Microsoft.Sql.LongTermRetentionBackupsOperationGroup.listByServer and its existing wire contract while ARM resource operation registration is migrated."
  @tag("LongTermRetentionBackups")
  @autoRoute
  @get
  @action("longTermRetentionBackups")
  @list
  listByServer is ArmProviderActionSync<
    Response = LongTermRetentionBackupListResult,
    Scope = SubscriptionActionScope,
    Parameters = {
      /**
       * The location of the database
       */
      @path
      @segment("locations")
      locationName: Azure.Core.azureLocation;

      /**
       * The name of the server
       */
      @path
      @segment("longTermRetentionServers")
      longTermRetentionServerName: string;

      /**
       * Whether or not to only get the latest backup for each database.
       */
      @query("onlyLatestPerDatabase")
      onlyLatestPerDatabase?: boolean;

      /**
       * Whether to query against just live databases, just deleted databases, or all databases.
       */
      @query("databaseState")
      databaseState?: DatabaseState;

      /**
       * An opaque token that identifies a starting point in the collection.
       */
      @query("$skiptoken")
      @added(Versions.v2026_08_01_preview)
      $skiptoken?: string;

      /**
       * The number of elements to return from the collection.
       */
      @query("$top")
      @added(Versions.v2026_08_01_preview)
      $top?: int64;
    }
  >;
  /**
   * Lists the long term retention backups for a given location based on resource group.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped GET operation Microsoft.Sql.LongTermRetentionBackupsOperationGroup.listByResourceGroupLocation and its existing wire contract while ARM resource operation registration is migrated."
  @tag("LongTermRetentionBackups")
  @autoRoute
  @get
  @action("longTermRetentionBackups")
  @list
  listByResourceGroupLocation is ArmProviderActionSync<
    Response = LongTermRetentionBackupListResult,
    Scope = Extension.ResourceGroup,
    Parameters = {
      /**
       * The location of the database
       */
      @path
      @segment("locations")
      locationName: Azure.Core.azureLocation;

      /**
       * Whether or not to only get the latest backup for each database.
       */
      @query("onlyLatestPerDatabase")
      onlyLatestPerDatabase?: boolean;

      /**
       * Whether to query against just live databases, just deleted databases, or all databases.
       */
      @query("databaseState")
      databaseState?: DatabaseState;

      /**
       * An opaque token that identifies a starting point in the collection.
       */
      @query("$skiptoken")
      @added(Versions.v2026_08_01_preview)
      $skiptoken?: string;

      /**
       * The number of elements to return from the collection.
       */
      @query("$top")
      @added(Versions.v2026_08_01_preview)
      $top?: int64;
    }
  >;
  /**
   * Lists the long term retention backups for a given server based on resource groups.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped GET operation Microsoft.Sql.LongTermRetentionBackupsOperationGroup.listByResourceGroupServer and its existing wire contract while ARM resource operation registration is migrated."
  @tag("LongTermRetentionBackups")
  @autoRoute
  @get
  @action("longTermRetentionBackups")
  @list
  listByResourceGroupServer is ArmProviderActionSync<
    Response = LongTermRetentionBackupListResult,
    Scope = Extension.ResourceGroup,
    Parameters = {
      /**
       * The location of the database
       */
      @path
      @segment("locations")
      locationName: Azure.Core.azureLocation;

      /**
       * The name of the server
       */
      @path
      @segment("longTermRetentionServers")
      longTermRetentionServerName: string;

      /**
       * Whether or not to only get the latest backup for each database.
       */
      @query("onlyLatestPerDatabase")
      onlyLatestPerDatabase?: boolean;

      /**
       * Whether to query against just live databases, just deleted databases, or all databases.
       */
      @query("databaseState")
      databaseState?: DatabaseState;

      /**
       * An opaque token that identifies a starting point in the collection.
       */
      @query("$skiptoken")
      @added(Versions.v2026_08_01_preview)
      $skiptoken?: string;

      /**
       * The number of elements to return from the collection.
       */
      @query("$top")
      @added(Versions.v2026_08_01_preview)
      $top?: int64;
    }
  >;
}

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@armResourceOperations(#{ omitTags: true })
@Azure.ResourceManager.Legacy.feature(
  Features.LongTermRetentionManagedInstanceBackups
)
interface LongTermRetentionManagedInstanceBackupsOperationGroup {
  /**
   * Lists the long term retention backups for managed databases in a given location.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped GET operation Microsoft.Sql.LongTermRetentionManagedInstanceBackupsOperationGroup.listByLocation and its existing wire contract while ARM resource operation registration is migrated."
  @tag("LongTermRetentionManagedInstanceBackups")
  @autoRoute
  @get
  @action("longTermRetentionManagedInstanceBackups")
  @list
  listByLocation is ArmProviderActionSync<
    Response = ResourceListResult<ManagedInstanceLongTermRetentionBackup>,
    Scope = SubscriptionActionScope,
    Parameters = {
      /**
       * The location of the database.
       */
      @path
      @segment("locations")
      locationName: Azure.Core.azureLocation;

      /**
       * Whether or not to only get the latest backup for each database.
       */
      @query("onlyLatestPerDatabase")
      onlyLatestPerDatabase?: boolean;

      /**
       * Whether to query against just live databases, just deleted databases, or all databases.
       */
      @query("databaseState")
      databaseState?: DatabaseState;

      /**
       * The number of elements in the collection to skip.
       */
      @query("$skip")
      $skip?: int64;

      /**
       * The number of elements to return from the collection.
       */
      @query("$top")
      $top?: int64;

      /**
       * An OData filter expression that filters elements in the collection.
       */
      @query("$filter")
      $filter?: string;
    }
  >;
  /**
   * Lists the long term retention backups for a given managed instance.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped GET operation Microsoft.Sql.LongTermRetentionManagedInstanceBackupsOperationGroup.listByInstance and its existing wire contract while ARM resource operation registration is migrated."
  @tag("LongTermRetentionManagedInstanceBackups")
  @autoRoute
  @get
  @action("longTermRetentionManagedInstanceBackups")
  @list
  listByInstance is ArmProviderActionSync<
    Response = ResourceListResult<ManagedInstanceLongTermRetentionBackup>,
    Scope = SubscriptionActionScope,
    Parameters = {
      /**
       * The location of the database
       */
      @path
      @segment("locations")
      locationName: Azure.Core.azureLocation;

      /**
       * The name of the managed instance.
       */
      @path
      @segment("longTermRetentionManagedInstances")
      managedInstanceName: string;

      /**
       * Whether or not to only get the latest backup for each database.
       */
      @query("onlyLatestPerDatabase")
      onlyLatestPerDatabase?: boolean;

      /**
       * Whether to query against just live databases, just deleted databases, or all databases.
       */
      @query("databaseState")
      databaseState?: DatabaseState;
    }
  >;
  /**
   * Lists the long term retention backups for managed databases in a given location.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped GET operation Microsoft.Sql.LongTermRetentionManagedInstanceBackupsOperationGroup.listByResourceGroupLocation and its existing wire contract while ARM resource operation registration is migrated."
  @tag("LongTermRetentionManagedInstanceBackups")
  @autoRoute
  @get
  @action("longTermRetentionManagedInstanceBackups")
  @list
  listByResourceGroupLocation is ArmProviderActionSync<
    Response = ResourceListResult<ManagedInstanceLongTermRetentionBackup>,
    Scope = Extension.ResourceGroup,
    Parameters = {
      /**
       * The location of the database.
       */
      @path
      @segment("locations")
      locationName: Azure.Core.azureLocation;

      /**
       * Whether or not to only get the latest backup for each database.
       */
      @query("onlyLatestPerDatabase")
      onlyLatestPerDatabase?: boolean;

      /**
       * Whether to query against just live databases, just deleted databases, or all databases.
       */
      @query("databaseState")
      databaseState?: DatabaseState;

      /**
       * The number of elements in the collection to skip.
       */
      @query("$skip")
      $skip?: int64;

      /**
       * The number of elements to return from the collection.
       */
      @query("$top")
      $top?: int64;

      /**
       * An OData filter expression that filters elements in the collection.
       */
      @query("$filter")
      $filter?: string;
    }
  >;
  /**
   * Lists the long term retention backups for a given managed instance.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/model-as-resource" "Back compat: Preserve the published resource-shaped GET operation Microsoft.Sql.LongTermRetentionManagedInstanceBackupsOperationGroup.listByResourceGroupInstance and its existing wire contract while ARM resource operation registration is migrated."
  @tag("LongTermRetentionManagedInstanceBackups")
  @autoRoute
  @get
  @action("longTermRetentionManagedInstanceBackups")
  @list
  listByResourceGroupInstance is ArmProviderActionSync<
    Response = ResourceListResult<ManagedInstanceLongTermRetentionBackup>,
    Scope = Extension.ResourceGroup,
    Parameters = {
      /**
       * The location of the database.
       */
      @path
      @segment("locations")
      locationName: Azure.Core.azureLocation;

      /**
       * The name of the managed instance.
       */
      @path
      @segment("longTermRetentionManagedInstances")
      managedInstanceName: string;

      /**
       * Whether or not to only get the latest backup for each database.
       */
      @query("onlyLatestPerDatabase")
      onlyLatestPerDatabase?: boolean;

      /**
       * Whether to query against just live databases, just deleted databases, or all databases.
       */
      @query("databaseState")
      databaseState?: DatabaseState;
    }
  >;
}

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@armResourceOperations(#{ omitTags: true })
@Azure.ResourceManager.Legacy.feature(Features.Servers)
interface ServersOperationGroup {
  /**
   * Determines whether a resource can be created with the specified name.
   */
  @tag("Servers")
  @autoRoute
  checkNameAvailability is ArmProviderActionSync<
    Request = CheckNameAvailabilityRequest,
    Response = CheckNameAvailabilityResponse,
    Scope = SubscriptionActionScope
  >;
}

#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-interface-requires-decorator" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@armResourceOperations(#{ omitTags: true })
@Azure.ResourceManager.Legacy.feature(Features.SyncGroups)
interface SyncGroupsOperationGroup {
  /**
   * Gets a collection of sync database ids.
   */
  @tag("SyncGroups")
  @autoRoute
  @get
  @action("syncDatabaseIds")
  @list
  listSyncDatabaseIds is ArmProviderActionSync<
    Response = SyncDatabaseIdListResult,
    Scope = SubscriptionActionScope,
    Parameters = {
      /**
       * The name of the region where the resource is located.
       */
      @path
      @segment("locations")
      locationName: Azure.Core.azureLocation;
    }
  >;
}
