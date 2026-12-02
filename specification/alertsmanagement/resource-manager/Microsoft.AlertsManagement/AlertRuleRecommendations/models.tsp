import "@typespec/rest";
import "@typespec/http";
import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";

using TypeSpec.Rest;
using TypeSpec.Http;
using Azure.ResourceManager;
using Azure.ResourceManager.Foundations;

namespace Microsoft.AlertsManagement;

/**
 * The type of identity that created the resource.
 */
union CreatedByType {
  string,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * User
   */
  User: "User",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * Application
   */
  Application: "Application",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * ManagedIdentity
   */
  ManagedIdentity: "ManagedIdentity",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * Key
   */
  Key: "Key",
}

/**
 * The unit to display for a metric alert rule.
 */
union MetricAlertsDisplayUnit {
  string,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * None
   */
  None: "None",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * Percentage
   */
  Percentage: "Percentage",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * Bytes
   */
  Bytes: "Bytes",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * Kilobytes
   */
  Kilobytes: "Kilobytes",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * Megabytes
   */
  Megabytes: "Megabytes",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * Gigabytes
   */
  Gigabytes: "Gigabytes",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * Terabytes
   */
  Terabytes: "Terabytes",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * Petabytes
   */
  Petabytes: "Petabytes",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * BytesPerDay
   */
  BytesPerDay: "BytesPerDay",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * BytesPerHour
   */
  BytesPerHour: "BytesPerHour",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * BytesPerMinute
   */
  BytesPerMinute: "BytesPerMinute",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * BytesPerSecond
   */
  BytesPerSecond: "BytesPerSecond",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * KilobytesPerSecond
   */
  KilobytesPerSecond: "KilobytesPerSecond",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * MegabytesPerSecond
   */
  MegabytesPerSecond: "MegabytesPerSecond",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * GigabytesPerSecond
   */
  GigabytesPerSecond: "GigabytesPerSecond",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * TerabytesPerSecond
   */
  TerabytesPerSecond: "TerabytesPerSecond",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * PetabytesPerSecond
   */
  PetabytesPerSecond: "PetabytesPerSecond",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * Count
   */
  Count: "Count",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * Thousand
   */
  Thousand: "Thousand",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * Million
   */
  Million: "Million",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * Billion
   */
  Billion: "Billion",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * Trillion
   */
  Trillion: "Trillion",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * MicroSeconds
   */
  MicroSeconds: "MicroSeconds",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * MilliSeconds
   */
  MilliSeconds: "MilliSeconds",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * Seconds
   */
  Seconds: "Seconds",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * Minutes
   */
  Minutes: "Minutes",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * Hours
   */
  Hours: "Hours",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * Days
   */
  Days: "Days",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * CountPerDay
   */
  CountPerDay: "CountPerDay",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * CountPerHour
   */
  CountPerHour: "CountPerHour",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * CountPerMinute
   */
  CountPerMinute: "CountPerMinute",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * CountPerSecond
   */
  CountPerSecond: "CountPerSecond",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * ThousandPerSecond
   */
  ThousandPerSecond: "ThousandPerSecond",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * MillionPerSecond
   */
  MillionPerSecond: "MillionPerSecond",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * BillionPerSecond
   */
  BillionPerSecond: "BillionPerSecond",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "FIXME: Replace this name-only description with meaningful documentation."
  /**
   * TrillionPerSecond
   */
  TrillionPerSecond: "TrillionPerSecond",
}

/**
 * List of alert rule recommendations.
 */
#suppress "@azure-tools/typespec-client-generator-core/csharp-model-suffix" "Name kept for backward compatibility"
model AlertRuleRecommendationsListResponse
  is Azure.Core.Page<AlertRuleRecommendationResource>;

/**
 * A single alert rule recommendation resource.
 */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
model AlertRuleRecommendationResource
  extends Azure.ResourceManager.CommonTypes.ProxyResource {
  /**
   * recommendation properties.
   */
  properties: AlertRuleRecommendationProperties;
}

/**
 * Describes the format of Alert Rule Recommendations response.
 */
model AlertRuleRecommendationProperties {
  /**
   * The recommendation alert rule type.
   */
  alertRuleType: string;

  /**
   * The recommendation alert rule category.
   */
  category?: string;

  /**
   * A dictionary that provides the display information for an alert rule recommendation.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/arm-no-record" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  displayInformation: Record<string>;

  /**
   * A complete ARM template to deploy the alert rules.
   */
  ruleArmTemplate: RuleArmTemplate;
}

/**
 * A complete ARM template to deploy the alert rules.
 */
model RuleArmTemplate {
  /**
   * JSON schema reference
   */
  $schema: string;

  /**
   * A 4 number format for the version number of this template file. For example, 1.0.0.0
   */
  @pattern("(^[0-9]+\\.[0-9]+\\.[0-9]+\\.[0-9]+$)")
  contentVersion: string;

  /**
   * Variable definitions
   */
  #suppress "@azure-tools/typespec-azure-core/no-unknown" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  variables: unknown;

  /**
   * Input parameter definitions
   */
  #suppress "@azure-tools/typespec-azure-core/no-unknown" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  parameters: unknown;

  /**
   * Alert rule resource definitions
   */
  #suppress "@azure-tools/typespec-azure-core/no-unknown" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
  resources: unknown[];
}
