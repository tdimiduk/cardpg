(function () {
  const root = document.documentElement;
  const savedTheme = localStorage.getItem("cardpg-theme");
  if (savedTheme === "light") root.setAttribute("data-theme", "light");
  // Mermaid diagram rendering (with light/dark theme sync)
  let mermaidRenderSeq = 0;
  async function renderMermaidDiagrams() {
    if (typeof window.mermaid === "undefined") return;
    const blocks = document.querySelectorAll(".mermaid-block");
    if (!blocks.length) return;

    const isLight = root.getAttribute("data-theme") === "light";
    window.mermaid.initialize({
      startOnLoad: false,
      securityLevel: "loose",
      theme: isLight ? "default" : "dark",
    });

    for (const block of blocks) {
      const pre = block.querySelector("pre.mermaid");
      if (block.dataset.mermaidSrc === undefined) {
        block.dataset.mermaidSrc = pre ? pre.textContent : "";
      }
      const src = block.dataset.mermaidSrc;
      if (!src.trim()) continue;

      let diagramEl = block.querySelector(".mermaid-diagram");
      if (!diagramEl) {
        diagramEl = document.createElement("div");
        diagramEl.className = "mermaid-diagram";
        block.appendChild(diagramEl);
      }
      const errEl = block.querySelector(".mermaid-error");
      if (errEl) errEl.remove();

      const id = "cardpg-mermaid-" + ++mermaidRenderSeq;
      try {
        const { svg, bindFunctions } = await window.mermaid.render(id, src);
        diagramEl.innerHTML = svg;
        if (typeof bindFunctions === "function") {
          bindFunctions(diagramEl);
        }
        if (pre) pre.hidden = true;
        diagramEl.hidden = false;
      } catch (err) {
        const stray = document.getElementById("d" + id);
        if (stray) stray.remove();
        diagramEl.hidden = true;
        if (pre) pre.hidden = false;
        const msg = document.createElement("div");
        msg.className = "mermaid-error";
        msg.textContent =
          "Mermaid render error: " +
          (err && err.message ? err.message : String(err));
        block.insertBefore(msg, block.firstChild);
      }
    }
  }

  const themeBtn = document.getElementById("theme-toggle");
  if (themeBtn)
    themeBtn.addEventListener("click", () => {
      const next =
        root.getAttribute("data-theme") === "light" ? "dark" : "light";
      if (next === "light") root.setAttribute("data-theme", "light");
      else root.removeAttribute("data-theme");
      localStorage.setItem("cardpg-theme", next);
      renderMermaidDiagrams();
    });

  renderMermaidDiagrams();

  // Sidebar filter
  const filterInput = document.getElementById("file-filter");
  if (filterInput) {
    filterInput.addEventListener("input", () => {
      const q = filterInput.value.trim().toLowerCase();
      document.querySelectorAll(".tree-file").forEach((el) => {
        const match = !q || (el.dataset.path || "").includes(q);
        el.style.display = match ? "" : "none";
      });
      if (q)
        document.querySelectorAll(".tree-dir").forEach((d) => (d.open = true));
    });
  }

  // Source line range highlight (#Lstart-Lend)
  function highlightSourceHash() {
    const m = window.location.hash.match(/^#L(\d+)(?:-L(\d+))?$/);
    if (!m) return;
    const start = parseInt(m[1], 10),
      end = m[2] ? parseInt(m[2], 10) : start;
    document
      .querySelectorAll(".source-table tr.line-hl")
      .forEach((r) => r.classList.remove("line-hl"));
    let firstRow = null;
    for (let ln = start; ln <= end; ln++) {
      const row = document.getElementById("L" + ln);
      if (row) {
        row.classList.add("line-hl");
        if (!firstRow) firstRow = row;
      }
    }
    if (firstRow)
      firstRow.scrollIntoView({ behavior: "smooth", block: "center" });
  }
  highlightSourceHash();
  window.addEventListener("hashchange", highlightSourceHash);

  // Citation Inspector
  const dataEl = document.getElementById("citations-data");
  if (!dataEl) return;
  const citations = JSON.parse(dataEl.textContent || "[]");
  const byId = new Map(citations.map((c, idx) => [c.id, { ...c, _idx: idx }]));
  let activeIdx = -1;

  const inspector = document.getElementById("inspector");
  const inspBody = document.getElementById("inspector-body");
  const inspFooter = document.getElementById("inspector-footer");
  const inspCounter = document.getElementById("insp-counter");
  const btnVet = document.getElementById("btn-vet-cite");
  const btnUnverify = document.getElementById("btn-unverify-cite");
  const toastEl = document.getElementById("toast");

  function showToast(msg) {
    if (!toastEl) return;
    toastEl.textContent = msg;
    toastEl.hidden = false;
    clearTimeout(showToast._t);
    showToast._t = setTimeout(() => {
      toastEl.hidden = true;
    }, 2200);
  }

  function esc(s) {
    return String(s || "")
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;");
  }

  function renderInspector(idx, scrollToBadge) {
    if (idx < 0 || idx >= citations.length) return;
    activeIdx = idx;
    const c = citations[idx];
    inspector.hidden = false;
    inspCounter.textContent = "[" + c.number + " / " + citations.length + "]";
    document
      .querySelectorAll(".cite-badge.active-cite")
      .forEach((b) => b.classList.remove("active-cite"));
    const badges = document.querySelectorAll(
      '.cite-badge[data-cite-id="' + CSS.escape(c.id) + '"]',
    );
    badges.forEach((b) => b.classList.add("active-cite"));
    if (scrollToBadge && badges.length > 0) {
      badges[0].scrollIntoView({ behavior: "smooth", block: "center" });
    }
    const statusPill = c.vetted
      ? '<span class="pill pill-good">✓ ' + esc(c.status) + "</span>"
      : '<span class="pill pill-warn">Unverified</span>';
    const srcKind = c.fromSidecar
      ? '<span class="pill" style="background:var(--surface-2);color:var(--muted)">sidecar</span>'
      : '<span class="pill" style="background:var(--surface-2);color:var(--muted)">inline</span>';
    let html = '<div class="insp-id">[^' + esc(c.id) + "]</div>";
    html += '<div class="insp-meta">' + statusPill + srcKind + "</div>";
    if (c.locator) {
      html +=
        '<div class="insp-section-label">Locator</div><div>' +
        esc(c.locator) +
        "</div>";
    }
    if (c.quote) {
      html +=
        '<div class="insp-section-label">Verbatim Quote</div><blockquote class="insp-quote">' +
        esc(c.quote) +
        "</blockquote>";
    }
    if (c.contextLines && c.contextLines.length > 0) {
      const locLabel = c.sourceRelPath
        ? esc(c.sourceRelPath) +
          (c.startLine
            ? "#L" +
              c.startLine +
              (c.endLine && c.endLine !== c.startLine ? "-L" + c.endLine : "")
            : "")
        : "Source Context";
      html +=
        '<div class="insp-section-label">Source Context — ' +
        locLabel +
        "</div>";
      html += '<div class="insp-context">';
      for (const cl of c.contextLines) {
        html +=
          '<div class="ctx-line' +
          (cl.highlighted ? " ctx-hl" : "") +
          '"><span class="ctx-ln">' +
          cl.line +
          '</span><span class="ctx-txt">' +
          esc(cl.text) +
          "</span></div>";
      }
      html += "</div>";
    }
    html += '<div class="insp-links">';
    if (c.sourceUrl)
      html +=
        '<a class="btn btn-subtle" href="' +
        esc(c.sourceUrl) +
        '">Open Full Source →</a>';
    if (c.sourceDocUrl)
      html +=
        '<a class="btn btn-subtle" href="' +
        esc(c.sourceDocUrl) +
        '">Open Cited Doc →</a>';
    html += "</div>";
    inspBody.innerHTML = html;
    inspFooter.hidden = false;
    btnVet.hidden = !!c.vetted;
    btnUnverify.hidden = !c.vetted;
  }

  function updateDocSummary() {
    const sumEl = document.getElementById("doc-vet-summary");
    if (!sumEl) return;
    const v = citations.filter((c) => c.vetted).length;
    const t = citations.length;
    sumEl.textContent = v + " / " + t + " vetted";
    sumEl.className = "pill " + (v === t ? "pill-good" : "pill-warn");
  }

  async function setStatus(action) {
    if (activeIdx < 0) return;
    const c = citations[activeIdx];
    try {
      const resp = await fetch("/api/citation/status", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ doc: window.__CARDPG_DOC__, id: c.id, action }),
      });
      const data = await resp.json();
      if (!data.ok) {
        showToast("Error: " + (data.error || "update failed"));
        return;
      }
      c.vetted = !!data.vetted;
      c.status = data.status;
      document
        .querySelectorAll(
          '.cite-badge[data-cite-id="' + CSS.escape(c.id) + '"]',
        )
        .forEach((b) => {
          b.classList.toggle("cite-vetted", c.vetted);
          b.classList.toggle("cite-unverified", !c.vetted);
        });
      updateDocSummary();
      renderInspector(activeIdx, false);
      showToast(
        c.vetted
          ? "Marked [^" + c.id + "] vetted"
          : "Reset [^" + c.id + "] to unverified",
      );
    } catch (err) {
      showToast("Request failed: " + err.message);
    }
  }

  document.addEventListener("click", (e) => {
    const btn = e.target.closest(".cite-badge");
    if (!btn) return;
    const entry = byId.get(btn.dataset.citeId);
    if (entry) renderInspector(entry._idx, false);
  });

  if (btnVet) btnVet.addEventListener("click", () => setStatus("vet"));
  if (btnUnverify)
    btnUnverify.addEventListener("click", () => setStatus("unverify"));
  const btnPrev = document.getElementById("btn-prev-cite");
  const btnNext = document.getElementById("btn-next-cite");
  const btnClose = document.getElementById("btn-close-inspector");
  const btnToggle = document.getElementById("btn-toggle-inspector");
  const btnNextUnv = document.getElementById("btn-next-unverified");
  const btnCiteMode = document.getElementById("btn-cite-mode");

  if (btnPrev)
    btnPrev.addEventListener("click", () => {
      if (citations.length)
        renderInspector(
          (activeIdx - 1 + citations.length) % citations.length,
          true,
        );
    });
  if (btnNext)
    btnNext.addEventListener("click", () => {
      if (citations.length)
        renderInspector((activeIdx + 1) % citations.length, true);
    });
  if (btnClose)
    btnClose.addEventListener("click", () => {
      inspector.hidden = true;
    });
  if (btnToggle)
    btnToggle.addEventListener("click", () => {
      if (inspector.hidden && activeIdx < 0 && citations.length > 0)
        renderInspector(0, false);
      else inspector.hidden = !inspector.hidden;
    });

  function jumpNextUnverified() {
    if (!citations.length) return;
    for (let step = 1; step <= citations.length; step++) {
      const i = (Math.max(activeIdx, -1) + step) % citations.length;
      if (!citations[i].vetted) {
        renderInspector(i, true);
        return;
      }
    }
    showToast("All citations in this document are vetted!");
  }
  if (btnNextUnv) btnNextUnv.addEventListener("click", jumpNextUnverified);

  const modes = ["full", "dim", "hidden"];
  let modeIdx = 0;
  function applyCiteMode() {
    document.body.classList.remove("cite-mode-dim", "cite-mode-hidden");
    if (modes[modeIdx] === "dim") document.body.classList.add("cite-mode-dim");
    if (modes[modeIdx] === "hidden")
      document.body.classList.add("cite-mode-hidden");
    if (btnCiteMode)
      btnCiteMode.textContent =
        "Citations: " +
        modes[modeIdx][0].toUpperCase() +
        modes[modeIdx].slice(1);
  }
  if (btnCiteMode)
    btnCiteMode.addEventListener("click", () => {
      modeIdx = (modeIdx + 1) % modes.length;
      applyCiteMode();
    });

  // Keyboard shortcuts
  document.addEventListener("keydown", (e) => {
    if (
      e.target &&
      (e.target.tagName === "INPUT" || e.target.tagName === "TEXTAREA")
    )
      return;
    if (e.key === "/") {
      e.preventDefault();
      if (filterInput) filterInput.focus();
    } else if (e.key === "Escape" && inspector && !inspector.hidden) {
      inspector.hidden = true;
    } else if (e.key === "]") {
      if (citations.length)
        renderInspector((activeIdx + 1) % citations.length, true);
    } else if (e.key === "[") {
      if (citations.length)
        renderInspector(
          (activeIdx - 1 + citations.length) % citations.length,
          true,
        );
    } else if (e.key === "n") {
      jumpNextUnverified();
    } else if (e.key === "c") {
      modeIdx = (modeIdx + 1) % modes.length;
      applyCiteMode();
    } else if (e.key === "i") {
      if (inspector.hidden && activeIdx < 0 && citations.length)
        renderInspector(0, false);
      else inspector.hidden = !inspector.hidden;
    } else if (
      e.key === "v" &&
      inspector &&
      !inspector.hidden &&
      activeIdx >= 0 &&
      !citations[activeIdx].vetted
    ) {
      setStatus("vet");
    }
  });
})();
