import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/rest";
import "@typespec/versioning";

using Azure.ResourceManager;
using Azure.ResourceManager.Foundations;
using TypeSpec.Http;
using TypeSpec.Rest;
using TypeSpec.Versioning;

namespace Compute;

/** A zonal placement policy for a group of standalone virtual machines. */
@added(Versions.v2027_02_01_preview)
model PlacementProfile
  is Azure.ResourceManager.TrackedResource<PlacementProfileProperties> {
  ...ResourceNameParameter<
    Resource = PlacementProfile,
    KeyName = "placementProfileName",
    SegmentName = "placementProfiles",
    NamePattern = ""
  >;

  /** Exactly one logical availability zone is required on creation. It cannot be changed. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "CRP returns zones at the resource envelope, consistent with zonal Compute resources."
  @minItems(1)
  @maxItems(1)
  @visibility(Lifecycle.Read, Lifecycle.Create)
  zones?: string[];

  /** The unique identifier assigned to the Placement Profile by Azure. */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-invalid-envelope-property" "CRP returns placementProfileId at the resource envelope."
  @visibility(Lifecycle.Read)
  placementProfileId?: Azure.Core.uuid;
}

/** The placement strategy of a Placement Profile. */
@added(Versions.v2027_02_01_preview)
union PlacementProfileStrategy {
  string,

  /** Spread virtual machines across fault domains. */
  Spread: "spread",
}

/** The boundary across which Placement Profile members are spread. */
@added(Versions.v2027_02_01_preview)
union PlacementProfileSpreadType {
  string,

  /** Compute fault domains. */
  FaultDomains: "faultDomains",
}

/** The fault-domain spreading configuration. Supplying this object replaces the existing spreading settings. */
@added(Versions.v2027_02_01_preview)
model PlacementProfileSpreadConfiguration {
  /** The spreading boundary. Only faultDomains is currently supported. */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "CRP requires type when replacing the spreading configuration, even on PATCH."
  type: PlacementProfileSpreadType;

  /** The fixed number of compute fault domains. Omit this value or set it to null for maximum spreading, which uses one internal compute fault domain. */
  #suppress "@azure-tools/typespec-azure-core/no-nullable" "CRP accepts explicit null to select maximum spreading."
  @minValue(2)
  @maxValue(5)
  faultDomainCount?: int32 | null;
}

/** The occupancy of a configured compute fault domain. */
@added(Versions.v2027_02_01_preview)
model PlacementProfileFaultDomain {
  /** The zero-based index of the compute fault domain. */
  @minValue(0)
  faultDomain: int32;

  /** The number of associated VMs with a persisted assignment to this domain, including VMs still provisioning. A VM stops counting once its assignment is released. */
  @minValue(0)
  activeVmCount: int32;
}

/** A reference to a virtual machine associated with a Placement Profile. */
@added(Versions.v2027_02_01_preview)
model PlacementProfileVirtualMachineReference {
  /** The ARM resource ID of the virtual machine. */
  id: Azure.Core.armResourceIdentifier<[
    {
      type: "Microsoft.Compute/virtualMachines";
    }
  ]>;
}

/** A reference from a virtual machine to a Placement Profile. */
@added(Versions.v2027_02_01_preview)
model PlacementProfileReference {
  /** The ARM resource ID of the Placement Profile. A missing or null id in a supplied reference removes an existing association. */
  #suppress "@azure-tools/typespec-azure-core/no-nullable" "CRP accepts explicit null to remove an existing association."
  id?:
    | Azure.Core.armResourceIdentifier<[
        {
          type: "Microsoft.Compute/placementProfiles";
        }
      ]>
    | null;
}

/** The placement settings that can be supplied on creation or update. */
@added(Versions.v2027_02_01_preview)
model PlacementProfileSettings {
  /** The placement strategy. The only supported strategy is spread, which is required on creation. */
  placementStrategy?: PlacementProfileStrategy;

  /** The spreading configuration. Required on creation. An omitted configuration preserves the current settings on update. */
  spreadConfiguration?: PlacementProfileSpreadConfiguration;
}

/** Placement settings and current virtual machine membership. */
#suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-provisioning-state" "Placement Profile writes complete synchronously and CRP does not return a provisioning state."
@added(Versions.v2027_02_01_preview)
model PlacementProfileProperties {
  ...PlacementProfileSettings;

  /** The complete list of associated VM references, including deallocated VMs. Manage membership through virtual machine operations. */
  @visibility(Lifecycle.Read)
  virtualMachines?: PlacementProfileVirtualMachineReference[];

  /** The number of persisted VM associations, including deallocated VMs. */
  @visibility(Lifecycle.Read)
  @minValue(0)
  memberCount?: int32;

  /** Occupancy of all configured compute fault domains, including empty ones. Returned only by GET on the Placement Profile. */
  @visibility(Lifecycle.Read)
  @identifiers(#["faultDomain"])
  faultDomainDistribution?: PlacementProfileFaultDomain[];
}

/** The supplied fields for a Placement Profile PUT or PATCH. Omitted fields on an existing profile are preserved. */
@added(Versions.v2027_02_01_preview)
model PlacementProfileWrite {
  /** The resource location. Required on creation. */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "CRP supports creation through PATCH and requires location on creation."
  location?: Azure.Core.azureLocation;

  /** Exactly one logical availability zone is required on creation. It cannot be changed. */
  #suppress "@azure-tools/typespec-azure-resource-manager/no-unsafe-patch-body-properties" "CRP supports creation through PATCH and requires a zone on creation."
  @minItems(1)
  @maxItems(1)
  zones?: string[];

  ...TagsUpdateModel<PlacementProfile>;

  /** The placement settings to apply. */
  properties?: PlacementProfileSettings;
}

/** A page of associated virtual machine references. */
@added(Versions.v2027_02_01_preview)
model PlacementProfileVirtualMachineListResult {
  /** The virtual machine references in this page, including deallocated members. */
  @pageItems
  value: PlacementProfileVirtualMachineReference[];

  /** The URL to use to get the next page. Omitted on the last page. */
  @nextLink
  nextLink?: string;
}

/** Operations on Placement Profiles. */
@added(Versions.v2027_02_01_preview)
@armResourceOperations
interface PlacementProfiles {
  /** Gets a Placement Profile, including its complete VM membership and compute fault-domain occupancy. */
  get is ArmResourceRead<PlacementProfile>;

  /**
   * Creates or updates a Placement Profile. Creation requires a location, one logical availability zone, the spread strategy, and a faultDomains spread configuration. An update preserves omitted fields. The zone cannot change, and placement settings cannot change while VMs remain associated, including deallocated VMs.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-resource-operation-response" "CRP accepts partial PUT updates, including omitting location for an existing profile."
  @autoRoute
  @put
  @armResourceCreateOrUpdate(PlacementProfile)
  createOrUpdate is ArmCreateOperation<
    ResourceInstanceParameters<PlacementProfile>,
    PlacementProfileWrite,
    | ArmResourceUpdatedResponse<PlacementProfile>
    | ArmResourceCreatedSyncResponse<PlacementProfile>,
    ErrorResponse
  >;

  /**
   * Updates a Placement Profile, preserving omitted fields. The same validation and immutability rules as PUT apply. If the profile does not exist, PATCH creates it only if the request meets all creation requirements.
   */
  @patch(#{ implicitOptionality: false })
  update is ArmCustomPatchSync<
    PlacementProfile,
    PlacementProfileWrite,
    Response =
      | ArmResourceUpdatedResponse<PlacementProfile>
      | ArmResourceCreatedSyncResponse<PlacementProfile>
  >;

  /** Deletes a Placement Profile. All VMs must be disassociated first, including deallocated VMs. */
  delete is ArmResourceDeleteSync<
    PlacementProfile,
    Response = ArmDeletedResponse | ArmDeletedNoContentResponse
  >;

  /**
   * Lists the virtual machine references associated with a Placement Profile, including deallocated VMs. Follow nextLink until it is absent. Membership can change between pages. Continuation tokens are valid only for the profile that issued them.
   */
  @autoRoute
  @get
  @list
  @segment("virtualMachines")
  listVirtualMachines is ArmReadOperation<
    ResourceInstanceParameters<PlacementProfile> & {
      /** An opaque continuation token from the previous page's nextLink. */
      @query("$skiptoken")
      skipToken?: string;
    },
    ArmResponse<PlacementProfileVirtualMachineListResult>,
    ErrorResponse
  >;
}
