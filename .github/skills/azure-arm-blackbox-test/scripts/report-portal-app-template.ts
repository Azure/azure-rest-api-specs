// Generated browser client script emitted as <work-dir>/report-html/assets/app.js
export const REPORT_PORTAL_APP_JS = `(function () {
  "use strict";

  const { document, window, fetch } = globalThis;

  const PAGE_SIZE_OPTIONS = [25, 50, 100, 200];

  const API_QUALITY_CATEGORY_ORDER = [
    "Breaking Change in Live API",
    "Undocumented API Behaviors",
    "Inconsistency Between API Behavior and API Spec",
    "Published API or API Spec Is Not Public Facing",
    "Gaps in API Design",
  ];

  const state = {
    bundle: null,
    selectedServiceId: "all",
    activeTab: "operations",
    lastDrawerTrigger: null,
    pagination: {
      operations: { page: 1, pageSize: 50 },
      parameters: { page: 1, pageSize: 50 },
      discrepancies: { page: 1, pageSize: 25 },
    },
  };

  function resetPaginationPages(tabKey) {
    if (tabKey && state.pagination[tabKey]) {
      state.pagination[tabKey].page = 1;
      return;
    }
    state.pagination.operations.page = 1;
    state.pagination.parameters.page = 1;
    state.pagination.discrepancies.page = 1;
  }

  function paginateItems(items, tabKey) {
    const pager = state.pagination[tabKey];
    const totalItems = items.length;
    const pageSize = pager.pageSize;
    const totalPages = Math.max(1, Math.ceil(totalItems / pageSize));
    if (pager.page > totalPages) {
      pager.page = totalPages;
    }
    if (pager.page < 1) {
      pager.page = 1;
    }
    const startIdx = (pager.page - 1) * pageSize;
    const endIdx = Math.min(startIdx + pageSize, totalItems);
    return {
      pageItems: items.slice(startIdx, endIdx),
      page: pager.page,
      pageSize,
      totalItems,
      totalPages,
      startIdx,
      endIdx,
    };
  }

  function buildPageSequence(current, total) {
    if (total <= 7) {
      return Array.from({ length: total }, (_, idx) => idx + 1);
    }
    const pages = [1];
    const windowStart = Math.max(2, current - 1);
    const windowEnd = Math.min(total - 1, current + 1);
    if (windowStart > 2) {
      pages.push("ellipsis");
    }
    for (let p = windowStart; p <= windowEnd; p++) {
      pages.push(p);
    }
    if (windowEnd < total - 1) {
      pages.push("ellipsis");
    }
    pages.push(total);
    return pages;
  }

  function renderPaginationBar(containerId, tabKey, pageMeta, onChange) {
    const nav = document.getElementById(containerId);
    if (!nav) return;
    if (pageMeta.totalItems === 0) {
      nav.innerHTML = "";
      nav.classList.add("hidden");
      return;
    }

    nav.classList.remove("hidden");
    const { page, pageSize, totalItems, totalPages, startIdx, endIdx } = pageMeta;
    const seq = buildPageSequence(page, totalPages);

    const sizeOptionsHtml = PAGE_SIZE_OPTIONS.map(
      (size) =>
        \`<option value="\${size}"\${size === pageSize ? " selected" : ""}>\${size} / page</option>\`,
    ).join("");

    const pageButtonsHtml = seq
      .map((entry) => {
        if (entry === "ellipsis") {
          return '<span class="page-ellipsis" aria-hidden="true">…</span>';
        }
        const isCurrent = entry === page;
        return \`<button type="button" class="page-btn \${isCurrent ? "active" : ""}" data-page="\${entry}"\${isCurrent ? ' aria-current="page"' : ""}>\${entry}</button>\`;
      })
      .join("");

    nav.innerHTML = \`
      <div class="pagination-info">
        Showing <strong>\${startIdx + 1}–\${endIdx}</strong> of <strong>\${totalItems}</strong>
        (Page <strong>\${page}</strong> of <strong>\${totalPages}</strong>)
      </div>
      <div class="pagination-controls">
        <label class="page-size-wrap">
          <span>Rows</span>
          <select class="select page-size-select" data-page-size-select="1" aria-label="Rows per page">
            \${sizeOptionsHtml}
          </select>
        </label>
        <button type="button" class="page-btn" data-page="1" title="First page"\${page <= 1 ? " disabled" : ""}>«</button>
        <button type="button" class="page-btn" data-page="\${page - 1}" title="Previous page"\${page <= 1 ? " disabled" : ""}>Prev</button>
        \${pageButtonsHtml}
        <button type="button" class="page-btn" data-page="\${page + 1}" title="Next page"\${page >= totalPages ? " disabled" : ""}>Next</button>
        <button type="button" class="page-btn" data-page="\${totalPages}" title="Last page"\${page >= totalPages ? " disabled" : ""}>»</button>
      </div>
    \`;

    nav.querySelectorAll("button[data-page]").forEach((btn) => {
      btn.addEventListener("click", () => {
        const nextPage = Number(btn.getAttribute("data-page"));
        if (!Number.isFinite(nextPage) || nextPage < 1 || nextPage > totalPages || nextPage === page) {
          return;
        }
        state.pagination[tabKey].page = nextPage;
        onChange();
        const tabPanel = document.getElementById(\`tab-\${tabKey}\`);
        if (tabPanel && typeof tabPanel.scrollIntoView === "function") {
          tabPanel.scrollIntoView({ behavior: "smooth", block: "start" });
        }
      });
    });

    const sizeSelect = nav.querySelector("[data-page-size-select]");
    if (sizeSelect) {
      sizeSelect.addEventListener("change", () => {
        const nextSize = Number(sizeSelect.value);
        if (Number.isFinite(nextSize) && nextSize > 0) {
          state.pagination[tabKey].pageSize = nextSize;
          state.pagination[tabKey].page = 1;
          onChange();
        }
      });
    }
  }

  function esc(value) {
    return String(value ?? "")
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;")
      .replace(/'/g, "&#39;");
  }

  function safeHttpsUrl(rawUrl) {
    if (!rawUrl || typeof rawUrl !== "string") {
      return "";
    }
    try {
      const parsed = new URL(rawUrl);
      return parsed.protocol === "https:" ? parsed.toString() : "";
    } catch {
      return "";
    }
  }

  function clampPct(value) {
    const num = Number(value);
    if (!Number.isFinite(num)) {
      return 0;
    }
    return Math.max(0, Math.min(100, Number(num.toFixed(1))));
  }

  function pct(num, den) {
    return den === 0 ? 100 : Number(((num / den) * 100).toFixed(1));
  }

  function getScopedServices() {
    if (!state.bundle) return [];
    if (state.selectedServiceId === "all") {
      return state.bundle.services;
    }
    return state.bundle.services.filter((s) => s.serviceId === state.selectedServiceId);
  }

  function computeScopeMetrics(services) {
    let totalOps = 0;
    let testedOps = 0;
    let untestedOps = 0;
    let passedClean = 0;
    let passedMismatch = 0;
    let blocked = 0;
    let failed = 0;
    let testedBlocked = 0;
    let testedPending = 0;
    let totalDisc = 0;
    let blockingDisc = 0;
    let warningDisc = 0;
    let examples = 0;
    let oavCompleteExamples = 0;

    const byLocation = {
      path: { total: 0, exercised: 0 },
      query: { total: 0, exercised: 0 },
      header: { total: 0, exercised: 0 },
      body: { total: 0, exercised: 0 },
    };
    let reqTotal = 0;
    let reqEx = 0;
    let optTotal = 0;
    let optEx = 0;

    for (const s of services) {
      totalOps += s.apiCoverage.totalOperations;
      testedOps += s.apiCoverage.testedOperations;
      untestedOps += s.apiCoverage.untestedOperations;
      passedClean += s.apiCoverage.passedClean;
      passedMismatch += s.apiCoverage.passedWithMismatch;
      blocked += s.apiCoverage.blocked;
      failed += s.apiCoverage.failedServiceError;
      totalDisc += s.discrepancySummary.total;
      blockingDisc += s.discrepancySummary.blocking;
      warningDisc += s.discrepancySummary.warning;
      examples += s.generatedExamplesCount;
      oavCompleteExamples += Number(s.oavCompleteExamplesCount) || 0;
      for (const op of s.operations || []) {
        const directlyTested =
          Number(op.attempts) > 0 ||
          (Array.isArray(op.wireAttempts) && op.wireAttempts.length > 0);
        if (!directlyTested) continue;
        if (op.status === "blocked") testedBlocked++;
        if (op.status === "pending" || op.status === "skipped") testedPending++;
      }

      const p = s.parameterCoverage;
      reqTotal += p.requiredTotal;
      reqEx += p.requiredExercised;
      optTotal += p.optionalTotal;
      optEx += p.optionalExercised;
      for (const loc of ["path", "query", "header", "body"]) {
        byLocation[loc].total += p.byLocation[loc].total;
        byLocation[loc].exercised += p.byLocation[loc].exercised;
      }
    }

    const paramTotal = reqTotal + optTotal;
    const paramEx = reqEx + optEx;
    return {
      serviceCount: services.length,
      totalOps,
      testedOps,
      untestedOps,
      apiPct: pct(testedOps, totalOps),
      passPct: testedOps === 0 ? 0 : pct(passedClean, testedOps),
      passedClean,
      passedMismatch,
      blocked,
      failed,
      testedBlocked,
      testedPending,
      paramTotal,
      paramEx,
      paramPct: pct(paramEx, paramTotal),
      reqTotal,
      reqEx,
      reqPct: pct(reqEx, reqTotal),
      optTotal,
      optEx,
      optPct: pct(optEx, optTotal),
      byLocation,
      totalDisc,
      blockingDisc,
      warningDisc,
      examples,
      oavCompleteExamples,
    };
  }

  function statusBadgeHtml(status) {
    if (status === "passed") {
      return '<span class="badge badge-passed">passed</span>';
    }
    if (status === "passed_with_mismatch") {
      return '<span class="badge badge-mismatch">mismatch</span>';
    }
    if (status === "blocked") {
      return '<span class="badge badge-blocked">blocked</span>';
    }
    if (status === "failed_service_error") {
      return '<span class="badge badge-blocking">failed</span>';
    }
    return \`<span class="badge badge-neutral">\${esc(status)}</span>\`;
  }

  function renderEndpointBadge(armBaseUrl) {
    if (!armBaseUrl || armBaseUrl.toLowerCase() === "https://management.azure.com") {
      return "";
    }
    let label = armBaseUrl;
    try {
      const u = new URL(armBaseUrl);
      label = \`\${u.host}\${u.pathname && u.pathname !== "/" ? u.pathname : ""}\`;
    } catch {
      // Keep raw string if not parseable.
    }
    return \`<span class="canary-pill" title="Custom / Canary ARM endpoint">\${esc(label)}</span>\`;
  }

  function renderServicesGrid() {
    const grid = document.getElementById("servicesGrid");
    const allBtn = document.getElementById("selectAllServicesBtn");
    const multiService = state.bundle.services.length > 1;
    allBtn.classList.toggle("hidden", !multiService);
    allBtn.classList.toggle("active", state.selectedServiceId === "all");
    allBtn.setAttribute("aria-pressed", String(state.selectedServiceId === "all"));

    grid.innerHTML = state.bundle.services
      .map((svc) => {
        const isSelected = state.selectedServiceId === svc.serviceId || !multiService;
        const specUrl = safeHttpsUrl(svc.githubSpecUrl);
        const specHtml = specUrl
          ? \`<a href="\${esc(specUrl)}" target="_blank" rel="noopener noreferrer" data-ext-link="1">\${esc(svc.specRelativeDir)} ↗</a>\`
          : esc(svc.specRelativeDir);
        const selectBtnHtml = multiService
          ? \`<button type="button" class="btn btn-secondary btn-sm \${isSelected ? "active" : ""}" aria-pressed="\${isSelected ? "true" : "false"}" data-select-service="\${esc(svc.serviceId)}">\${isSelected ? "Selected ✓" : "Filter to Run"}</button>\`
          : "";
        return \`
          <div class="service-card \${isSelected ? "selected" : ""}" data-service-id="\${esc(svc.serviceId)}">
            <div class="service-card-top">
              <div>
                <div class="service-ns">\${esc(svc.providerNamespace)}</div>
                <div class="muted">\${specHtml}</div>
              </div>
              <div class="tag-row">
                \${renderEndpointBadge(svc.armBaseUrl)}
                <span class="version-tag">\${esc(svc.apiVersion)}</span>
                \${selectBtnHtml}
              </div>
            </div>
            <div class="service-metrics">
              <div class="mini-metric">
                <div class="mini-metric-label">API Coverage</div>
                <div class="mini-metric-val">\${clampPct(svc.apiCoverage.coveragePercent)}%</div>
                <div class="mini-metric-sub">\${Number(svc.apiCoverage.testedOperations) || 0} / \${Number(svc.apiCoverage.totalOperations) || 0} ops</div>
              </div>
              <div class="mini-metric">
                <div class="mini-metric-label">API Pass Rate</div>
                <div class="mini-metric-val">\${clampPct(svc.apiCoverage.passRatePercent)}%</div>
                <div class="mini-metric-sub">\${Number(svc.apiCoverage.passedClean) || 0} / \${Number(svc.apiCoverage.testedOperations) || 0} tested</div>
              </div>
              <div class="mini-metric">
                <div class="mini-metric-label">Param Coverage</div>
                <div class="mini-metric-val">\${clampPct(svc.parameterCoverage.percent)}%</div>
                <div class="mini-metric-sub">Req \${clampPct(svc.parameterCoverage.requiredPercent)}% · Opt \${clampPct(svc.parameterCoverage.optionalPercent)}%</div>
              </div>
              <div class="mini-metric">
                <div class="mini-metric-label">Discrepancies</div>
                <div class="mini-metric-val">\${Number(svc.discrepancySummary.total) || 0}</div>
                <div class="mini-metric-sub">\${Number(svc.generatedExamplesCount) || 0} examples (\${Number(svc.oavCompleteExamplesCount) || 0} OAV-ready)</div>
              </div>
            </div>
            <div class="service-footer">
              <span>Region: <strong>\${esc(svc.region || "n/a")}</strong> · Test RG: <strong>\${esc(svc.rgCleanupStatus || "n/a")}</strong></span>
              <span>Tested \${esc(String(svc.testedAt || "").slice(0, 10))}</span>
            </div>
          </div>
        \`;
      })
      .join("");

    grid.querySelectorAll("[data-ext-link]").forEach((link) => {
      link.addEventListener("click", (ev) => ev.stopPropagation());
    });

    if (multiService) {
      grid.querySelectorAll("[data-select-service]").forEach((btn) => {
        btn.addEventListener("click", (ev) => {
          ev.stopPropagation();
          const id = btn.getAttribute("data-select-service");
          state.selectedServiceId = state.selectedServiceId === id ? "all" : id;
          resetPaginationPages();
          renderAll();
        });
      });
      grid.querySelectorAll(".service-card").forEach((card) => {
        card.addEventListener("click", () => {
          const id = card.getAttribute("data-service-id");
          state.selectedServiceId = state.selectedServiceId === id ? "all" : id;
          resetPaginationPages();
          renderAll();
        });
      });
    }
  }

  function renderKpis(metrics) {
    const kpiGrid = document.getElementById("kpiGrid");
    kpiGrid.innerHTML = \`
      <div class="kpi-card">
        <div class="kpi-label">Validated Mgmt Services</div>
        <div class="kpi-value">\${metrics.serviceCount}</div>
        <div class="kpi-detail">\${metrics.examples} pure-wire examples (\${metrics.oavCompleteExamples} OAV-complete)</div>
      </div>
      <div class="kpi-card">
        <div class="kpi-label">API Operation Coverage</div>
        <div class="kpi-value">\${clampPct(metrics.apiPct)}%</div>
        <div class="kpi-detail">
          <strong>\${metrics.testedOps} / \${metrics.totalOps}</strong> directly tested
          · Untested: \${metrics.untestedOps}
        </div>
        <div class="progress-track">
          <div class="progress-fill green" style="width: \${clampPct(metrics.apiPct)}%"></div>
        </div>
      </div>
      <div class="kpi-card">
        <div class="kpi-label">API Pass Rate</div>
        <div class="kpi-value">\${clampPct(metrics.passPct)}%</div>
        <div class="kpi-detail">
          <strong>\${metrics.passedClean} / \${metrics.testedOps}</strong> tested operations passed cleanly
          (Mismatch: \${metrics.passedMismatch} · Failed: \${metrics.failed} · Tested blocked: \${metrics.testedBlocked} · Tested pending: \${metrics.testedPending})
        </div>
        <div class="progress-track">
          <div class="progress-fill green" style="width: \${clampPct(metrics.passPct)}%"></div>
        </div>
      </div>
      <div class="kpi-card">
        <div class="kpi-label">Parameter &amp; Body Coverage</div>
        <div class="kpi-value">\${clampPct(metrics.paramPct)}%</div>
        <div class="kpi-detail">
          <strong>\${metrics.paramEx} / \${metrics.paramTotal}</strong> params
          (Required: <strong>\${clampPct(metrics.reqPct)}%</strong> [\${metrics.reqEx}/\${metrics.reqTotal}] · Optional: <strong>\${clampPct(metrics.optPct)}%</strong> [\${metrics.optEx}/\${metrics.optTotal}])
        </div>
        <div class="progress-track">
          <div class="progress-fill" style="width: \${clampPct(metrics.paramPct)}%"></div>
        </div>
      </div>
      <div class="kpi-card">
        <div class="kpi-label">Spec-vs-Live Discrepancies</div>
        <div class="kpi-value">\${metrics.totalDisc}</div>
        <div class="kpi-detail">
          Blocking: <strong>\${metrics.blockingDisc}</strong> · Warning: <strong>\${metrics.warningDisc}</strong>
        </div>
      </div>
    \`;
  }

  function renderOperationsTable(services) {
    const search = document.getElementById("opSearchInput").value.trim().toLowerCase();
    const statusFilter = document.getElementById("opStatusFilter").value;
    const methodFilter = document.getElementById("opMethodFilter").value;

    const rows = [];
    for (const svc of services) {
      for (const op of svc.operations) {
        if (statusFilter !== "all" && op.status !== statusFilter) continue;
        if (methodFilter !== "all" && op.method !== methodFilter) continue;
        if (search) {
          const hay =
            \`\${svc.providerNamespace} \${op.operationId} \${op.pathTemplate} \${op.sourceLabel || ""} \${op.resourceType}\`.toLowerCase();
          if (!hay.includes(search)) continue;
        }
        rows.push({ svc, op });
      }
    }

    document.getElementById("opsTabCount").textContent = String(rows.length);

    const tbody = document.getElementById("operationsTableBody");
    const pageMeta = paginateItems(rows, "operations");
    renderPaginationBar("operationsPagination", "operations", pageMeta, () =>
      renderOperationsTable(getScopedServices()),
    );
    if (rows.length === 0) {
      tbody.innerHTML =
        '<tr><td colspan="8" class="muted">No operations match the active filters.</td></tr>';
      return;
    }

    tbody.innerHTML = pageMeta.pageItems
      .map(({ svc, op }) => {
        const lroBadge = op.observedLro?.detected
          ? \`<span class="badge badge-neutral" title="Polled \${Number(op.observedLro.pollCount) || 0}x via \${esc(op.observedLro.pollingHeaderUsed || "wire")}">LRO (\${Number(op.observedLro.pollCount) || 0} polls)</span>\`
          : op.isLroDeclared
            ? \`<span class="badge badge-neutral">LRO (sync \${Number(op.lastHttpStatus) || 200})</span>\`
            : "";
        const srcUrl = safeHttpsUrl(op.githubSourceUrl);
        const sourceCell = srcUrl
          ? \`<a href="\${esc(srcUrl)}" target="_blank" rel="noopener noreferrer" data-ext-link="1"><code>\${esc(op.sourceLabel)}</code></a>\`
          : op.sourceLabel
            ? \`<code>\${esc(op.sourceLabel)}</code>\`
            : "-";

        return \`
          <tr class="clickable-row" data-svc="\${esc(svc.serviceId)}" data-op="\${esc(op.operationId)}">
            <td>
              <div><strong>\${esc(svc.providerNamespace.replace(/^Microsoft\\./, ""))}</strong></div>
              <div class="muted">\${esc(svc.apiVersion)}</div>
            </td>
            <td>
              <button type="button" class="op-link-btn" data-open-svc="\${esc(svc.serviceId)}" data-open-op="\${esc(op.operationId)}"><strong><code>\${esc(op.operationId)}</code></strong></button>
              \${op.blockerReason ? \`<div class="muted">\${esc(String(op.blockerReason).slice(0, 85))}</div>\` : ""}
            </td>
            <td>
              <span class="verb verb-\${esc(op.method)}">\${esc(op.method)}</span>
              <span class="route-code">\${esc(op.pathTemplate)}</span>
            </td>
            <td>\${sourceCell}</td>
            <td>\${esc(op.phase)} \${lroBadge}</td>
            <td>
              \${statusBadgeHtml(op.status)}
              \${op.lastHttpStatus ? \`<span class="muted">HTTP \${Number(op.lastHttpStatus)}</span>\` : ""}
            </td>
            <td class="param-bar-cell">
              <div><strong>\${Number(op.parameterStats.exercised) || 0}/\${Number(op.parameterStats.total) || 0}</strong> (\${clampPct(op.parameterStats.percent)}%)</div>
              <div class="progress-track">
                <div class="progress-fill" style="width: \${clampPct(op.parameterStats.percent)}%"></div>
              </div>
            </td>
            <td>\${op.discrepancyCount > 0 ? \`<span class="badge badge-warning">\${Number(op.discrepancyCount)}</span>\` : '<span class="muted">0</span>'}</td>
          </tr>
        \`;
      })
      .join("");

    tbody.querySelectorAll("[data-ext-link]").forEach((link) => {
      link.addEventListener("click", (ev) => ev.stopPropagation());
    });

    tbody.querySelectorAll("[data-open-op]").forEach((btn) => {
      btn.addEventListener("click", (ev) => {
        ev.stopPropagation();
        openOperationDrawer(
          btn.getAttribute("data-open-svc"),
          btn.getAttribute("data-open-op"),
          btn,
        );
      });
    });

    tbody.querySelectorAll("tr.clickable-row").forEach((tr) => {
      tr.addEventListener("click", () => {
        const rowBtn = tr.querySelector("[data-open-op]");
        openOperationDrawer(tr.getAttribute("data-svc"), tr.getAttribute("data-op"), rowBtn);
      });
    });
  }

  function renderParametersTable(services, metrics) {
    document.getElementById("paramsTabCount").textContent = \`\${clampPct(metrics.paramPct)}%\`;

    const locCards = document.getElementById("paramLocationCards");
    locCards.innerHTML = ["path", "query", "header", "body"]
      .map((loc) => {
        const item = metrics.byLocation[loc];
        const p = pct(item.exercised, item.total);
        return \`
          <div class="mini-metric">
            <div class="mini-metric-label">\${esc(loc)} Parameters</div>
            <div class="mini-metric-val">\${item.exercised} / \${item.total} (\${clampPct(p)}%)</div>
          </div>
        \`;
      })
      .join("");

    const locFilter = document.getElementById("paramLocationFilter").value;
    const stateFilter = document.getElementById("paramStateFilter").value;
    const search = document.getElementById("opSearchInput").value.trim().toLowerCase();

    const items = [];
    for (const svc of services) {
      for (const op of svc.operations) {
        for (const param of op.parameters) {
          if (locFilter !== "all" && param.in !== locFilter) continue;
          if (stateFilter === "untested" && param.exercised) continue;
          if (stateFilter === "exercised" && !param.exercised) continue;
          if (stateFilter === "required" && !param.required) continue;
          if (stateFilter === "optional" && param.required) continue;
          if (search) {
            const hay =
              \`\${svc.providerNamespace} \${op.operationId} \${param.name} \${param.type}\`.toLowerCase();
            if (!hay.includes(search)) continue;
          }
          items.push({ svc, op, param });
        }
      }
    }

    const tbody = document.getElementById("parametersTableBody");
    const pageMeta = paginateItems(items, "parameters");
    renderPaginationBar("parametersPagination", "parameters", pageMeta, () => {
      const scoped = getScopedServices();
      renderParametersTable(scoped, computeScopeMetrics(scoped));
    });
    if (items.length === 0) {
      tbody.innerHTML =
        '<tr><td colspan="8" class="muted">No parameters match the active filters.</td></tr>';
      return;
    }

    tbody.innerHTML = pageMeta.pageItems
      .map(
        ({ svc, op, param }) => \`
          <tr class="clickable-row" data-svc="\${esc(svc.serviceId)}" data-op="\${esc(op.operationId)}">
            <td>\${esc(svc.providerNamespace.replace(/^Microsoft\\./, ""))}</td>
            <td><button type="button" class="op-link-btn" data-open-svc="\${esc(svc.serviceId)}" data-open-op="\${esc(op.operationId)}"><code>\${esc(op.operationId)}</code></button></td>
            <td><strong><code>\${esc(param.name)}</code></strong></td>
            <td><span class="badge badge-neutral">\${esc(param.in)}</span></td>
            <td>\${param.required ? "<strong>Required</strong>" : '<span class="muted">Optional</span>'}</td>
            <td><code>\${esc(param.type)}</code></td>
            <td>
              \${
                param.exercised
                  ? '<span class="badge badge-passed">✓ Exercised</span>'
                  : '<span class="badge badge-mismatch">○ Untested</span>'
              }
            </td>
            <td><code>\${esc(param.sampleValue ?? "-")}</code></td>
          </tr>
        \`,
      )
      .join("");

    tbody.querySelectorAll("[data-open-op]").forEach((btn) => {
      btn.addEventListener("click", (ev) => {
        ev.stopPropagation();
        openOperationDrawer(
          btn.getAttribute("data-open-svc"),
          btn.getAttribute("data-open-op"),
          btn,
        );
      });
    });

    tbody.querySelectorAll("tr.clickable-row").forEach((tr) => {
      tr.addEventListener("click", () => {
        const rowBtn = tr.querySelector("[data-open-op]");
        openOperationDrawer(tr.getAttribute("data-svc"), tr.getAttribute("data-op"), rowBtn);
      });
    });
  }

  function populateDiscrepancyRuleOptions(services) {
    const catSelect = document.getElementById("discCategoryFilter");
    if (catSelect) {
      const prevCat = catSelect.value;
      const presentCats = new Set(API_QUALITY_CATEGORY_ORDER);
      for (const s of services) {
        for (const d of s.discrepancies) {
          if (d.category) presentCats.add(d.category);
        }
      }
      catSelect.innerHTML =
        '<option value="all">All API Quality Categories</option>' +
        [...presentCats]
          .map((c) => \`<option value="\${esc(c)}">\${esc(c)}</option>\`)
          .join("");
      if ([...presentCats].includes(prevCat)) {
        catSelect.value = prevCat;
      }
    }

    const select = document.getElementById("discRuleFilter");
    const prev = select.value;
    const rules = new Set();
    for (const s of services) {
      for (const d of s.discrepancies) {
        rules.add(d.ruleId);
      }
    }
    select.innerHTML =
      '<option value="all">All Rules</option>' +
      [...rules]
        .sort()
        .map((r) => \`<option value="\${esc(r)}">\${esc(r)}</option>\`)
        .join("");
    if ([...rules].includes(prev)) {
      select.value = prev;
    }
  }

  function getNormalizedSourceRefs(d) {
    const refs =
      Array.isArray(d.sourceRefs) && d.sourceRefs.length > 0
        ? d.sourceRefs
        : d.sourceLabel
          ? [
              {
                role: "operation",
                symbol: d.operationId,
                sourceLabel: d.sourceLabel,
                githubSourceUrl: d.githubSourceUrl,
              },
            ]
          : [];
    return refs.slice(0, 6);
  }

  function findDefaultSnippetIndex(refs) {
    const idx = refs.findIndex(
      (r) => r.snippet && Array.isArray(r.snippet.lines) && r.snippet.lines.length > 0,
    );
    return idx >= 0 ? idx : 0;
  }

  function renderSourceRefChipsHtml(d, groupId, activeIdx) {
    const refs = getNormalizedSourceRefs(d);
    if (refs.length === 0) {
      return "";
    }
    const roleLabelMap = {
      definition: "Type Definition",
      property: "Property",
      operation: "Operation",
    };
    const hasAnySnippet = refs.some(
      (r) => r.snippet && Array.isArray(r.snippet.lines) && r.snippet.lines.length > 0,
    );
    const chipsHtml = refs
      .map((ref, idx) => {
        const role = ref.role || "operation";
        const roleLabel = roleLabelMap[role] || role;
        const url = safeHttpsUrl(ref.githubSourceUrl);
        const isActive = hasAnySnippet && idx === activeIdx;
        const hasSnippet = Boolean(
          ref.snippet && Array.isArray(ref.snippet.lines) && ref.snippet.lines.length > 0,
        );
        const switchHtml = hasSnippet
          ? \`<button type="button" class="source-ref-switch" data-snippet-group="\${esc(groupId)}" data-snippet-idx="\${idx}" aria-pressed="\${isActive ? "true" : "false"}" title="Display \${esc(roleLabel)} TypeSpec snippet"><span class="source-ref-role">\${esc(roleLabel)}</span><code>\${esc(ref.symbol || d.operationId)}</code></button>\`
          : \`<span class="source-ref-label"><span class="source-ref-role">\${esc(roleLabel)}</span><code>\${esc(ref.symbol || d.operationId)}</code></span>\`;
        const fileLinkHtml = ref.sourceLabel
          ? url
            ? \`<a class="source-ref-file-link" href="\${esc(url)}" target="_blank" rel="noopener noreferrer" title="Open \${esc(ref.sourceLabel)} on GitHub">\${esc(ref.sourceLabel)} ↗</a>\`
            : \`<span class="source-ref-file-label">\${esc(ref.sourceLabel)}</span>\`
          : "";
        return \`<span class="source-ref-pill role-\${esc(role)}\${isActive ? " active" : ""}">\${switchHtml}\${fileLinkHtml}</span>\`;
      })
      .join("");
    return \`<div class="source-refs-row">\${chipsHtml}</div>\`;
  }

  function renderSnippetInnerHtml(snippet) {
    if (!snippet || !Array.isArray(snippet.lines) || snippet.lines.length === 0) {
      return "";
    }
    const { startLine, highlightLine, lines } = snippet;
    const rowsHtml = lines
      .map((lineText, idx) => {
        const lineNum = Number(startLine) + idx;
        const isHl = lineNum === Number(highlightLine);
        return \`<div class="tsp-snippet-line\${isHl ? " highlight" : ""}"><span class="tsp-snippet-ln">\${lineNum}</span><span>\${esc(lineText)}</span></div>\`;
      })
      .join("");
    return \`<div class="tsp-snippet" aria-label="TypeSpec source excerpt">\${rowsHtml}</div>\`;
  }

  function renderTypeSpecSnippetHtml(d, groupId, activeIdx) {
    const refs = getNormalizedSourceRefs(d);
    const activeRef = refs[activeIdx];
    const inner = renderSnippetInnerHtml(activeRef?.snippet);
    if (!inner && !refs.some((r) => r.snippet && r.snippet.lines?.length > 0)) {
      return "";
    }
    return \`<div class="tsp-snippet-slot" data-snippet-slot="\${esc(groupId)}">\${inner}</div>\`;
  }

  function bindSourceRefSwitchers(rootEl, groupMap) {
    if (!rootEl) return;
    rootEl.querySelectorAll("[data-snippet-group]").forEach((btn) => {
      btn.addEventListener("click", () => {
        const groupId = btn.getAttribute("data-snippet-group");
        const idx = Number(btn.getAttribute("data-snippet-idx"));
        const d = groupMap.get(groupId);
        if (!d || !Number.isInteger(idx)) return;
        const refs = getNormalizedSourceRefs(d);
        const chosen = refs[idx];
        const slot = rootEl.querySelector(\`[data-snippet-slot="\${CSS.escape(groupId)}"]\`);
        if (slot) {
          slot.innerHTML = renderSnippetInnerHtml(chosen?.snippet);
        }
        rootEl.querySelectorAll(\`[data-snippet-group="\${CSS.escape(groupId)}"]\`).forEach((b) => {
          const isMatch = Number(b.getAttribute("data-snippet-idx")) === idx;
          b.setAttribute("aria-pressed", isMatch ? "true" : "false");
          const pill = b.closest(".source-ref-pill");
          if (pill) {
            pill.classList.toggle("active", isMatch);
          }
        });
      });
    });
  }

  function findOperationByIds(serviceId, operationId) {
    const svc = state.bundle?.services?.find((s) => s.serviceId === serviceId);
    return svc?.operations?.find((o) => o.operationId === operationId) || null;
  }

  function normalizeJsonPointerPath(rawPath) {
    return String(rawPath || "")
      .replace(/^\\$\\.?/, "")
      .replace(/\\[(\\d+)\\]/g, ".$1")
      .replace(/\\.+/g, ".")
      .replace(/^\\.|\\.$/g, "");
  }

  function formatJsonLinesWithPaths(rootValue) {
    const out = [];
    const pushLine = (text, pathStr) => {
      const normalized = normalizeJsonPointerPath(pathStr);
      out.push({
        lineNum: out.length + 1,
        text,
        path: normalized,
        lowerPath: normalized.toLowerCase(),
      });
    };
    const isSimple = (v) =>
      v === null ||
      typeof v !== "object" ||
      (Array.isArray(v) ? v.length === 0 : Object.keys(v).length === 0);

    const walk = (val, currentPath, indent, keyPrefix, trailingComma) => {
      if (isSimple(val)) {
        const serialized =
          val === undefined ? "null" : Array.isArray(val) ? "[]" : typeof val === "object" && val !== null ? "{}" : JSON.stringify(val);
        pushLine(\`\${indent}\${keyPrefix}\${serialized}\${trailingComma}\`, currentPath);
        return;
      }
      if (Array.isArray(val)) {
        pushLine(\`\${indent}\${keyPrefix}[\`, currentPath);
        for (let i = 0; i < val.length; i++) {
          const childPath = currentPath ? \`\${currentPath}.\${i}\` : String(i);
          const comma = i < val.length - 1 ? "," : "";
          walk(val[i], childPath, \`\${indent}  \`, "", comma);
        }
        pushLine(\`\${indent}]\${trailingComma}\`, "");
        return;
      }
      const entries = Object.entries(val).filter(([, v]) => v !== undefined);
      if (entries.length === 0) {
        pushLine(\`\${indent}\${keyPrefix}{}\${trailingComma}\`, currentPath);
        return;
      }
      pushLine(\`\${indent}\${keyPrefix}{\`, currentPath);
      for (let i = 0; i < entries.length; i++) {
        const [k, v] = entries[i];
        const childPath = currentPath ? \`\${currentPath}.\${k}\` : k;
        const comma = i < entries.length - 1 ? "," : "";
        walk(v, childPath, \`\${indent}  \`, \`\${JSON.stringify(k)}: \`, comma);
      }
      pushLine(\`\${indent}}\${trailingComma}\`, "");
    };

    walk(rootValue, "", "", "", "");
    return out;
  }

  function resolveDiscrepancyExampleTargets(d, exampleContent) {
    if (!d || !exampleContent || typeof exampleContent !== "object") {
      return [];
    }
    const responsesObj =
      exampleContent.responses && typeof exampleContent.responses === "object"
        ? exampleContent.responses
        : {};
    const availableStatuses = Object.keys(responsesObj);
    const ev = d.evidence && typeof d.evidence === "object" ? d.evidence : {};

    let statusCandidate =
      ev.statusCode ?? ev.initialStatus ?? ev.actualStatusCode ?? ev.status ?? null;
    if (statusCandidate === null || statusCandidate === undefined) {
      const m =
        String(d.specExpectation || "").match(/(?:HTTP|on)\\s+(\\d{3})\\b/i) ||
        String(d.summary || "").match(/(?:HTTP|on)\\s+(\\d{3})\\b/i);
      if (m) statusCandidate = m[1];
    }
    const statusStr = statusCandidate !== null && statusCandidate !== undefined ? String(statusCandidate) : null;
    const targetStatuses =
      statusStr && availableStatuses.includes(statusStr)
        ? [statusStr]
        : availableStatuses.length > 0
          ? availableStatuses
          : statusStr
            ? [statusStr]
            : [];

    const paramsObj =
      exampleContent.parameters && typeof exampleContent.parameters === "object"
        ? exampleContent.parameters
        : {};
    const bodyParamKey = Object.keys(paramsObj).find(
      (k) => paramsObj[k] && typeof paramsObj[k] === "object" && !Array.isArray(paramsObj[k]),
    );

    const targets = [];
    const seen = new Set();
    const addTarget = (pathStr, caseInsensitive = false) => {
      const norm = normalizeJsonPointerPath(pathStr);
      if (!norm) return;
      const key = \`\${caseInsensitive ? norm.toLowerCase() : norm}::\${caseInsensitive}\`;
      if (seen.has(key)) return;
      seen.add(key);
      targets.push({ path: norm, lowerPath: norm.toLowerCase(), caseInsensitive });
    };

    const rule = d.ruleId;
    if (rule === "SCHEMA-RESPONSE-DRIFT") {
      const issues = Array.isArray(ev.issues) ? ev.issues : [];
      if (issues.length > 0) {
        for (const issue of issues) {
          const rawP = normalizeJsonPointerPath(issue?.path);
          if (!rawP) continue;
          for (const st of targetStatuses) {
            if (rawP === "response.body") {
              addTarget(\`responses.\${st}.body\`);
            } else if (rawP.startsWith("response.body.")) {
              addTarget(\`responses.\${st}.body.\${rawP.slice("response.body.".length)}\`);
            } else if (rawP === "response.headers") {
              addTarget(\`responses.\${st}.headers\`);
            } else if (rawP.startsWith("response.headers.")) {
              addTarget(\`responses.\${st}.headers.\${rawP.slice("response.headers.".length)}\`, true);
            } else if (rawP.startsWith("request.body.") && bodyParamKey) {
              addTarget(\`parameters.\${bodyParamKey}.\${rawP.slice("request.body.".length)}\`);
            } else {
              addTarget(\`responses.\${st}.body.\${rawP}\`);
            }
          }
        }
      } else {
        for (const st of targetStatuses) {
          addTarget(\`responses.\${st}.body\`);
        }
      }
    } else if (rule === "LRO-HEADER-DRIFT" || rule === "LRO-UNDECLARED") {
      const pollingOrder = ["azure-asyncoperation", "operation-location", "location"];
      const declaredLower = Array.isArray(ev.declaredHeaders)
        ? ev.declaredHeaders.map((h) => String(h).toLowerCase())
        : [];
      for (const st of targetStatuses) {
        const hdrs =
          responsesObj[st] && typeof responsesObj[st].headers === "object" && responsesObj[st].headers
            ? responsesObj[st].headers
            : null;
        let matchedAny = false;
        if (hdrs) {
          const lowerKeys = Object.keys(hdrs).map((k) => k.toLowerCase());
          // Prioritize unexpected polling header first, then any present polling header.
          const prioritized = [
            ...pollingOrder.filter((h) => lowerKeys.includes(h) && !declaredLower.includes(h)),
            ...pollingOrder.filter((h) => lowerKeys.includes(h)),
          ];
          for (const h of prioritized) {
            addTarget(\`responses.\${st}.headers.\${h}\`, true);
            matchedAny = true;
            if (rule === "LRO-HEADER-DRIFT") break;
          }
          if (!matchedAny) {
            addTarget(\`responses.\${st}.headers\`);
            matchedAny = true;
          }
        }
        if (rule === "LRO-UNDECLARED") {
          const bodyObj = responsesObj[st]?.body;
          if (bodyObj && typeof bodyObj === "object" && bodyObj.properties?.provisioningState !== undefined) {
            addTarget(\`responses.\${st}.body.properties.provisioningState\`);
            matchedAny = true;
          }
        }
        if (!matchedAny) {
          addTarget(\`responses.\${st}\`);
        }
      }
    } else if (rule === "STATUS-CODE-DRIFT") {
      for (const st of targetStatuses) {
        addTarget(\`responses.\${st}\`);
      }
    } else if (rule === "SCHEMA-REQUEST-REJECTED" || rule === "ERROR-ENVELOPE-DRIFT") {
      for (const st of targetStatuses) {
        const bodyObj = responsesObj[st]?.body;
        if (bodyObj && typeof bodyObj === "object" && bodyObj.error?.code !== undefined) {
          addTarget(\`responses.\${st}.body.error.code\`);
        } else {
          addTarget(\`responses.\${st}.body\`);
        }
      }
    } else if (rule === "LRO-FINAL-STATE-DRIFT") {
      for (const st of targetStatuses) {
        addTarget(\`responses.\${st}.body\`);
      }
    } else if (rule === "PAGEABLE-CONTRACT-DRIFT") {
      const itemName = ev.declaredPageable?.itemName || "value";
      for (const st of targetStatuses) {
        const bodyObj = responsesObj[st]?.body;
        if (bodyObj && typeof bodyObj === "object" && "nextLink" in bodyObj) {
          addTarget(\`responses.\${st}.body.nextLink\`);
        } else if (bodyObj && typeof bodyObj === "object" && itemName in bodyObj) {
          addTarget(\`responses.\${st}.body.\${itemName}\`);
        } else {
          addTarget(\`responses.\${st}.body\`);
        }
      }
    } else if (rule === "PROVISIONING-STATE-DRIFT") {
      for (const st of targetStatuses) {
        addTarget(\`responses.\${st}.body.properties.provisioningState\`);
      }
    } else if (rule === "ROUNDTRIP-MUTABILITY-DRIFT") {
      const dropped = Array.isArray(ev.droppedProperties) ? ev.droppedProperties : [];
      for (const prop of dropped) {
        if (bodyParamKey) {
          addTarget(\`parameters.\${bodyParamKey}.\${prop}\`);
        }
        for (const st of targetStatuses) {
          addTarget(\`responses.\${st}.body.\${prop}\`);
        }
      }
    }

    return targets;
  }

  function centerPinnedLineInCodeBox(codeBox, pinnedIdx = 0) {
    if (!codeBox) return;
    const pinnedEls = [...codeBox.querySelectorAll(".json-line.highlight")];
    if (pinnedEls.length === 0) return;
    const target = pinnedEls[pinnedIdx % pinnedEls.length];
    const targetTop = Math.max(
      0,
      target.offsetTop - Math.round((codeBox.clientHeight - target.offsetHeight) / 2),
    );
    codeBox.scrollTop = targetTop;
  }

  function centerPinnedLinesInPanel(panelEl) {
    if (!panelEl) return;
    panelEl.querySelectorAll(".json-code-view.has-pinned").forEach((codeBox) => {
      centerPinnedLineInCodeBox(codeBox, 0);
    });
  }

  function renderInlineExamplesHtml(examples, discrepancy) {
    return examples
      .map((ex, exIdx) => {
        const obsCodes =
          Array.isArray(ex.observedStatusCodes) && ex.observedStatusCodes.length > 0
            ? ex.observedStatusCodes.join(", ")
            : "";
        const oavBadge =
          ex.oavComplete === false
            ? \`<span class="badge badge-neutral">Wire-Subset\${obsCodes ? \` [\${esc(obsCodes)}]\` : ""}</span>\`
            : obsCodes
              ? \`<span class="badge badge-passed">OAV-Complete [\${esc(obsCodes)}]</span>\`
              : "";
        const lines = formatJsonLinesWithPaths(ex.content);
        const targets = resolveDiscrepancyExampleTargets(discrepancy, ex.content);
        const pinnedLines = [];
        const rowsHtml = lines
          .map((ln) => {
            const isPinned =
              ln.path.length > 0 &&
              targets.some((t) =>
                t.caseInsensitive ? ln.lowerPath === t.lowerPath : ln.path === t.path,
              );
            if (isPinned) {
              pinnedLines.push({ lineNum: ln.lineNum, path: ln.path });
            }
            return \`<div class="json-line\${isPinned ? " highlight" : ""}" data-json-line="\${ln.lineNum}"><span class="json-ln">\${ln.lineNum}</span><span>\${esc(ln.text)}</span></div>\`;
          })
          .join("");
        const pinSummary =
          pinnedLines.length > 0
            ? \`<button type="button" class="pin-jump-btn" data-pin-jump="\${exIdx}" data-pin-cursor="0" title="Center pinned discrepancy line in view">Pinned: L\${pinnedLines[0].lineNum}\${pinnedLines.length > 1 ? \` (+\${pinnedLines.length - 1})\` : ""} · <code>\${esc(pinnedLines[0].path)}</code></button>\`
            : "";
        return \`
          <div class="disc-inline-example-item" data-example-item="\${exIdx}">
            <div class="disc-inline-example-header">
              <span>Redacted Live Example: <code>\${esc(ex.name)}.json</code></span>
              <span class="disc-inline-example-badges">\${pinSummary}\${oavBadge}</span>
            </div>
            <div class="json-code-view\${pinnedLines.length > 0 ? " has-pinned" : ""}" aria-label="Redacted live example JSON">\${rowsHtml}</div>
          </div>
        \`;
      })
      .join("");
  }

  function resolveDiscrepancyWireTargets(discrepancy, exchange, section) {
    if (!discrepancy || !exchange) return [];
    const status = String(exchange.response?.status ?? "");
    const syntheticExample = {
      parameters: {
        body: exchange.request?.body,
      },
      responses: {
        [status]: {
          headers: exchange.response?.headers || {},
          body: exchange.response?.body,
        },
      },
    };
    const targets = resolveDiscrepancyExampleTargets(discrepancy, syntheticExample);
    const prefixes =
      section === "request-body"
        ? ["parameters.body"]
        : section === "response-body"
          ? [\`responses.\${status}.body\`]
          : section === "response-headers"
            ? [\`responses.\${status}.headers\`]
            : [];
    const mapped = [];
    for (const target of targets) {
      for (const prefix of prefixes) {
        if (target.path === prefix) {
          mapped.push({ ...target, path: "", lowerPath: "" });
        } else if (target.path.startsWith(\`\${prefix}.\`)) {
          const path = target.path.slice(prefix.length + 1);
          mapped.push({ ...target, path, lowerPath: path.toLowerCase() });
        }
      }
    }
    return mapped;
  }

  function renderJsonPayloadHtml(value, targets, ariaLabel) {
    if (value === undefined || value === null || value === "") {
      return '<div class="wire-empty">No body returned.</div>';
    }
    const lines = formatJsonLinesWithPaths(value);
    let pinnedCount = 0;
    const rows = lines
      .map((ln) => {
        const isPinned =
          ln.path.length > 0 &&
          (targets || []).some((target) =>
            target.caseInsensitive
              ? ln.lowerPath === target.lowerPath
              : ln.path === target.path,
          );
        if (isPinned) pinnedCount++;
        return \`<div class="json-line\${isPinned ? " highlight" : ""}" data-json-line="\${ln.lineNum}"><span class="json-ln">\${ln.lineNum}</span><span>\${esc(ln.text)}</span></div>\`;
      })
      .join("");
    return \`<div class="json-code-view\${pinnedCount > 0 ? " has-pinned" : ""}" aria-label="\${esc(ariaLabel)}">\${rows}</div>\`;
  }

  function renderHeadersDetailsHtml(title, headers, targets, prefix) {
    const headerObj = headers && typeof headers === "object" ? headers : {};
    const count = Object.keys(headerObj).length;
    return \`
      <details class="wire-headers">
        <summary>\${esc(title)} (\${count})</summary>
        \${renderJsonPayloadHtml(headerObj, targets || [], \`\${prefix} \${title}\`)}
      </details>
    \`;
  }

  function renderLiveExchangeDetailHtml(attempt, exchange, discrepancy, prefix) {
    if (!attempt || !exchange) {
      return '<div class="muted">No correlated live exchange is available.</div>';
    }
    const status = Number(exchange.response?.status) || 0;
    const statusClass = status >= 400 ? "error" : status >= 300 ? "redirect" : "success";
    const requestTargets = resolveDiscrepancyWireTargets(
      discrepancy,
      exchange,
      "request-body",
    );
    const responseTargets = resolveDiscrepancyWireTargets(
      discrepancy,
      exchange,
      "response-body",
    );
    const responseHeaderTargets = resolveDiscrepancyWireTargets(
      discrepancy,
      exchange,
      "response-headers",
    );
    const responseBody =
      exchange.response?.body !== undefined
        ? exchange.response.body
        : exchange.response?.rawTextSnippet;
    return \`
      <div class="wire-exchange-detail" data-wire-detail="\${esc(prefix)}">
        <div class="wire-exchange-meta">
          <span class="badge badge-neutral">Attempt \${Number(attempt.sequence)}</span>
          <span class="badge badge-neutral">\${esc(attempt.scenario || "default")}</span>
          <span class="badge badge-neutral">\${esc(exchange.step)}</span>
          <span class="verb verb-\${esc(exchange.request?.method || "")}">\${esc(exchange.request?.method || "")}</span>
          <span class="http-status http-status-\${statusClass}">HTTP \${status}</span>
          <span class="muted">\${Number(exchange.durationMs) || 0} ms</span>
        </div>
        <code class="route-code wire-target-url">\${esc(exchange.request?.sanitizedUrl || "")}</code>
        \${attempt.failureReason ? \`<div class="wire-failure-reason"><strong>Probe result:</strong> \${esc(attempt.failureReason)}</div>\` : ""}
        <div class="wire-body-grid">
          <section class="wire-body-panel">
            <h5>Request Body</h5>
            \${renderJsonPayloadHtml(exchange.request?.body, requestTargets, "Sanitized request body")}
          </section>
          <section class="wire-body-panel">
            <h5>Response Body</h5>
            \${renderJsonPayloadHtml(responseBody, responseTargets, "Sanitized response body")}
          </section>
        </div>
        <div class="wire-header-grid">
          \${renderHeadersDetailsHtml("Request Headers", exchange.request?.headers, [], "Sanitized")}
          \${renderHeadersDetailsHtml("Response Headers", exchange.response?.headers, responseHeaderTargets, "Sanitized")}
        </div>
      </div>
    \`;
  }

  function findWireEvidence(op, discrepancy) {
    const ref = Array.isArray(discrepancy?.wireEvidenceRefs)
      ? discrepancy.wireEvidenceRefs[0]
      : null;
    if (!ref || !Array.isArray(op?.wireAttempts)) return null;
    const attempt = op.wireAttempts.find((item) => item.attemptId === ref.attemptId);
    const exchange = attempt?.exchanges?.[Number(ref.exchangeIndex)];
    return attempt && exchange ? { attempt, exchange, ref } : null;
  }

  function getDefaultWireSelection(op, requestedRef) {
    const attempts = Array.isArray(op?.wireAttempts) ? op.wireAttempts : [];
    if (attempts.length === 0) return null;
    let attempt = requestedRef
      ? attempts.find((item) => item.attemptId === requestedRef.attemptId)
      : null;
    if (!attempt && op.status === "failed_service_error") {
      attempt = [...attempts]
        .reverse()
        .find((item) => item.exchanges.some((exchange) => Number(exchange.response?.status) >= 400));
    }
    attempt = attempt || attempts[attempts.length - 1];
    let exchangeIndex =
      requestedRef && attempt.attemptId === requestedRef.attemptId
        ? Number(requestedRef.exchangeIndex)
        : 0;
    if (op.status === "failed_service_error" && !requestedRef) {
      const failedExchangeIndex = attempt.exchanges.findIndex(
        (exchange) => Number(exchange.response?.status) >= 400,
      );
      if (failedExchangeIndex >= 0) {
        exchangeIndex = failedExchangeIndex;
      }
    }
    if (!Number.isInteger(exchangeIndex) || exchangeIndex < 0 || !attempt.exchanges[exchangeIndex]) {
      exchangeIndex = 0;
    }
    return { attemptId: attempt.attemptId, exchangeIndex };
  }

  function renderWireAttemptExplorerHtml(op, requestedRef) {
    const attempts = Array.isArray(op?.wireAttempts) ? op.wireAttempts : [];
    if (attempts.length === 0) {
      return '<p class="muted">No live request/response payload was recorded for this operation.</p>';
    }
    const selected = getDefaultWireSelection(op, requestedRef);
    return \`
      <div class="wire-attempt-explorer" data-wire-explorer>
        <div class="wire-selector-label">Attempts</div>
        <div class="wire-selector-row" role="tablist" aria-label="Probe attempts">
          \${attempts
            .map((attempt) => {
              const lastStatus = attempt.exchanges[attempt.exchanges.length - 1]?.response?.status;
              const active = selected?.attemptId === attempt.attemptId;
              return \`
                <button type="button" class="wire-selector-btn\${active ? " active" : ""}" data-wire-attempt-select="\${esc(attempt.attemptId)}" aria-selected="\${active ? "true" : "false"}">
                  #\${Number(attempt.sequence)} · \${esc(attempt.scenario || "default")}\${lastStatus ? \` · HTTP \${Number(lastStatus)}\` : ""}
                </button>
              \`;
            })
            .join("")}
        </div>
        \${attempts
          .map((attempt) => {
            const attemptActive = selected?.attemptId === attempt.attemptId;
            const selectedExchange =
              attemptActive && selected ? selected.exchangeIndex : 0;
            return \`
              <div class="wire-attempt-panel\${attemptActive ? "" : " hidden"}" data-wire-attempt-panel="\${esc(attempt.attemptId)}">
                <div class="wire-selector-label">Exchange steps</div>
                <div class="wire-selector-row" role="tablist" aria-label="HTTP exchange steps">
                  \${attempt.exchanges
                    .map((exchange, exchangeIndex) => {
                      const active = selectedExchange === exchangeIndex;
                      return \`
                        <button type="button" class="wire-selector-btn\${active ? " active" : ""}" data-wire-exchange-select="\${exchangeIndex}" aria-selected="\${active ? "true" : "false"}">
                          \${esc(exchange.step)} · HTTP \${Number(exchange.response?.status) || 0}
                        </button>
                      \`;
                    })
                    .join("")}
                </div>
                \${attempt.exchanges
                  .map(
                    (exchange, exchangeIndex) => \`
                      <div class="wire-exchange-panel\${selectedExchange === exchangeIndex ? "" : " hidden"}" data-wire-exchange-panel="\${exchangeIndex}">
                        \${renderLiveExchangeDetailHtml(attempt, exchange, null, \`\${attempt.attemptId}-\${exchangeIndex}\`)}
                      </div>
                    \`,
                  )
                  .join("")}
              </div>
            \`;
          })
          .join("")}
      </div>
    \`;
  }

  function bindWireAttemptExplorer(container) {
    if (!container) return;
    container.querySelectorAll("[data-wire-explorer]").forEach((explorer) => {
      explorer.querySelectorAll("[data-wire-attempt-select]").forEach((button) => {
        button.addEventListener("click", () => {
          const attemptId = button.getAttribute("data-wire-attempt-select");
          explorer.querySelectorAll("[data-wire-attempt-select]").forEach((item) => {
            const active = item === button;
            item.classList.toggle("active", active);
            item.setAttribute("aria-selected", active ? "true" : "false");
          });
          explorer.querySelectorAll("[data-wire-attempt-panel]").forEach((panel) => {
            panel.classList.toggle(
              "hidden",
              panel.getAttribute("data-wire-attempt-panel") !== attemptId,
            );
          });
        });
      });
      explorer.querySelectorAll("[data-wire-attempt-panel]").forEach((attemptPanel) => {
        attemptPanel.querySelectorAll("[data-wire-exchange-select]").forEach((button) => {
          button.addEventListener("click", () => {
            const exchangeIndex = button.getAttribute("data-wire-exchange-select");
            attemptPanel.querySelectorAll("[data-wire-exchange-select]").forEach((item) => {
              const active = item === button;
              item.classList.toggle("active", active);
              item.setAttribute("aria-selected", active ? "true" : "false");
            });
            attemptPanel.querySelectorAll("[data-wire-exchange-panel]").forEach((panel) => {
              panel.classList.toggle(
                "hidden",
                panel.getAttribute("data-wire-exchange-panel") !== exchangeIndex,
              );
            });
          });
        });
      });
    });
  }

  function renderDiscrepancies(services) {
    const catSelect = document.getElementById("discCategoryFilter");
    const categoryFilter = catSelect ? catSelect.value : "all";
    const ruleFilter = document.getElementById("discRuleFilter").value;
    const sevFilter = document.getElementById("discSeverityFilter").value;

    const catCounts = {};
    for (const c of API_QUALITY_CATEGORY_ORDER) {
      catCounts[c] = 0;
    }

    const list = [];
    for (const s of services) {
      for (const d of s.discrepancies) {
        const cat = d.category || "Inconsistency Between API Behavior and API Spec";
        if (ruleFilter === "all" || d.ruleId === ruleFilter) {
          if (sevFilter === "all" || d.severity === sevFilter) {
            catCounts[cat] = (catCounts[cat] || 0) + 1;
          }
        }
        if (categoryFilter !== "all" && cat !== categoryFilter) continue;
        if (ruleFilter !== "all" && d.ruleId !== ruleFilter) continue;
        if (sevFilter !== "all" && d.severity !== sevFilter) continue;
        list.push(d);
      }
    }

    const catCardsEl = document.getElementById("discCategoryCards");
    if (catCardsEl) {
      catCardsEl.innerHTML = Object.entries(catCounts)
        .map(([catName, count]) => {
          const isActive = categoryFilter === catName;
          return \`
            <button
              type="button"
              class="cat-card \${isActive ? "active" : ""}"
              data-disc-cat="\${esc(catName)}"
              aria-pressed="\${isActive ? "true" : "false"}"
            >
              <div class="cat-card-label">\${esc(catName)}</div>
              <div class="cat-card-count">\${Number(count) || 0}</div>
            </button>
          \`;
        })
        .join("");
      catCardsEl.querySelectorAll("[data-disc-cat]").forEach((btn) => {
        btn.addEventListener("click", () => {
          const clicked = btn.getAttribute("data-disc-cat");
          if (catSelect) {
            catSelect.value = catSelect.value === clicked ? "all" : clicked;
          }
          resetPaginationPages("discrepancies");
          renderDiscrepancies(getScopedServices());
        });
      });
    }

    document.getElementById("discTabCount").textContent = String(list.length);
    const container = document.getElementById("discrepanciesList");
    const pageMeta = paginateItems(list, "discrepancies");
    renderPaginationBar("discrepanciesPagination", "discrepancies", pageMeta, () =>
      renderDiscrepancies(getScopedServices()),
    );
    if (list.length === 0) {
      container.innerHTML =
        '<div class="muted">No behavioral discrepancies detected for the selected service/filter scope.</div>';
      return;
    }

    const snippetGroupMap = new Map();
    container.innerHTML = pageMeta.pageItems
      .map((d, idx) => {
        const groupId = \`disc-page-\${pageMeta.page}-\${idx}\`;
        snippetGroupMap.set(groupId, d);
        const refs = getNormalizedSourceRefs(d);
        const defaultIdx = findDefaultSnippetIndex(refs);
        const catBadge = d.category
          ? \`<span class="badge badge-category">\${esc(d.category)}</span>\`
          : "";
        const sourceRefsHtml = renderSourceRefChipsHtml(d, groupId, defaultIdx);
        const snippetHtml = renderTypeSpecSnippetHtml(d, groupId, defaultIdx);
        const op = findOperationByIds(d.serviceId, d.operationId);
        const liveEvidence = findWireEvidence(op, d);
        let liveBoxHtml;
        if (liveEvidence) {
          liveBoxHtml = \`
            <div
              class="disc-box disc-box-interactive"
              data-live-exchange-toggle="\${idx}"
              role="button"
              tabindex="0"
              aria-expanded="false"
              title="Click to show or hide the sanitized live exchange"
            >
              <div class="disc-box-header">
                <span class="mini-metric-label">Actual Live Wire Behavior</span>
                <span class="disc-live-toggle-hint" data-toggle-hint>Show live exchange ▾</span>
              </div>
              <div>\${esc(d.actualWireBehavior)}</div>
              <div class="disc-inline-example hidden" data-live-exchange-panel>
                \${renderLiveExchangeDetailHtml(
                  liveEvidence.attempt,
                  liveEvidence.exchange,
                  d,
                  \`disc-\${pageMeta.page}-\${idx}\`,
                )}
              </div>
            </div>
          \`;
        } else if (op) {
          liveBoxHtml = \`
            <div
              class="disc-box disc-box-interactive"
              data-disc-open-svc="\${esc(d.serviceId)}"
              data-disc-open-op="\${esc(d.operationId)}"
              role="button"
              tabindex="0"
              title="Open sanitized wire trace for this operation"
            >
              <div class="disc-box-header">
                <span class="mini-metric-label">Actual Live Wire Behavior</span>
                <span class="disc-live-toggle-hint">Inspect operation attempts ↗</span>
              </div>
              <div>\${esc(d.actualWireBehavior)}</div>
            </div>
          \`;
        } else {
          liveBoxHtml = \`
            <div class="disc-box">
              <div class="mini-metric-label">Actual Live Wire Behavior</div>
              <div>\${esc(d.actualWireBehavior)}</div>
            </div>
          \`;
        }
        return \`
          <article class="disc-card \${esc(d.severity)}">
            <div class="disc-header">
              <div>
                <span class="badge badge-\${esc(d.severity)}">\${esc(String(d.severity).toUpperCase())}</span>
                \${catBadge}
                <strong><code>\${esc(d.ruleId)}</code></strong> —
                <button type="button" class="op-link-btn" data-disc-open-svc="\${esc(d.serviceId)}" data-disc-open-op="\${esc(d.operationId)}"\${liveEvidence ? \` data-disc-open-attempt="\${esc(liveEvidence.ref.attemptId)}" data-disc-open-exchange="\${Number(liveEvidence.ref.exchangeIndex)}"\` : ""} title="Inspect live wire attempts and generated examples"><code>\${esc(d.operationId)}</code></button>
              </div>
              <span class="version-tag">\${esc(d.providerNamespace)} @ \${esc(d.apiVersion)}</span>
            </div>
            <div><strong>\${esc(d.summary)}</strong></div>
            \${sourceRefsHtml}
            <div class="disc-grid">
              <div class="disc-box">
                <div class="mini-metric-label">TypeSpec Expectation</div>
                <div>\${esc(d.specExpectation)}</div>
                \${snippetHtml}
              </div>
              \${liveBoxHtml}
            </div>
          </article>
        \`;
      })
      .join("");

    bindSourceRefSwitchers(container, snippetGroupMap);

    container.querySelectorAll("[data-live-exchange-toggle]").forEach((box) => {
      const toggle = () => {
        const panel = box.querySelector("[data-live-exchange-panel]");
        const hint = box.querySelector("[data-toggle-hint]");
        if (!panel) return;
        const willExpand = panel.classList.contains("hidden");
        panel.classList.toggle("hidden", !willExpand);
        box.classList.toggle("expanded", willExpand);
        box.setAttribute("aria-expanded", willExpand ? "true" : "false");
        if (hint) {
          hint.textContent = willExpand ? "Hide live exchange ▴" : "Show live exchange ▾";
        }
        if (willExpand) {
          requestAnimationFrame(() => centerPinnedLinesInPanel(panel));
        }
      };
      box.querySelectorAll("[data-pin-jump]").forEach((jumpBtn) => {
        jumpBtn.addEventListener("click", (evt) => {
          evt.stopPropagation();
          const item = jumpBtn.closest("[data-example-item]");
          const codeBox = item?.querySelector(".json-code-view");
          if (!codeBox) return;
          const pinnedCount = codeBox.querySelectorAll(".json-line.highlight").length;
          if (pinnedCount === 0) return;
          const cur = Number(jumpBtn.getAttribute("data-pin-cursor") || "0");
          const next = pinnedCount > 1 ? (cur + 1) % pinnedCount : 0;
          jumpBtn.setAttribute("data-pin-cursor", String(next));
          centerPinnedLineInCodeBox(codeBox, next);
        });
      });
      box.addEventListener("click", (evt) => {
        if (evt.target instanceof Element && evt.target.closest("[data-live-exchange-panel]")) {
          return;
        }
        const sel = window.getSelection ? window.getSelection() : null;
        if (sel && sel.toString().length > 0) {
          return;
        }
        toggle();
      });
      box.addEventListener("keydown", (evt) => {
        if (evt.target !== box) return;
        if (evt.key === "Enter" || evt.key === " ") {
          evt.preventDefault();
          toggle();
        }
      });
    });

    container.querySelectorAll("[data-disc-open-op]").forEach((el) => {
      const open = () => {
        openOperationDrawer(
          el.getAttribute("data-disc-open-svc"),
          el.getAttribute("data-disc-open-op"),
          el,
          el.getAttribute("data-disc-open-attempt")
            ? {
                attemptId: el.getAttribute("data-disc-open-attempt"),
                exchangeIndex: Number(el.getAttribute("data-disc-open-exchange") || "0"),
              }
            : null,
        );
      };
      el.addEventListener("click", open);
      if (el.tagName !== "BUTTON") {
        el.addEventListener("keydown", (evt) => {
          if (evt.key === "Enter" || evt.key === " ") {
            evt.preventDefault();
            open();
          }
        });
      }
    });
  }

  function setBackgroundInert(inert) {
    for (const sel of ["header.topbar", "#mainContainer"]) {
      const el = document.querySelector(sel);
      if (!el) continue;
      if (inert) {
        el.inert = true;
        el.setAttribute("inert", "");
        el.setAttribute("aria-hidden", "true");
      } else {
        el.inert = false;
        el.removeAttribute("inert");
        el.removeAttribute("aria-hidden");
      }
    }
  }

  function getDrawerFocusableElements() {
    const drawer = document.getElementById("detailDrawer");
    if (!drawer || drawer.classList.contains("hidden")) {
      return [];
    }
    return [...drawer.querySelectorAll('button:not([disabled]), [href], input:not([disabled]), select:not([disabled]), textarea:not([disabled]), [tabindex]:not([tabindex="-1"])')];
  }

  function openOperationDrawer(serviceId, operationId, triggerEl, requestedRef = null) {
    const svc = state.bundle.services.find((s) => s.serviceId === serviceId);
    const op = svc?.operations.find((o) => o.operationId === operationId);
    if (!svc || !op) return;
    if (triggerEl && typeof triggerEl.focus === "function") {
      state.lastDrawerTrigger = triggerEl;
    }

    document.getElementById("drawerServiceLabel").textContent =
      \`\${svc.providerNamespace} (\${svc.apiVersion})\`;
    document.getElementById("drawerOpTitle").textContent = op.operationId;

    const opDiscrepancies = svc.discrepancies.filter((d) => d.operationId === op.operationId);
    const wireHtml =
      Array.isArray(op.wireSteps) && op.wireSteps.length > 0
        ? \`
          <h4>Wire HTTP Exchanges (\${op.wireSteps.length})</h4>
          <div class="table-wrap" style="margin-bottom:18px">
            <table class="data-table">
              <thead>
                <tr>
                  <th>Step</th>
                  <th>Verb</th>
                  <th>Status</th>
                  <th>Duration</th>
                  <th>Sanitized Target Path</th>
                </tr>
              </thead>
              <tbody>
                \${op.wireSteps
                  .map(
                    (ws) => \`
                    <tr>
                      <td><span class="badge badge-neutral">\${esc(ws.step)}</span></td>
                      <td><span class="verb verb-\${esc(ws.method)}">\${esc(ws.method)}</span></td>
                      <td><strong>HTTP \${Number(ws.status)}</strong></td>
                      <td>\${Number(ws.durationMs) || 0} ms</td>
                      <td><code class="route-code">\${esc(ws.sanitizedUrl)}</code></td>
                    </tr>
                  \`,
                  )
                  .join("")}
              </tbody>
            </table>
          </div>
        \`
        : "";
    const wireExplorerHtml = renderWireAttemptExplorerHtml(op, requestedRef);

    const exampleHtml =
      op.examples.length > 0
        ? op.examples
            .map((ex) => {
              const obsCodes =
                Array.isArray(ex.observedStatusCodes) && ex.observedStatusCodes.length > 0
                  ? ex.observedStatusCodes.join(", ")
                  : "";
              const missingCodes =
                Array.isArray(ex.missingDeclaredStatusCodes) &&
                ex.missingDeclaredStatusCodes.length > 0
                  ? ex.missingDeclaredStatusCodes.join(", ")
                  : "";
              const oavBadge =
                ex.oavComplete === false
                  ? \`<span class="badge badge-neutral" title="\${esc((ex.oavIssues || []).join(" "))}">Wire-Subset [\${esc(obsCodes || "partial")}]\${missingCodes ? \` · missing declared [\${esc(missingCodes)}]\` : ""}</span>\`
                  : obsCodes
                    ? \`<span class="badge badge-passed">OAV-Complete [\${esc(obsCodes)}]</span>\`
                    : "";
              return \`
                <h4>Generated Positive 2xx Example: <code>\${esc(ex.name)}.json</code> \${oavBadge}</h4>
                <pre class="code-pre">\${esc(JSON.stringify(ex.content, null, 2))}</pre>
              \`;
            })
            .join("")
        : '<p class="muted">No positive 2xx generated example recorded for this operation.</p>';

    const drawerSnippetGroupMap = new Map();
    const discHtml =
      opDiscrepancies.length > 0
        ? \`
          <h4>Detected Discrepancies (\${opDiscrepancies.length})</h4>
          \${opDiscrepancies
            .map((d, idx) => {
              const groupId = \`drawer-disc-\${idx}\`;
              drawerSnippetGroupMap.set(groupId, d);
              const refs = getNormalizedSourceRefs(d);
              const defaultIdx = findDefaultSnippetIndex(refs);
              return \`
              <div class="disc-card \${esc(d.severity)}" style="margin-bottom:10px">
                \${d.category ? \`<span class="badge badge-category">\${esc(d.category)}</span> \` : ""}
                <strong><code>\${esc(d.ruleId)}</code></strong>: \${esc(d.summary)}
                \${renderSourceRefChipsHtml(d, groupId, defaultIdx)}
                \${renderTypeSpecSnippetHtml(d, groupId, defaultIdx)}
                <div class="muted" style="margin-top:6px">Live: \${esc(d.actualWireBehavior)}</div>
              </div>
            \`;
            })
            .join("")}
        \`
        : "";

    document.getElementById("drawerBody").innerHTML = \`
      <div style="margin-bottom:14px">
        <span class="verb verb-\${esc(op.method)}">\${esc(op.method)}</span>
        <code class="route-code">\${esc(op.pathTemplate)}</code>
      </div>
      <div class="service-metrics" style="margin-bottom:16px">
        <div class="mini-metric">
          <div class="mini-metric-label">Execution Status</div>
          <div class="mini-metric-val">\${statusBadgeHtml(op.status)} \${op.lastHttpStatus ? \`HTTP \${Number(op.lastHttpStatus)}\` : ""}</div>
        </div>
        <div class="mini-metric">
          <div class="mini-metric-label">Parameter Coverage</div>
          <div class="mini-metric-val">\${Number(op.parameterStats.exercised) || 0}/\${Number(op.parameterStats.total) || 0} (\${clampPct(op.parameterStats.percent)}%)</div>
          <div class="mini-metric-sub">Req \${clampPct(op.parameterStats.requiredPercent)}% · Opt \${clampPct(op.parameterStats.optionalPercent)}%</div>
        </div>
        <div class="mini-metric">
          <div class="mini-metric-label">Wire LRO State</div>
          <div class="mini-metric-val">\${op.observedLro?.detected ? \`\${Number(op.observedLro.pollCount) || 0} polls\` : "Sync"}</div>
          <div class="mini-metric-sub">\${esc(op.observedLro?.pollingHeaderUsed || op.phase)}</div>
        </div>
      </div>
      \${op.blockerReason ? \`<div class="disc-card blocking" style="margin-bottom:14px"><strong>Blocker:</strong> \${esc(op.blockerReason)}</div>\` : ""}
      \${discHtml}
      \${wireHtml}
      <h4>Sanitized Live Request / Response Attempts</h4>
      \${wireExplorerHtml}
      <h4>Parameters &amp; Request Body Properties (\${op.parameters.length})</h4>
      <div class="table-wrap" style="margin-bottom:18px">
        <table class="data-table">
          <thead>
            <tr>
              <th>Name</th>
              <th>In</th>
              <th>Req</th>
              <th>Type</th>
              <th>State</th>
              <th>Sample</th>
            </tr>
          </thead>
          <tbody>
            \${op.parameters
              .map(
                (p) => \`
                <tr>
                  <td><code>\${esc(p.name)}</code></td>
                  <td>\${esc(p.in)}</td>
                  <td>\${p.required ? "Yes" : "No"}</td>
                  <td><code>\${esc(p.type)}</code></td>
                  <td>\${p.exercised ? '<span class="badge badge-passed">✓</span>' : '<span class="badge badge-mismatch">○</span>'}</td>
                  <td><code>\${esc(p.sampleValue ?? "-")}</code></td>
                </tr>
              \`,
              )
              .join("")}
          </tbody>
        </table>
      </div>
      <h4>Generated Positive 2xx Examples</h4>
      \${exampleHtml}
    \`;

    bindSourceRefSwitchers(document.getElementById("drawerBody"), drawerSnippetGroupMap);
    bindWireAttemptExplorer(document.getElementById("drawerBody"));

    setBackgroundInert(true);
    document.getElementById("drawerBackdrop").classList.remove("hidden");
    document.getElementById("detailDrawer").classList.remove("hidden");
    const closeBtn = document.getElementById("closeDrawerBtn");
    if (closeBtn && typeof closeBtn.focus === "function") {
      closeBtn.focus();
    }
  }

  function closeDrawer() {
    document.getElementById("drawerBackdrop").classList.add("hidden");
    document.getElementById("detailDrawer").classList.add("hidden");
    setBackgroundInert(false);
    if (state.lastDrawerTrigger && typeof state.lastDrawerTrigger.focus === "function") {
      state.lastDrawerTrigger.focus();
      state.lastDrawerTrigger = null;
    }
  }

  function updateActiveTabVisibility() {
    document.querySelectorAll(".tab").forEach((btn) => {
      btn.classList.toggle("active", btn.getAttribute("data-tab") === state.activeTab);
    });
    document
      .getElementById("tab-operations")
      .classList.toggle("hidden", state.activeTab !== "operations");
    document
      .getElementById("tab-parameters")
      .classList.toggle("hidden", state.activeTab !== "parameters");
    document
      .getElementById("tab-discrepancies")
      .classList.toggle("hidden", state.activeTab !== "discrepancies");

    document
      .getElementById("operationsFilters")
      .classList.toggle("hidden", state.activeTab === "discrepancies");
    document
      .getElementById("parametersFilters")
      .classList.toggle("hidden", state.activeTab !== "parameters");
    document
      .getElementById("discrepanciesFilters")
      .classList.toggle("hidden", state.activeTab !== "discrepancies");
  }

  function renderAll() {
    const scoped = getScopedServices();
    const metrics = computeScopeMetrics(scoped);
    renderServicesGrid();
    renderKpis(metrics);
    populateDiscrepancyRuleOptions(scoped);
    renderOperationsTable(scoped);
    renderParametersTable(scoped, metrics);
    renderDiscrepancies(scoped);
    updateActiveTabVisibility();
  }

  async function bootstrap() {
    try {
      let data = window.__ARM_BLACKBOX_PORTAL_DATA__ || null;
      if (!data) {
        const resp = await fetch("./assets/portal-data.json");
        if (!resp.ok) {
          throw new Error(\`HTTP \${resp.status}\`);
        }
        data = await resp.json();
      }

      state.bundle = data;
      const customEndpoints = [
        ...new Set(
          (data.services || [])
            .map((s) => s.armBaseUrl)
            .filter((u) => u && u.toLowerCase() !== "https://management.azure.com"),
        ),
      ];
      document.getElementById("envPill").textContent =
        customEndpoints.length === 1
          ? \`Target Endpoint: \${customEndpoints[0]}\`
          : customEndpoints.length > 1
            ? \`Custom / Canary Endpoints (\${customEndpoints.length})\`
            : "Target Endpoint: https://management.azure.com";
      document.getElementById("generatedAtLabel").textContent = \`Report generated \${String(
        data.generatedAt || "",
      )
        .replace("T", " ")
        .slice(
          0,
          19,
        )} UTC · Click any operation row to inspect sanitized live attempts, parameters & generated examples\`;

      document.getElementById("loadingState").classList.add("hidden");
      document.getElementById("dashboardContent").classList.remove("hidden");
      renderAll();
    } catch (err) {
      document.getElementById("loadingState").innerHTML =
        \`<p style="color:#b91c1c">Failed to load local blackbox report: \${esc(err?.message || err)}</p>\`;
    }
  }

  document.getElementById("selectAllServicesBtn").addEventListener("click", () => {
    state.selectedServiceId = "all";
    resetPaginationPages();
    renderAll();
  });

  document.querySelectorAll(".tab").forEach((btn) => {
    btn.addEventListener("click", () => {
      state.activeTab = btn.getAttribute("data-tab");
      updateActiveTabVisibility();
    });
  });

  for (const id of [
    "opSearchInput",
    "opStatusFilter",
    "opMethodFilter",
    "paramLocationFilter",
    "paramStateFilter",
    "discCategoryFilter",
    "discRuleFilter",
    "discSeverityFilter",
  ]) {
    document.getElementById(id).addEventListener("input", () => {
      resetPaginationPages();
      renderAll();
    });
    document.getElementById(id).addEventListener("change", () => {
      resetPaginationPages();
      renderAll();
    });
  }

  document.getElementById("closeDrawerBtn").addEventListener("click", closeDrawer);
  document.getElementById("drawerBackdrop").addEventListener("click", closeDrawer);
  document.addEventListener("keydown", (ev) => {
    const drawer = document.getElementById("detailDrawer");
    if (!drawer || drawer.classList.contains("hidden")) {
      return;
    }
    if (ev.key === "Escape") {
      ev.preventDefault();
      closeDrawer();
      return;
    }
    if (ev.key === "Tab") {
      const focusable = getDrawerFocusableElements();
      if (focusable.length === 0) {
        ev.preventDefault();
        drawer.focus();
        return;
      }
      const first = focusable[0];
      const last = focusable[focusable.length - 1];
      const active = document.activeElement;
      if (ev.shiftKey) {
        if (active === first || !drawer.contains(active)) {
          ev.preventDefault();
          last.focus();
        }
      } else if (active === last || !drawer.contains(active)) {
        ev.preventDefault();
        first.focus();
      }
    }
  });

  bootstrap();
})();
`;
