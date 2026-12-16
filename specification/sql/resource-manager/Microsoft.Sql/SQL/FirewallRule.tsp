import "@azure-tools/typespec-azure-core";
import "@azure-tools/typespec-azure-resource-manager";
import "@typespec/openapi";
import "@typespec/rest";
import "./models.tsp";
import "./Server.tsp";

using TypeSpec.Rest;
using Azure.ResourceManager;
using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Microsoft.Sql;
/**
 * A server firewall rule.
 */
#suppress "@azure-tools/typespec-azure-core/composition-over-inheritance" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
#suppress "@azure-tools/typespec-azure-resource-manager/arm-custom-resource-usage-discourage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
#suppress "@azure-tools/typespec-azure-resource-manager/arm-custom-resource-no-key" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@parentResource(Server)
@Azure.ResourceManager.Legacy.feature(Features.FirewallRules)
model FirewallRule extends ProxyResourceWithWritableName {
  /**
   * Resource properties.
   */
  properties?: ServerFirewallRuleProperties;
}

#suppress "@azure-tools/typespec-azure-core/no-legacy-usage" "FIXME: Update justification, follow aka.ms/tsp/conversion-fix for details"
@armResourceOperations
@Azure.ResourceManager.Legacy.feature(Features.FirewallRules)
interface FirewallRules {
  /**
   * Gets a firewall rule.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  get is ArmResourceRead<
    FirewallRule,
    Parameters = {
      /**
       * The name of the firewall rule.
       */
      @segment("firewallRules")
      @path
      firewallRuleName: string;
    }
  >;

  /**
   * Creates or updates a firewall rule.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  createOrUpdate is ArmResourceCreateOrReplaceSync<
    FirewallRule,
    Parameters = {
      /**
       * The name of the firewall rule.
       */
      @segment("firewallRules")
      @path
      firewallRuleName: string;
    }
  >;

  /**
   * Deletes a firewall rule.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  delete is ArmResourceDeleteSync<
    FirewallRule,
    Parameters = {
      /**
       * The name of the firewall rule.
       */
      @segment("firewallRules")
      @path
      firewallRuleName: string;
    }
  >;

  /**
   * Gets a list of firewall rules.
   */
  #suppress "@azure-tools/typespec-azure-resource-manager/provider-or-resource-operation" "FIXME: Associate this operation with a registered resource or mark it as a provider operation"
  @action("firewallRules")
  listByServer is ArmResourceListByParent<FirewallRule>;
}

@@doc(FirewallRule.properties, "Resource properties.");
@@doc(
  FirewallRules.createOrUpdate::parameters.resource,
  "The required parameters for creating or updating a firewall rule."
);
