import { defaultLogger } from "@azure-tools/specs-shared/logger";
/* oxlint-disable */
// TODO: Enable oxlint, fix errors

import { afterEach, beforeEach, describe, expect, it, type MockInstance, vi } from "vitest";

import { contosoTspConfig } from "@azure-tools/specs-shared/test/examples";
import { strictEqual } from "node:assert";
import { join, resolve } from "pathe";
import { stringify } from "yaml";
import {
  SdkTspConfigValidationRule,
  TspConfigCommonAzServiceDirMatchPatternSubRule,
  TspConfigCsharpDpEmitterOutputDirSubRule,
  TspConfigCsharpDpNamespaceSubRule,
  TspConfigCsharpMgmtEmitterOutputDirSubRule,
  TspConfigCsharpMgmtNamespaceSubRule,
  TspConfigGoDpContainingModuleMatchPatternSubRule,
  TspConfigGoDpEmitterOutputDirMatchPatternSubRule,
  TspConfigGoDpModuleMatchPatternSubRule,
  TspConfigGoDpServiceDirMatchPatternSubRule,
  TspConfigGoMgmtContainingModuleMatchPatternSubRule,
  TspConfigGoMgmtEmitterOutputDirMatchPatternSubRule,
  TspConfigGoMgmtGenerateFakesTrueSubRule,
  TspConfigGoMgmtGenerateSamplesTrueSubRule,
  TspConfigGoMgmtHeadAsBooleanTrueSubRule,
  TspConfigGoMgmtInjectSpansTrueSubRule,
  TspConfigGoMgmtModuleMatchPatternSubRule,
  TspConfigGoMgmtServiceDirMatchPatternSubRule,
  TspConfigJavaAzEmitterOutputDirMatchPatternSubRule,
  TspConfigJavaMgmtEmitterOutputDirMatchPatternSubRule,
  TspConfigJavaMgmtEmitterOutputDirMatchesNamespaceSubRule,
  TspConfigJavaMgmtNamespaceFormatSubRule,
  TspConfigJavaMgmtServiceDirMatchesNamespaceSubRule,
  TspConfigLegacyCsharpEmitterForbiddenSubRule,
  TspConfigPythonDpEmitterOutputDirSubRule,
  TspConfigPythonMgmtEmitterOutputDirSubRule,
  TspConfigPythonMgmtNamespaceSubRule,
  TspConfigPythonMgmtPackageGenerateSampleTrueSubRule,
  TspConfigPythonMgmtPackageGenerateTestTrueSubRule,
  TspConfigPythonNamespaceMatchesEmitterOutputDirSubRule,
  TspconfigSubRuleBase,
  TspConfigTsDpEmitterOutputDirSubRule,
  TspConfigTsMgmtModularEmitterOutputDirSubRule,
  TspConfigTsMgmtModularExperimentalExtensibleEnumsTrueSubRule,
  TspConfigTsMgmtModularPackageNameMatchPatternSubRule,
  TspConfigTsMlcDpPackageNameMatchPatternSubRule,
  TspConfigTsRlcDpPackageNameMatchPatternSubRule,
} from "../src/rules/sdk-tspconfig-validation.ts";

import * as utils from "../src/utils.ts";

export function createParameterExample(...pairs: { key: string; value: string | boolean | {} }[]) {
  const obj: Record<string, any> = { parameters: {} };
  for (const pair of pairs) {
    obj.parameters[pair.key] = { default: pair.value };
  }
  const content = stringify(obj);
  return content;
}

export function createEmitterOptionExample(
  emitter: string,
  ...pairs: { key: string; value: string | boolean | {} }[]
) {
  const obj = { options: { [emitter]: {} } };
  for (const pair of pairs) {
    const segments = pair.key.split(".");
    let cur: Record<string, any> = obj.options[emitter];
    for (const [i, segment] of segments.entries()) {
      if (i === segments.length - 1) {
        cur[segment] = pair.value;
        break;
      }
      if (!(segment in cur)) {
        cur[segment] = {};
      }
      cur = cur[segment];
    }
  }
  const content = stringify(obj);
  return content;
}

function createParameterTestCases(
  folder: string,
  key: string,
  validValue: boolean | string,
  invalidValue: boolean | string,
  subRules: TspconfigSubRuleBase[],
  additionalOptions: Record<string, string | boolean> = {},
): Case[] {
  const cases: Case[] = [
    {
      description: `Validate parameter ${key} with valid value ${validValue}`,
      folder,
      tspconfigContent: createParameterExample({ key: key, value: validValue }),
      success: true,
      subRules,
      additionalOptions,
    },
    {
      description: `Validate parameter ${key} with invalid value ${invalidValue}`,
      folder,
      tspconfigContent: createParameterExample({ key: key, value: invalidValue }),
      success: false,
      subRules,
      additionalOptions,
    },
    {
      description: `Validate parameter ${key} with undefined value`,
      folder,
      tspconfigContent: "",
      success: false,
      subRules,
      additionalOptions,
    },
  ];
  return cases;
}

function createEmitterOptionTestCases(
  emitterName: string,
  folder: string,
  key: string,
  validValue: boolean | string,
  invalidValue: boolean | string,
  subRules: TspconfigSubRuleBase[],
  allowUndefined: boolean = false,
  additionalOptions: Record<string, string | boolean> = {},
): Case[] {
  const cases: Case[] = [];

  const language = emitterName.split("-").pop();
  cases.push({
    description: `Validate ${language}'s option:${key} with valid value ${validValue}`,
    folder,
    tspconfigContent: createEmitterOptionExample(
      emitterName,
      { key: key, value: validValue },
      ...Object.entries(additionalOptions).map(([key, value]) => ({ key, value })),
    ),
    success: true,
    subRules,
  });

  cases.push({
    description: `Validate ${language}'s option:${key} with invalid value ${invalidValue}`,
    folder,
    tspconfigContent: createEmitterOptionExample(
      emitterName,
      {
        key: key,
        value: invalidValue,
      },
      ...Object.entries(additionalOptions).map(([key, value]) => ({ key, value })),
    ),
    success: false,
    subRules,
  });

  cases.push({
    description: `Validate ${language}'s option:${key} with undefined value`,
    folder,
    tspconfigContent: createEmitterOptionExample(
      emitterName,
      ...Object.entries(additionalOptions).map(([key, value]) => ({ key, value })),
    ),
    success: allowUndefined ? true : false,
    subRules,
  });

  if (!allowUndefined && key.includes(".")) {
    cases.push({
      description: `Validate ${language}'s option:${key} with incomplete key`,
      folder,
      tspconfigContent: createEmitterOptionExample(
        emitterName,
        {
          key: key.split(".").slice(0, -1).join("."),
          value: validValue,
        },
        ...Object.entries(additionalOptions).map(([key, value]) => ({ key, value })),
      ),
      success: false,
      subRules,
    });
  }
  return cases;
}

interface Case {
  description: string;
  folder: string;
  subRules: TspconfigSubRuleBase[];
  tspconfigContent: string;
  success: boolean;
  ignoredKeyPaths?: string[];
  additionalOptions?: Record<string, string | boolean>;
}

const managementTspconfigFolder = "contosowidgetmanager/Contoso.Management/";

const commonAzureServiceDirTestCases = createParameterTestCases(
  "",
  "service-dir",
  "sdk/aaa",
  "sdka/aaa",
  [new TspConfigCommonAzServiceDirMatchPatternSubRule()],
);

const commonAzureServiceDirWithOutputDirTestCases = createParameterTestCases(
  "",
  "service-dir",
  "{output-dir}/sdk/aaa",
  "{output-dir}/sdka/aaa",
  [new TspConfigCommonAzServiceDirMatchPatternSubRule()],
);

const tsManagementExperimentalExtensibleEnumsTestCases = createEmitterOptionTestCases(
  "@azure-tools/typespec-ts",
  managementTspconfigFolder,
  "experimental-extensible-enums",
  true,
  false,
  [new TspConfigTsMgmtModularExperimentalExtensibleEnumsTrueSubRule()],
);

const tsManagementEmitterOutputDirTestCases = createEmitterOptionTestCases(
  "@azure-tools/typespec-ts",
  managementTspconfigFolder,
  "emitter-output-dir",
  "{output-dir}/{service-dir}/arm-aaa-bbb",
  "{output-dir}/{service-dir}/aaa-bbb",
  [new TspConfigTsMgmtModularEmitterOutputDirSubRule()],
);

const tsManagementPackageNameTestCases = createEmitterOptionTestCases(
  "@azure-tools/typespec-ts",
  managementTspconfigFolder,
  "package-details.name",
  "@azure/arm-aaa-bbb",
  "@azure/aaa-bbb",
  [new TspConfigTsMgmtModularPackageNameMatchPatternSubRule()],
);

const tsDpEmitterOutputDirTestCases = createEmitterOptionTestCases(
  "@azure-tools/typespec-ts",
  "",
  "emitter-output-dir",
  "{output-dir}/{service-dir}/arm-aaa-rest",
  "{output-dir}/{service-dir}/aaa--rest",
  [new TspConfigTsDpEmitterOutputDirSubRule()],
  false,
  { "is-modular-library": false },
);

const tsDpPackageNameTestCases = createEmitterOptionTestCases(
  "@azure-tools/typespec-ts",
  "",
  "package-details.name",
  "@azure-rest/aaa-bbb",
  "@azure/aaa-bbb",
  [new TspConfigTsRlcDpPackageNameMatchPatternSubRule()],
  false,
  { "is-modular-library": false },
);

const tsDpModularPackageNameTestCases = createEmitterOptionTestCases(
  "@azure-tools/typespec-ts",
  "",
  "package-details.name",
  "@azure/aaa-bbb",
  "azure/aaa-bbb",
  [new TspConfigTsMlcDpPackageNameMatchPatternSubRule()],
  false,
  { "is-modular-library": true }, // Additional option added
);

const goManagementServiceDirTestCases = createEmitterOptionTestCases(
  "@azure-tools/typespec-go",
  managementTspconfigFolder,
  "service-dir",
  "sdk/resourcemanager/aaa",
  "sdk/manager/aaa",
  [new TspConfigGoMgmtServiceDirMatchPatternSubRule()],
  true,
);

const goManagementEmitterOutputDirTestCases = createEmitterOptionTestCases(
  "@azure-tools/typespec-go",
  managementTspconfigFolder,
  "emitter-output-dir",
  "{output-dir}/{service-dir}/armcompute",
  "{output-dir}/{service-dir}/azsystemevents",
  [new TspConfigGoMgmtEmitterOutputDirMatchPatternSubRule()],
);

const goManagementModuleTestCases = createEmitterOptionTestCases(
  "@azure-tools/typespec-go",
  managementTspconfigFolder,
  "module",
  "github.com/Azure/azure-sdk-for-go/sdk/resourcemanager/compute/armcompute",
  "github.com/Azure/azure-sdk-for-java/sdk/compute/arm-compute",
  [new TspConfigGoMgmtModuleMatchPatternSubRule()],
  false,
);

const goManagementContainingModuleTestCases = createEmitterOptionTestCases(
  "@azure-tools/typespec-go",
  managementTspconfigFolder,
  "containing-module",
  "github.com/Azure/azure-sdk-for-go/sdk/resourcemanager/compute/armcompute",
  "github.com/Azure/azure-sdk-for-java/sdk/compute/arm-compute",
  [new TspConfigGoMgmtContainingModuleMatchPatternSubRule()],
  false,
);

const goManagementGenerateExamplesTestCases = createEmitterOptionTestCases(
  "@azure-tools/typespec-go",
  managementTspconfigFolder,
  "generate-samples",
  true,
  false,
  [new TspConfigGoMgmtGenerateSamplesTrueSubRule()],
);

const goManagementGenerateFakesTestCases = createEmitterOptionTestCases(
  "@azure-tools/typespec-go",
  managementTspconfigFolder,
  "generate-fakes",
  true,
  false,
  [new TspConfigGoMgmtGenerateFakesTrueSubRule()],
);

const goManagementHeadAsBooleanTestCases = createEmitterOptionTestCases(
  "@azure-tools/typespec-go",
  managementTspconfigFolder,
  "head-as-boolean",
  true,
  false,
  [new TspConfigGoMgmtHeadAsBooleanTrueSubRule()],
);

const goManagementInjectSpansTestCases = createEmitterOptionTestCases(
  "@azure-tools/typespec-go",
  managementTspconfigFolder,
  "inject-spans",
  true,
  false,
  [new TspConfigGoMgmtInjectSpansTrueSubRule()],
);

const goDpModuleTestCases = createEmitterOptionTestCases(
  "@azure-tools/typespec-go",
  "",
  "module",
  "github.com/Azure/azure-sdk-for-go/sdk/messaging/aaa",
  "github.com/Azure/azure-sdk-for-cpp/bbb",
  [new TspConfigGoDpModuleMatchPatternSubRule()],
);

const goDpContainingModuleTestCases = createEmitterOptionTestCases(
  "@azure-tools/typespec-go",
  "",
  "containing-module",
  "github.com/Azure/azure-sdk-for-go/sdk/messaging/aaa",
  "github.com/Azure/azure-sdk-for-cpp/bbb",
  [new TspConfigGoDpContainingModuleMatchPatternSubRule()],
  false,
);

const goDpEmitterOutputDirTestCases = createEmitterOptionTestCases(
  "@azure-tools/typespec-go",
  "",
  "emitter-output-dir",
  "{output-dir}/{service-dir}/azsystemevents",
  "{output-dir}/{service-dir}/armcompute",
  [new TspConfigGoDpEmitterOutputDirMatchPatternSubRule()],
);

const goDpServiceDirTestCases = createEmitterOptionTestCases(
  "@azure-tools/typespec-go",
  "",
  "service-dir",
  "sdk/2/3",
  "sd/k",
  [new TspConfigGoDpServiceDirMatchPatternSubRule()],
  true,
);

const javaAzEmitterOutputDirTestCases = createEmitterOptionTestCases(
  "@azure-tools/typespec-java",
  "",
  "emitter-output-dir",
  "{output-dir}/{service-dir}/azure-aaa",
  "{output-dir}/{service-dir}/aaa",
  [new TspConfigJavaAzEmitterOutputDirMatchPatternSubRule()],
  false,
);

const javaMgmtEmitterOutputDirTestCases = createEmitterOptionTestCases(
  "@azure-tools/typespec-java",
  managementTspconfigFolder,
  "emitter-output-dir",
  "{output-dir}/{service-dir}/azure-resourcemanager-aaa-bbb",
  "{output-dir}/{service-dir}/azure-aaa",
  [new TspConfigJavaMgmtEmitterOutputDirMatchPatternSubRule()],
  false,
);

const javaMgmtNamespaceTestCases = createEmitterOptionTestCases(
  "@azure-tools/typespec-java",
  managementTspconfigFolder,
  "namespace",
  "com.azure.resourcemanager.compute",
  "com.azure.compute", // Invalid: missing "resourcemanager"
  [new TspConfigJavaMgmtNamespaceFormatSubRule()],
);

const javaMgmtNamespaceExtendedTestCases: Case[] = [
  {
    description: "Validate Java management namespace with numbers",
    folder: managementTspconfigFolder,
    tspconfigContent: createEmitterOptionExample("@azure-tools/typespec-java", {
      key: "namespace",
      value: "com.azure.resourcemanager.storage2024",
    }),
    success: true,
    subRules: [new TspConfigJavaMgmtNamespaceFormatSubRule()],
  },
  {
    description: "Validate Java management namespace with underscores",
    folder: managementTspconfigFolder,
    tspconfigContent: createEmitterOptionExample("@azure-tools/typespec-java", {
      key: "namespace",
      value: "com.azure.resourcemanager.storage_v2",
    }),
    success: true,
    subRules: [new TspConfigJavaMgmtNamespaceFormatSubRule()],
  },
  {
    description: "Validate Java management namespace with 5 segments",
    folder: managementTspconfigFolder,
    tspconfigContent: createEmitterOptionExample("@azure-tools/typespec-java", {
      key: "namespace",
      value: "com.azure.resourcemanager.storage.blob",
    }),
    success: true,
    subRules: [new TspConfigJavaMgmtNamespaceFormatSubRule()],
  },
  {
    description: "Validate Java management namespace with 6 segments",
    folder: managementTspconfigFolder,
    tspconfigContent: createEmitterOptionExample("@azure-tools/typespec-java", {
      key: "namespace",
      value: "com.azure.resourcemanager.network.security.rules",
    }),
    success: true,
    subRules: [new TspConfigJavaMgmtNamespaceFormatSubRule()],
  },
  {
    description:
      "Validate Java management namespace with numbers and underscores in multiple segments",
    folder: managementTspconfigFolder,
    tspconfigContent: createEmitterOptionExample("@azure-tools/typespec-java", {
      key: "namespace",
      value: "com.azure.resourcemanager.storage_v2.blob_2024",
    }),
    success: true,
    subRules: [new TspConfigJavaMgmtNamespaceFormatSubRule()],
  },
  {
    description: "Validate Java management namespace with invalid special characters",
    folder: managementTspconfigFolder,
    tspconfigContent: createEmitterOptionExample("@azure-tools/typespec-java", {
      key: "namespace",
      value: "com.azure.resourcemanager.storage@blob",
    }),
    success: false,
    subRules: [new TspConfigJavaMgmtNamespaceFormatSubRule()],
  },
];

const pythonManagementEmitterOutputDirTestCases = createEmitterOptionTestCases(
  "@azure-tools/typespec-python",
  managementTspconfigFolder,
  "emitter-output-dir",
  "{output-dir}/{service-dir}/azure-mgmt-aaa",
  "{output-dir}/{service-dir}/azure-aaa",
  [new TspConfigPythonMgmtEmitterOutputDirSubRule()],
);

const pythonManagementNamespaceTestCases = createEmitterOptionTestCases(
  "@azure-tools/typespec-python",
  managementTspconfigFolder,
  "namespace",
  "azure.mgmt.aaa",
  "azure-aaa",
  [new TspConfigPythonMgmtNamespaceSubRule()],
);

const pythonManagementNamespaceDerivedTestCases: Case[] = [
  {
    description: "Validate Python namespace derived from emitter-output-dir",
    folder: managementTspconfigFolder,
    tspconfigContent: `
options:
  "@azure-tools/typespec-python":
    namespace: "azure.mgmt.compute"
    emitter-output-dir: "{output-dir}/{service-dir}/azure-mgmt-compute"
`,
    success: true,
    subRules: [new TspConfigPythonNamespaceMatchesEmitterOutputDirSubRule()],
  },
  {
    description:
      "Validate Python namespace derived from emitter-output-dir with namespace variable",
    folder: managementTspconfigFolder,
    tspconfigContent: `
options:
  "@azure-tools/typespec-python":
    namespace: "azure.mgmt.storage"
    emitter-output-dir: "{output-dir}/{service-dir}/{namespace}"
`,
    success: true,
    subRules: [new TspConfigPythonNamespaceMatchesEmitterOutputDirSubRule()],
  },
  {
    description: "Invalidate Python namespace when derived value mismatches",
    folder: managementTspconfigFolder,
    tspconfigContent: `
options:
  "@azure-tools/typespec-python":
    namespace: "azure.mgmt.mismatch"
    emitter-output-dir: "{output-dir}/{service-dir}/azure-mgmt-compute"
`,
    success: false,
    subRules: [new TspConfigPythonNamespaceMatchesEmitterOutputDirSubRule()],
  },
  {
    description: "Skip Python namespace derivation rule for data plane",
    folder: "",
    tspconfigContent: `
options:
  "@azure-tools/typespec-python":
    namespace: "azure.mgmt.mismatch"
    emitter-output-dir: "{output-dir}/{service-dir}/azure-mgmt-compute"
`,
    success: true,
    subRules: [new TspConfigPythonNamespaceMatchesEmitterOutputDirSubRule()],
  },
];

const pythonManagementGenerateTestTestCases = createEmitterOptionTestCases(
  "@azure-tools/typespec-python",
  managementTspconfigFolder,
  "generate-test",
  true,
  false,
  [new TspConfigPythonMgmtPackageGenerateTestTrueSubRule()],
);

const pythonManagementGenerateSampleTestCases = createEmitterOptionTestCases(
  "@azure-tools/typespec-python",
  managementTspconfigFolder,
  "generate-sample",
  true,
  false,
  [new TspConfigPythonMgmtPackageGenerateSampleTrueSubRule()],
);

const pythonDpEmitterOutputTestCases = createEmitterOptionTestCases(
  "@azure-tools/typespec-python",
  "",
  "emitter-output-dir",
  "{output-dir}/{service-dir}/azure-aaa-bbb-ccc",
  "{output-dir}/{service-dir}/azure-aa-b-c-d",
  [new TspConfigPythonDpEmitterOutputDirSubRule()],
);

const csharpDpNamespaceTestCases = createEmitterOptionTestCases(
  "@azure-typespec/http-client-csharp",
  "",
  "namespace",
  "Azure.AI.Vision.Face",
  "AI.Vision.Face",
  [new TspConfigCsharpDpNamespaceSubRule()],
);

const csharpDpEmitterOutputDirTestCases = createEmitterOptionTestCases(
  "@azure-typespec/http-client-csharp",
  "",
  "emitter-output-dir",
  "{output-dir}/{service-dir}/Azure.AI.Vision.Face",
  "{output-dir}/{service-dir}/AI.Vision.Face",
  [new TspConfigCsharpDpEmitterOutputDirSubRule()],
);

const csharpMgmtNamespaceTestCases = createEmitterOptionTestCases(
  "@azure-typespec/http-client-csharp-mgmt",
  managementTspconfigFolder,
  "namespace",
  "Azure.ResourceManager.compute",
  "Azure.compute", // Invalid: missing "resourcemanager"
  [new TspConfigCsharpMgmtNamespaceSubRule()],
);

const csharpMgmtEmitterOutputDirTestCases = createEmitterOptionTestCases(
  "@azure-typespec/http-client-csharp-mgmt",
  managementTspconfigFolder,
  "emitter-output-dir",
  "{output-dir}/{service-dir}/Azure.ResourceManager.compute",
  "{output-dir}/{service-dir}/ResourceManager.compute", // Invalid: missing "Azure."
  [new TspConfigCsharpMgmtEmitterOutputDirSubRule()],
);

// Test cases for the legacy CSharp emitter rule
const legacyCsharpEmitterForbiddenTestCases: Case[] = [
  {
    description: "Legacy CSharp emitter forbidden: pass with management-plane replacement in emit",
    folder: managementTspconfigFolder,
    tspconfigContent: `
emit:
  - "@azure-tools/typespec-autorest"
  - "@azure-typespec/http-client-csharp-mgmt"
`,
    success: true,
    subRules: [new TspConfigLegacyCsharpEmitterForbiddenSubRule()],
  },
  {
    description:
      "Legacy CSharp emitter forbidden: pass with management-plane replacement in options",
    folder: managementTspconfigFolder,
    tspconfigContent: `
emit:
  - "@azure-tools/typespec-autorest"
options:
  "@azure-typespec/http-client-csharp-mgmt":
    namespace: "Azure.ResourceManager.Compute"
`,
    success: true,
    subRules: [new TspConfigLegacyCsharpEmitterForbiddenSubRule()],
  },
  {
    description: "Legacy CSharp emitter forbidden: fail in management-plane emit",
    folder: managementTspconfigFolder,
    tspconfigContent: `
emit:
  - "@azure-tools/typespec-autorest"
  - "@azure-tools/typespec-csharp"
`,
    success: false,
    subRules: [new TspConfigLegacyCsharpEmitterForbiddenSubRule()],
  },
  {
    description: "Legacy CSharp emitter forbidden: fail in management-plane options",
    folder: managementTspconfigFolder,
    tspconfigContent: `
emit:
  - "@azure-tools/typespec-autorest"
options:
  "@azure-tools/typespec-csharp":
    namespace: "Azure.ResourceManager.Compute"
`,
    success: false,
    subRules: [new TspConfigLegacyCsharpEmitterForbiddenSubRule()],
  },
  {
    description: "Legacy CSharp emitter forbidden: fail when both management emitters coexist",
    folder: managementTspconfigFolder,
    tspconfigContent: `
emit:
  - "@azure-tools/typespec-autorest"
  - "@azure-tools/typespec-csharp"
  - "@azure-typespec/http-client-csharp-mgmt"
`,
    success: false,
    subRules: [new TspConfigLegacyCsharpEmitterForbiddenSubRule()],
  },
  {
    description: "Legacy CSharp emitter forbidden: pass when no .NET emitter is configured",
    folder: managementTspconfigFolder,
    tspconfigContent: `
emit:
  - "@azure-tools/typespec-autorest"
`,
    success: true,
    subRules: [new TspConfigLegacyCsharpEmitterForbiddenSubRule()],
  },
  {
    description: "Legacy CSharp emitter forbidden: fail in data-plane emit",
    folder: "contosowidgetmanager/Contoso.WidgetManager/",
    tspconfigContent: `
emit:
  - "@azure-tools/typespec-autorest"
  - "@azure-tools/typespec-csharp"
`,
    success: false,
    subRules: [new TspConfigLegacyCsharpEmitterForbiddenSubRule()],
  },
  {
    description: "Legacy CSharp emitter forbidden: fail in data-plane options",
    folder: "contosowidgetmanager/Contoso.WidgetManager/",
    tspconfigContent: `
emit:
  - "@azure-tools/typespec-autorest"
options:
  "@azure-tools/typespec-csharp":
    namespace: "Azure.Contoso.WidgetManager"
`,
    success: false,
    subRules: [new TspConfigLegacyCsharpEmitterForbiddenSubRule()],
  },
  {
    description: "Legacy CSharp emitter forbidden: pass with data-plane replacement",
    folder: "contosowidgetmanager/Contoso.WidgetManager/",
    tspconfigContent: `
emit:
  - "@azure-tools/typespec-autorest"
options:
  "@azure-typespec/http-client-csharp":
    namespace: "Azure.Contoso.WidgetManager"
`,
    success: true,
    subRules: [new TspConfigLegacyCsharpEmitterForbiddenSubRule()],
  },
];

// Test cases for emitter-output-dir with namespace variable resolution
const emitterOutputDirWithNamespaceVariableTestCases: Case[] = [
  {
    description: "Validate Python emitter-output-dir with {namespace} variable",
    folder: managementTspconfigFolder,
    tspconfigContent: `
options:
  "@azure-tools/typespec-python":
    namespace: "azure.mgmt.testservice"
    emitter-output-dir: "{output-dir}/{service-dir}/{namespace}"
`,
    success: true,
    subRules: [new TspConfigPythonMgmtEmitterOutputDirSubRule()],
  },
  {
    description: "Validate Java emitter-output-dir with {namespace} variable",
    folder: managementTspconfigFolder,
    tspconfigContent: `
options:
  "@azure-tools/typespec-java":
    namespace: "com.azure.resourcemanager.testservice"
    emitter-output-dir: "{output-dir}/{service-dir}/{namespace}"
`,
    success: false,
    subRules: [new TspConfigJavaMgmtEmitterOutputDirMatchPatternSubRule()],
  },
  {
    description: "Validate emitter-output-dir with undefined variable",
    folder: managementTspconfigFolder,
    tspconfigContent: `
options:
  "@azure-tools/typespec-java":
    emitter-output-dir: "{output-dir}/{service-dir}/{undefinedVariable}"
`,
    success: false,
    subRules: [new TspConfigJavaMgmtEmitterOutputDirMatchPatternSubRule()],
  },
  {
    description: "Validate http-client-csharp namespace with {package-name} variable",
    folder: "",
    tspconfigContent: `
  options:
    "@azure-typespec/http-client-csharp":
      package-name: "Azure.MyService"
      namespace: "{package-name}"
  `,
    success: true,
    subRules: [new TspConfigCsharpDpNamespaceSubRule()],
  },
  {
    description: "Validate http-client-csharp namespace with invalid {package-name} variable value",
    folder: "",
    tspconfigContent: `
options:
  "@azure-typespec/http-client-csharp":
    package-name: "MyService"
    namespace: "{package-name}"
`,
    success: false,
    subRules: [new TspConfigCsharpDpNamespaceSubRule()],
  },
  {
    description: "Validate http-client-csharp-mgmt emitter-output-dir with {package-name} variable",
    folder: managementTspconfigFolder,
    tspconfigContent: `
  options:
    "@azure-typespec/http-client-csharp-mgmt":
      package-name: "Azure.ResourceManager.MyService"
      emitter-output-dir: "{output-dir}/{service-dir}/{package-name}"
  `,
    success: true,
    subRules: [new TspConfigCsharpMgmtEmitterOutputDirSubRule()],
  },
  {
    description:
      "Validate http-client-csharp-mgmt recursive variable resolution (namespace -> package-name)",
    folder: managementTspconfigFolder,
    tspconfigContent: `
options:
  "@azure-typespec/http-client-csharp-mgmt":
    package-name: "Azure.ResourceManager.Compute.Recommender"
    namespace: "{package-name}"
    emitter-output-dir: "{output-dir}/{service-dir}/{namespace}"
`,
    success: true,
    subRules: [new TspConfigCsharpMgmtEmitterOutputDirSubRule()],
  },
  {
    description:
      "Validate http-client-csharp-mgmt emitter-output-dir with custom service-dir and recursive variable resolution",
    folder: managementTspconfigFolder,
    tspconfigContent: `
  options:
    "@azure-typespec/http-client-csharp-mgmt":
      package-name: "Azure.ResourceManager.Compute.Recommender"
      namespace: "{package-name}"
      emitter-output-dir: "{output-dir}/sdk/dellstorage/{namespace}"
  `,
    success: true,
    subRules: [new TspConfigCsharpMgmtEmitterOutputDirSubRule()],
  },
  {
    description:
      "Validate http-client-csharp-mgmt emitter-output-dir fails when last segment is invalid",
    folder: managementTspconfigFolder,
    tspconfigContent: `
options:
  "@azure-typespec/http-client-csharp-mgmt":
    namespace: "Azure.ResourceManager.Dell.Storage"
    emitter-output-dir: "{output-dir}/sdk/dellstorage/Dell.Storage"
`,
    success: false,
    subRules: [new TspConfigCsharpMgmtEmitterOutputDirSubRule()],
  },
  {
    description:
      "Validate http-client-csharp-mgmt emitter-output-dir succeeds with inline sdk/<service-name> path (no {service-dir} variable)",
    folder: managementTspconfigFolder,
    tspconfigContent: `
options:
  "@azure-typespec/http-client-csharp-mgmt":
    namespace: "Azure.ResourceManager.RecoveryServicesBackup"
    emitter-output-dir: "{output-dir}/sdk/recoveryservicesbackup/Azure.ResourceManager.RecoveryServicesBackup"
`,
    success: true,
    subRules: [new TspConfigCsharpMgmtEmitterOutputDirSubRule()],
  },
  {
    description:
      "Validate Go DP emitter-output-dir succeeds with multi-segment package path (e.g. azadmin/backup)",
    folder: "",
    tspconfigContent: `
options:
  "@azure-tools/typespec-go":
    containing-module: "github.com/Azure/azure-sdk-for-go/sdk/security/keyvault/azadmin"
    service-dir: "sdk/security/keyvault"
    emitter-output-dir: "{output-dir}/{service-dir}/azadmin/backup"
`,
    success: true,
    subRules: [new TspConfigGoDpEmitterOutputDirMatchPatternSubRule()],
  },
];

const optionalRulesWithoutEmitterConfigTestCases: Case[] = [
  {
    description: "Optional rule: should be skipped when emitter is not configured",
    folder: managementTspconfigFolder,
    tspconfigContent: `
parameters:
  service-dir: "sdk/test"
`,
    success: true,
    subRules: [new TspConfigJavaMgmtNamespaceFormatSubRule()],
  },
  {
    description: "Optional rule: multiple rules should be skipped when emitter is not configured",
    folder: managementTspconfigFolder,
    tspconfigContent: `
parameters:
  service-dir: "sdk/test"
`,
    success: true,
    subRules: [
      new TspConfigJavaMgmtNamespaceFormatSubRule(),
      new TspConfigTsRlcDpPackageNameMatchPatternSubRule(),
      new TspConfigGoDpEmitterOutputDirMatchPatternSubRule(),
      new TspConfigGoDpModuleMatchPatternSubRule(),
      new TspConfigGoDpContainingModuleMatchPatternSubRule(),
    ],
  },
];

const optionalRulesWithEmitterConfigTestCases: Case[] = [
  {
    description:
      "Validate Go DP emitter-output-dir should fail when not defined (emitter configured with model)",
    folder: "",
    tspconfigContent: `
options:
  "@azure-tools/typespec-go":
    model: "a"
`,
    success: false,
    subRules: [new TspConfigGoDpEmitterOutputDirMatchPatternSubRule()],
  },
  {
    description:
      "Validate Go Mgmt Module should fail when not defined (emitter configured with model)",
    folder: managementTspconfigFolder,
    tspconfigContent: `
options:
  "@azure-tools/typespec-go":
    model: "a"
`,
    success: false,
    subRules: [new TspConfigGoMgmtModuleMatchPatternSubRule()],
  },
  {
    description:
      "Validate Go Mgmt Containing Module should fail when not defined (emitter configured with model)",
    folder: managementTspconfigFolder,
    tspconfigContent: `
options:
  "@azure-tools/typespec-go":
    model: "a"
`,
    success: false,
    subRules: [new TspConfigGoMgmtContainingModuleMatchPatternSubRule()],
  },
];

const suppressEntireRuleTestCase: Case = {
  description: "Suppress entire rule",
  folder: managementTspconfigFolder,
  subRules: [new TspConfigCommonAzServiceDirMatchPatternSubRule()],
  tspconfigContent: `
parameters:
service-dir-x: ""
`,
  success: true,
  ignoredKeyPaths: [],
};

const suppressSubRuleTestCases: Case[] = [
  {
    description: "Suppress parameter",
    folder: managementTspconfigFolder,
    subRules: [new TspConfigCommonAzServiceDirMatchPatternSubRule()],
    tspconfigContent: `
parameters:
  service-dir-x: ""
`,
    success: true,
    ignoredKeyPaths: ["parameters.service-dir.default"],
  },
  {
    description: "Suppress option",
    folder: managementTspconfigFolder,
    subRules: [new TspConfigTsMgmtModularEmitterOutputDirSubRule()],
    tspconfigContent: `
options:
  "@azure-tools/typespec-ts":
    emitter-output-dir: "*@#$%(@)*$#@!()#*&"
`,
    success: true,
    ignoredKeyPaths: ["options.@azure-tools/typespec-ts.emitter-output-dir"],
  },
  {
    description: "Suppress option with wildcard at the end",
    folder: managementTspconfigFolder,
    subRules: [
      new TspConfigGoMgmtEmitterOutputDirMatchPatternSubRule(),
      new TspConfigGoDpModuleMatchPatternSubRule(),
    ],
    tspconfigContent: `
options:
  "@azure-tools/typespec-go":
    emitter-output-dir: "wrong/directory"
    module: "invalid-module"
`,
    success: true,
    ignoredKeyPaths: ["options.@azure-tools/typespec-go.*"],
  },
];

describe("tspconfig", function () {
  let fileExistsSpy: MockInstance;
  let readTspConfigSpy: MockInstance;

  beforeEach(() => {
    fileExistsSpy = vi.spyOn(utils, "fileExists").mockResolvedValue(true);
    readTspConfigSpy = vi.spyOn(utils, "readTspConfig").mockResolvedValue(contosoTspConfig);
  });

  afterEach(() => {
    fileExistsSpy.mockReset();
    readTspConfigSpy.mockReset();
  });

  it("audits SDK sub-rule patterns independently and preserves suppressed failures", async () => {
    const fixed = new TspConfigGoMgmtGenerateFakesTrueSubRule();
    const needed = new TspConfigGoMgmtInjectSpansTrueSubRule();
    const executeFixed = vi.spyOn(fixed, "execute").mockResolvedValue({ success: true });
    const executeNeeded = vi.spyOn(needed, "execute").mockResolvedValue({
      success: false,
      diagnostics: [{ severity: "error", code: "sdk", message: "Invalid value" }],
    });
    const prefix = "options.@azure-tools/typespec-go";
    const suppression = {
      tool: "TypeSpecValidation",
      paths: ["tspconfig.yaml"],
      rules: ["SdkTspConfigValidation"],
      reason: "Legacy settings",
      subRules: [
        `${prefix}.generate-fakes`,
        `${prefix}.inject-spans`,
        `${prefix}.*`,
        "unknown.key",
      ],
      source: {
        path: join(resolve(managementTspconfigFolder), "suppressions.yaml"),
        line: 4,
        column: 3,
      },
    };
    vi.spyOn(utils, "getSuppressions").mockResolvedValue([suppression]);
    const rule = new SdkTspConfigValidationRule([fixed, needed], []);
    const result = await rule.execute(managementTspconfigFolder, defaultLogger, {
      checkUnusedSuppressions: true,
    });
    expect(result.success).toBe(false);
    expect(result.diagnostics).toEqual([
      expect.objectContaining({
        severity: "error",
        code: "unused-suppression",
        path: suppression.source.path,
        location: { line: 4, column: 3 },
        message: expect.stringContaining(`${prefix}.generate-fakes`),
      }),
    ]);
    expect(executeFixed).toHaveBeenCalledOnce();
    expect(executeNeeded).toHaveBeenCalledOnce();
  });

  it("does not classify skipped SDK validations or audit errors as unused", async () => {
    const skipped = new TspConfigGoMgmtGenerateFakesTrueSubRule();
    const unavailable = new TspConfigGoMgmtInjectSpansTrueSubRule();
    vi.spyOn(skipped, "execute").mockResolvedValue({ success: true, skipped: "Not applicable" });
    vi.spyOn(unavailable, "execute").mockRejectedValue(new Error("Cannot read configuration"));
    vi.spyOn(utils, "getSuppressions").mockResolvedValue([
      {
        tool: "TypeSpecValidation",
        paths: ["tspconfig.yaml"],
        rules: ["SdkTspConfigValidation"],
        subRules: ["options.@azure-tools/typespec-go.*"],
        reason: "Legacy settings",
      },
    ]);
    const rule = new SdkTspConfigValidationRule([skipped, unavailable], []);
    const result = await rule.execute(managementTspconfigFolder, defaultLogger, {
      checkUnusedSuppressions: true,
    });
    expect(result.success).toBe(true);
    expect(result.diagnostics).toEqual([
      expect.objectContaining({
        severity: "warning",
        code: "suppression-audit-incomplete",
        message: expect.stringContaining("Cannot read configuration"),
      }),
    ]);
  });

  it("audits wildcards across applicable validators without being blocked by plane-specific skips", async () => {
    readTspConfigSpy.mockResolvedValue(
      createEmitterOptionExample("@azure-tools/typespec-go", {
        key: "generate-fakes",
        value: true,
      }),
    );
    vi.spyOn(utils, "getSuppressions").mockResolvedValue([
      {
        tool: "TypeSpecValidation",
        paths: ["tspconfig.yaml"],
        rules: ["SdkTspConfigValidation"],
        subRules: ["options.@azure-tools/typespec-go.*"],
        reason: "Legacy settings",
      },
    ]);
    const rule = new SdkTspConfigValidationRule(
      [new TspConfigGoMgmtGenerateFakesTrueSubRule(), new TspConfigGoDpModuleMatchPatternSubRule()],
      [],
    );
    const result = await rule.execute(managementTspconfigFolder, defaultLogger, {
      checkUnusedSuppressions: true,
    });
    expect(result.success).toBe(false);
    expect(result.diagnostics).toEqual([
      expect.objectContaining({
        code: "unused-suppression",
        message: expect.stringContaining(
          "SdkTspConfigValidation/options.@azure-tools/typespec-go.*",
        ),
      }),
    ]);
  });

  it("audits real wildcard validations but leaves unconfigured optional emitters unassessed", async () => {
    readTspConfigSpy.mockResolvedValue(
      createParameterExample({ key: "service-dir", value: "sdk/example" }),
    );
    vi.spyOn(utils, "getSuppressions").mockResolvedValue([
      {
        tool: "TypeSpecValidation",
        paths: ["tspconfig.yaml"],
        rules: ["SdkTspConfigValidation"],
        subRules: ["parameters.*", "options.@azure-tools/typespec-go.*"],
        reason: "Legacy settings",
      },
    ]);
    const optional = new TspConfigGoDpModuleMatchPatternSubRule();
    const execute = vi.spyOn(optional, "execute");
    const rule = new SdkTspConfigValidationRule(
      [new TspConfigCommonAzServiceDirMatchPatternSubRule()],
      [optional],
    );
    const result = await rule.execute(managementTspconfigFolder, defaultLogger, {
      checkUnusedSuppressions: true,
    });
    expect(result.success).toBe(false);
    expect(result.diagnostics).toEqual([
      expect.objectContaining({
        code: "unused-suppression",
        message: expect.stringContaining("SdkTspConfigValidation/parameters.*"),
      }),
    ]);
    expect(execute).not.toHaveBeenCalled();
  });

  const requiredTestCases = [
    // common
    ...commonAzureServiceDirTestCases,
    ...commonAzureServiceDirWithOutputDirTestCases,
    // ts
    ...tsManagementExperimentalExtensibleEnumsTestCases,
    ...tsManagementEmitterOutputDirTestCases,
    ...tsManagementPackageNameTestCases,
    ...tsDpEmitterOutputDirTestCases,
    ...tsDpPackageNameTestCases,
    ...tsDpModularPackageNameTestCases,
    // go
    ...goManagementServiceDirTestCases,
    ...goManagementEmitterOutputDirTestCases,
    ...goManagementModuleTestCases,
    ...goManagementContainingModuleTestCases,
    ...goManagementGenerateExamplesTestCases,
    ...goManagementGenerateFakesTestCases,
    ...goManagementHeadAsBooleanTestCases,
    ...goManagementInjectSpansTestCases,
    // java
    ...javaAzEmitterOutputDirTestCases,
    ...javaMgmtEmitterOutputDirTestCases,
    ...javaMgmtNamespaceTestCases,
    ...javaMgmtNamespaceExtendedTestCases,
    // python
    ...pythonManagementEmitterOutputDirTestCases,
    ...pythonManagementNamespaceTestCases,
    ...pythonManagementNamespaceDerivedTestCases,
    ...pythonManagementGenerateTestTestCases,
    ...pythonManagementGenerateSampleTestCases,
    ...pythonDpEmitterOutputTestCases,
    // legacy csharp emitter
    ...legacyCsharpEmitterForbiddenTestCases,
    // variable resolution in emitter-output-dir
    ...emitterOutputDirWithNamespaceVariableTestCases,
  ];

  const optionalTestCases = [
    // Test cases for optional rules when emitter is not configured
    ...optionalRulesWithoutEmitterConfigTestCases,
    ...optionalRulesWithEmitterConfigTestCases,
    // csharp
    ...csharpDpNamespaceTestCases,
    ...csharpMgmtNamespaceTestCases,
    ...csharpDpEmitterOutputDirTestCases,
    ...csharpMgmtEmitterOutputDirTestCases,
    // go data plane
    ...goDpEmitterOutputDirTestCases,
    ...goDpServiceDirTestCases,
    ...goDpModuleTestCases,
    ...goDpContainingModuleTestCases,
  ];

  it.each<{
    description: string;
    options?: Record<string, unknown>;
    serviceDir?: string | boolean;
    parameters?: Record<string, unknown>;
    folder?: string;
    success: boolean;
    error?: string;
  }>([
    { description: "matches the shared service directory", success: true },
    {
      description: "matches a nested namespace",
      options: {
        namespace: "com.azure.resourcemanager.compute.bulkactions",
        "emitter-output-dir":
          "{output-dir}/{service-dir}/azure-resourcemanager-compute-bulkactions",
      },
      success: true,
    },
    {
      description: "rejects a package directory inconsistent with the namespace",
      options: { "emitter-output-dir": "{output-dir}/{service-dir}/azure-resourcemanager-network" },
      success: false,
    },
    {
      description: "rejects a package directory missing the nested namespace",
      options: { namespace: "com.azure.resourcemanager.compute.bulkactions" },
      success: false,
    },
    {
      description: "rejects an inconsistent shared service directory",
      serviceDir: "sdk/network",
      success: false,
    },
    {
      description: "prefers the Java service directory override",
      serviceDir: "sdk/network",
      options: { "service-dir": "sdk/compute" },
      success: true,
    },
    {
      description: "rejects an inconsistent Java service directory override",
      options: { "service-dir": "sdk/network" },
      success: false,
    },
    {
      description: "rejects a non-string Java service directory override",
      options: { "service-dir": false },
      success: false,
    },
    {
      description: "rejects a null Java service directory override",
      options: { "service-dir": null },
      success: false,
    },
    {
      description: "accepts an output-root-prefixed service directory",
      serviceDir: "{output-dir}/sdk/compute",
      success: true,
    },
    {
      description: "resolves Java namespace and output directory variables",
      options: {
        namespace: "{java-namespace}",
        "java-namespace": "com.azure.resourcemanager.compute",
        "emitter-output-dir": "{output-dir}/{service-dir}/{package-name}",
        "package-name": "azure-resourcemanager-compute",
        "service-dir": "sdk/{service-name}",
        "service-name": "compute",
      },
      success: true,
    },
    {
      description: "resolves shared service directory parameters",
      serviceDir: "sdk/{service-name}",
      parameters: { "service-name": { default: "compute" } },
      success: true,
    },
    {
      description: "preserves the output root in a parameter-backed Java service directory alias",
      options: { "service-dir": "{java-service-dir}" },
      parameters: { "java-service-dir": { default: "{output-dir}/sdk/compute" } },
      success: true,
    },
    {
      description: "preserves the output root in nested shared service directory aliases",
      serviceDir: "{java-service-dir}",
      parameters: {
        "java-service-dir": { default: "{output-dir}/sdk/{service-name}" },
        "service-name": { default: "compute" },
      },
      success: true,
    },
    {
      description: "preserves the output root in emitter-backed service directory aliases",
      options: {
        "service-dir": "{java-service-dir}",
        "java-service-dir": "{output-dir}/sdk/compute",
      },
      success: true,
    },
    {
      description: "still rejects unresolved variables beside a preserved output root",
      options: { "service-dir": "{java-service-dir}" },
      parameters: { "java-service-dir": { default: "{output-dir}/sdk/{missing}" } },
      success: false,
      error: "Could not resolve variable {missing}",
    },
    {
      description: "still rejects circular aliases beside a preserved output root",
      options: {
        "service-dir": "{output-dir}/sdk/{service-name}",
        "service-name": "{service-name}",
      },
      success: false,
      error: "Maximum resolution depth reached",
    },
    {
      description: "rejects an unresolved namespace variable",
      options: { namespace: "{missing}" },
      success: false,
    },
    {
      description: "rejects an unresolved output directory variable",
      options: { "emitter-output-dir": "{output-dir}/{service-dir}/{missing}" },
      success: false,
    },
    {
      description: "rejects an unresolved service directory variable",
      serviceDir: "sdk/{missing}",
      success: false,
    },
    {
      description: "rejects a missing namespace",
      options: { namespace: undefined },
      success: false,
    },
    {
      description: "rejects a non-string namespace",
      options: { namespace: false },
      success: false,
    },
    {
      description: "rejects a short namespace before deriving the service directory",
      options: { namespace: "com.azure.oracle" },
      success: false,
      error: "the fourth namespace segment is missing or empty",
    },
    {
      description: "rejects an empty service segment in a resolved namespace",
      options: { namespace: "{java-namespace}", "java-namespace": "com.azure.resourcemanager." },
      success: false,
      error: "the fourth namespace segment is missing or empty",
    },
    {
      description: "rejects a missing output directory",
      options: { "emitter-output-dir": undefined },
      success: false,
    },
    {
      description: "rejects a non-string output directory",
      options: { "emitter-output-dir": false },
      success: false,
    },
    {
      description: "rejects a missing effective service directory",
      parameters: { "service-dir": undefined },
      success: false,
    },
    {
      description: "applies to resource-manager paths",
      folder: "specification/compute/resource-manager/Microsoft.Compute/Compute",
      serviceDir: "sdk/network",
      success: false,
    },
    {
      description: "skips data-plane projects",
      folder: "specification/compute/data-plane/Compute",
      options: { namespace: "com.azure.compute", "emitter-output-dir": "azure-compute" },
      serviceDir: "sdk/network",
      success: true,
    },
  ])("Java management namespace consistency: $description", async (c) => {
    readTspConfigSpy.mockResolvedValue(
      stringify({
        parameters: {
          "service-dir": { default: c.serviceDir ?? "sdk/compute" },
          ...c.parameters,
        },
        options: {
          "@azure-tools/typespec-java": {
            namespace: "com.azure.resourcemanager.compute",
            "emitter-output-dir": "{output-dir}/{service-dir}/azure-resourcemanager-compute",
            ...c.options,
          },
        },
      }),
    );
    vi.spyOn(utils, "getSuppressions").mockResolvedValue([]);
    const rule = new SdkTspConfigValidationRule(
      [
        new TspConfigJavaMgmtEmitterOutputDirMatchesNamespaceSubRule(),
        new TspConfigJavaMgmtServiceDirMatchesNamespaceSubRule(),
      ],
      [],
    );
    const result = await rule.execute(c.folder ?? managementTspconfigFolder, defaultLogger);
    strictEqual(result.success, c.success);
    strictEqual((result.diagnostics?.length ?? 0) > 0, !c.success);
    if (c.error)
      strictEqual(
        result.diagnostics?.some((d) => d.message.includes(c.error!)),
        true,
      );
    strictEqual(
      result.diagnostics?.some(
        (d) => d.message.includes("sdk/undefined") || d.help?.includes("sdk/undefined"),
      ) ?? false,
      false,
    );
  });

  it.each([...requiredTestCases, ...optionalTestCases])(`$description`, async (c: Case) => {
    readTspConfigSpy.mockImplementation(async (_folder: string) => c.tspconfigContent);
    vi.spyOn(utils, "getSuppressions").mockImplementation(async (_path: string) => [
      {
        tool: "TypeSpecValidation",
        paths: ["tspconfig.yaml"],
        reason: "Test reason",
        rules: ["NOT-SdkTspConfigValidation"],
        subRules: c.ignoredKeyPaths,
      },
    ]);

    fileExistsSpy.mockImplementation(async (file: string) => {
      return file === join(c.folder, "tspconfig.yaml");
    });

    // Determine if the subRules are in optional test cases
    const isOptional = optionalTestCases.some((tc) => tc === c);
    const rule = isOptional
      ? new SdkTspConfigValidationRule([], c.subRules as any)
      : new SdkTspConfigValidationRule(c.subRules, []);
    const result = await rule.execute(c.folder, defaultLogger);
    strictEqual(result.success, c.success); // Verify the validation result matches the expected outcome
    if (c.success) strictEqual((result.diagnostics?.length ?? 0) === 0, true);
    if (!c.success) strictEqual((result.diagnostics?.length ?? 0) > 0, true);
  });

  it.each([...suppressSubRuleTestCases])(`$description`, async (c: Case) => {
    readTspConfigSpy.mockImplementation(async (_folder: string) => c.tspconfigContent);
    vi.spyOn(utils, "getSuppressions").mockImplementation(async (_path: string) => [
      {
        tool: "TypeSpecValidation",
        paths: ["tspconfig.yaml"],
        reason: "Test reason",
        rules: ["SdkTspConfigValidation"],
        subRules: c.ignoredKeyPaths,
      },
    ]);

    fileExistsSpy.mockImplementation(async (file: string) => {
      return file === join(c.folder, "tspconfig.yaml");
    });

    const rule = new SdkTspConfigValidationRule(c.subRules, []);
    const result = await rule.execute(c.folder, defaultLogger);
    const returnSuccess = c.folder.includes(".Management") ? c.success : true;
    strictEqual(result.success, returnSuccess);
    if (c.success) strictEqual((result.diagnostics?.length ?? 0) === 0, true);
    if (!c.success) strictEqual((result.diagnostics?.length ?? 0) > 0, true);
  });

  it.each([suppressEntireRuleTestCase])(`$description`, async (c: Case) => {
    readTspConfigSpy.mockImplementation(async (_folder: string) => c.tspconfigContent);
    vi.spyOn(utils, "getSuppressions").mockImplementation(async (_path: string) => [
      {
        tool: "TypeSpecValidation",
        paths: ["tspconfig.yaml"],
        reason: "Test reason",
        rules: ["SdkTspConfigValidation"],
      },
    ]);

    fileExistsSpy.mockImplementation(async (file: string) => {
      return file === join(c.folder, "tspconfig.yaml");
    });

    const rule = new SdkTspConfigValidationRule(c.subRules, []);
    const result = await rule.execute(c.folder, defaultLogger);
    strictEqual(result.success, true);
    strictEqual(result.suppressed !== undefined, true);
  });

  it("Tests wildcard suppression for multiple AWS connector services", async () => {
    // List of AWS connector service paths to test
    const awsServiceFolders = [
      "awsconnector/AccessAnalyzerAnalyzer.Management",
      "awsconnector/AcmCertificateSummary.Management",
      "awsconnector/ApiGatewayRestApi.Management",
      "awsconnector/ApiGatewayStage.Management",
      "awsconnector/AppSyncGraphqlApi.Management",
      "awsconnector/AutoScalingAutoScalingGroup.Management",
      "awsconnector/Awsconnector.Management",
    ];

    // Mock suppressions.yaml containing a wildcard path for awsconnector/*/tspconfig.yaml
    const suppressionsSpy = vi
      .spyOn(utils, "getSuppressions")
      .mockImplementation(async (_path: string) => [
        {
          tool: "TypeSpecValidation",
          paths: ["awsconnector/*/tspconfig.yaml"], // Single wildcard pattern to match all paths
          reason: "AWS Connector services have special requirements",
          rules: ["SdkTspConfigValidation"],
          subRules: ["parameters.service-dir.default"],
        },
      ]);

    // Test each AWS connector service path
    for (const awsServiceFolder of awsServiceFolders) {
      // Reset mocks for each service
      suppressionsSpy.mockClear();

      // Mock configuration content
      const tspconfigContent = `
parameters:
  service-dir: "${awsServiceFolder}"
`;

      // Setup mocks
      readTspConfigSpy.mockImplementation(async () => tspconfigContent);
      fileExistsSpy.mockImplementation(async (file: string) => {
        return file === join(awsServiceFolder, "tspconfig.yaml");
      });

      // Create validation rule and execute
      const rule = new SdkTspConfigValidationRule(
        [new TspConfigCommonAzServiceDirMatchPatternSubRule()],
        [],
      );
      const result = await rule.execute(awsServiceFolder, defaultLogger);

      // Validate that validation passes for each service
      strictEqual(result.success, true, `Validation should pass for ${awsServiceFolder}`);
      strictEqual(
        (result.diagnostics?.length ?? 0) === 0,
        true,
        `Output should indicate validation passed for ${awsServiceFolder}`,
      );

      // Verify suppressions were called with the correct path
      strictEqual(
        suppressionsSpy.mock.calls.some(
          (call) => call[0] === join(awsServiceFolder, "tspconfig.yaml"),
        ),
        true,
        `getSuppressions should be called with path ${join(awsServiceFolder, "tspconfig.yaml")}`,
      );
    }
  });
});
