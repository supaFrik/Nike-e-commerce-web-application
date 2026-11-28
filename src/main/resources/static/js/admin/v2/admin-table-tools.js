/**
 * NIKE ADMIN V2 — DATA TABLE ENHANCEMENTS (admin-table-tools.js)
 * Multi-Select Checkboxes, Floating Bulk Action Bar, Column Visibility Toggles & Rows-Per-Page Pagination
 */
(function (root) {
  function setupTableEnhancements(opts) {
    const {
      tableEl,
      bulkBarId = "av2BulkBar",
      onBulkAction,
      entityName = "mục",
      columnToggleBtnId,
      pageSizeSelectId,
      paginationNavId,
      paginationInfoId,
      onPageChange
    } = opts;

    if (!tableEl) return;

    let selectedIds = new Set();
    const thead = tableEl.querySelector("thead");
    const tbody = tableEl.querySelector("tbody");

    // 1. Inject or wire Header Checkbox
    let headerCheckbox = thead?.querySelector(".av2-select-all-checkbox");
    if (!headerCheckbox && thead) {
      const headerFirstTh = thead.querySelector("tr th:first-child");
      if (headerFirstTh && !headerFirstTh.classList.contains("has-checkbox")) {
        const checkTh = document.createElement("th");
        checkTh.style.width = "40px";
        checkTh.style.textAlign = "center";
        checkTh.className = "has-checkbox";
        checkTh.innerHTML = `<input type="checkbox" class="av2-checkbox av2-select-all-checkbox" title="Chọn tất cả">`;
        thead.querySelector("tr").insertBefore(checkTh, headerFirstTh);
        headerCheckbox = checkTh.querySelector("input");
      }
    }

    // 2. Bulk Action Bar
    let bulkBar = document.getElementById(bulkBarId);
    if (!bulkBar) {
      bulkBar = document.createElement("div");
      bulkBar.id = bulkBarId;
      bulkBar.className = "av2-bulk-bar";
      bulkBar.innerHTML = `
        <span class="av2-bulk-count" style="font-size:0.85rem; font-weight:700;">Đã chọn 0 ${entityName}</span>
        <div style="display:flex; gap:8px;">
          <button type="button" class="av2-btn av2-bulk-export-btn" style="background:#ffffff; color:#0f1012; font-weight:600; font-size:0.75rem; padding:4px 12px; border-radius:6px; border:none; cursor:pointer;">
            Xuất dữ liệu ⤓
          </button>
          <button type="button" class="av2-btn av2-bulk-clear-btn" style="background:rgba(255,255,255,0.14); color:#ffffff; font-size:0.75rem; padding:4px 10px; border-radius:6px; border:none; cursor:pointer;">
            Bỏ chọn
          </button>
        </div>
      `;
      document.body.appendChild(bulkBar);

      bulkBar.querySelector(".av2-bulk-clear-btn")?.addEventListener("click", () => {
        clearSelection();
      });

      bulkBar.querySelector(".av2-bulk-export-btn")?.addEventListener("click", () => {
        AdminToast.info(`Đang chuẩn bị xuất dữ liệu ${selectedIds.size} ${entityName}...`);
      });
    }

    function updateBulkBar() {
      const count = selectedIds.size;
      const countEl = bulkBar.querySelector(".av2-bulk-count");
      if (countEl) countEl.textContent = `Đã chọn ${count} ${entityName}`;

      if (count > 0) {
        bulkBar.classList.add("is-visible");
      } else {
        bulkBar.classList.remove("is-visible");
      }

      if (headerCheckbox) {
        const totalRows = tbody?.querySelectorAll("tr[data-id]").length || 0;
        headerCheckbox.checked = totalRows > 0 && count === totalRows;
        headerCheckbox.indeterminate = count > 0 && count < totalRows;
      }
    }

    function clearSelection() {
      selectedIds.clear();
      tableEl.querySelectorAll(".av2-row-checkbox").forEach(cb => cb.checked = false);
      if (headerCheckbox) {
        headerCheckbox.checked = false;
        headerCheckbox.indeterminate = false;
      }
      updateBulkBar();
    }

    if (headerCheckbox) {
      headerCheckbox.addEventListener("change", () => {
        const isChecked = headerCheckbox.checked;
        const rowCheckboxes = tbody?.querySelectorAll(".av2-row-checkbox") || [];
        selectedIds.clear();
        rowCheckboxes.forEach(cb => {
          cb.checked = isChecked;
          if (isChecked && cb.dataset.id) {
            selectedIds.add(cb.dataset.id);
          }
        });
        updateBulkBar();
      });
    }

    // Delegate row checkbox click
    tbody?.addEventListener("change", (e) => {
      if (e.target && e.target.classList.contains("av2-row-checkbox")) {
        const id = e.target.dataset.id;
        if (e.target.checked) {
          selectedIds.add(id);
        } else {
          selectedIds.delete(id);
        }
        updateBulkBar();
      }
    });

    // 3. Column Toggle Dropdown
    if (columnToggleBtnId) {
      const toggleBtn = document.getElementById(columnToggleBtnId);
      if (toggleBtn) {
        let dropdown = document.getElementById(columnToggleBtnId + "_dropdown");
        if (!dropdown) {
          dropdown = document.createElement("div");
          dropdown.id = columnToggleBtnId + "_dropdown";
          dropdown.className = "av2-bezel";
          dropdown.style.cssText = "position:absolute; z-index:50; display:none; min-width:180px; box-shadow:var(--av2-shadow-ambient-lg);";
          
          const core = document.createElement("div");
          core.className = "av2-bezel-core";
          core.style.padding = "12px";
          core.style.display = "flex";
          core.style.flexDirection = "column";
          core.style.gap = "8px";

          const headers = Array.from(thead?.querySelectorAll("tr th") || []);
          headers.forEach((th, idx) => {
            const txt = th.textContent.trim();
            if (!txt || th.classList.contains("has-checkbox")) return;

            const label = document.createElement("label");
            label.style.cssText = "display:flex; align-items:center; gap:8px; font-size:0.8rem; cursor:pointer; color:var(--av2-ink-950);";
            label.innerHTML = `
              <input type="checkbox" class="av2-checkbox" checked data-col-idx="${idx}">
              <span>${txt}</span>
            `;
            core.appendChild(label);

            label.querySelector("input").addEventListener("change", (ev) => {
              const colIdx = Number(ev.target.dataset.colIdx);
              const show = ev.target.checked;
              th.style.display = show ? "" : "none";
              tbody?.querySelectorAll("tr").forEach(row => {
                const cells = row.children;
                if (cells[colIdx]) cells[colIdx].style.display = show ? "" : "none";
              });
            });
          });

          dropdown.appendChild(core);
          toggleBtn.parentElement.style.position = "relative";
          toggleBtn.parentElement.appendChild(dropdown);

          toggleBtn.addEventListener("click", (e) => {
            e.stopPropagation();
            const isOpen = dropdown.style.display === "block";
            dropdown.style.display = isOpen ? "none" : "block";
            dropdown.style.top = (toggleBtn.offsetTop + toggleBtn.offsetHeight + 6) + "px";
            dropdown.style.right = "0";
          });

          document.addEventListener("click", () => {
            dropdown.style.display = "none";
          });
        }
      }
    }

    return {
      getSelectedIds: () => Array.from(selectedIds),
      clearSelection,
      wireRowCheckboxes: () => {
        // Re-inject checkboxes on newly rendered rows if missing
        tbody?.querySelectorAll("tr[data-id]").forEach(row => {
          if (!row.querySelector(".has-row-checkbox")) {
            const td = document.createElement("td");
            td.style.width = "40px";
            td.style.textAlign = "center";
            td.className = "has-row-checkbox";
            const id = row.dataset.id;
            td.innerHTML = `<input type="checkbox" class="av2-checkbox av2-row-checkbox" data-id="${id}" ${selectedIds.has(id) ? 'checked' : ''}>`;
            row.insertBefore(td, row.firstElementChild);
          }
        });
        updateBulkBar();
      }
    };
  }

  root.AdminTableTools = {
    setupTableEnhancements
  };
})(window);
