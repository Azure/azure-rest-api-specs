import "./main.tsp";
import "@azure-tools/typespec-client-generator-core";

using Azure.ClientGenerator.Core;

// Legacy session entry point that answers with a 302 redirect. Browser sessions are created
// with BrowserSessions.createOrUpdate, so keep this out of the public client surface.
@@access(Playwright.Workspaces.getBrowsers, Access.internal);

// Test runs are served from the regional reporting endpoint, not the endpoint this client
// targets, so keep them out of the public client surface until that routing is modeled.
@@access(Playwright.TestRuns.createOrUpdate, Access.internal);
@@access(Playwright.TestRuns.get, Access.internal);
@@access(Playwright.TestRuns.list, Access.internal);

// C# would otherwise still generate an empty public TestRuns subclient.
@@scope(Playwright.TestRuns.createOrUpdate, "!csharp");
@@scope(Playwright.TestRuns.get, "!csharp");
@@scope(Playwright.TestRuns.list, "!csharp");

// .NET parameter names are camelCase; the wire name stays "orderby".
@@clientName(
  Playwright.FilterOrderByListParameters.orderby,
  "orderBy",
  "csharp"
);
