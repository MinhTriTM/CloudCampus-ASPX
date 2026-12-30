/* ==========================================================================
   CloudCampus UI Engine v5 Ultra (Thuần JS, 0 phụ thuộc ngoài)
   - Cloud Console Sidebar tự động + Breadcrumb
   - Command Palette (Ctrl+K / Cmd+K) tìm tiếng Việt không dấu
   - Subtle Spotlight Hover, Mobile Drawer, Password Toggle, Copy 1 chạm
   - V5: Auto Floating Toast sau Postback, Instant Table Filter cho mọi bảng dài,
     Page Top Progress Bar, Scroll-to-Top, Preset Firewall/Coupon helpers
   ========================================================================== */
(function () {
  "use strict";

  function foldVi(str) {
    return (str || "")
      .toLowerCase()
      .normalize("NFD")
      .replace(/[\u0300-\u036f]/g, "")
      .replace(/đ/g, "d");
  }

  var ICONS = {
    sun: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M4.93 4.93l1.41 1.41M17.66 17.66l1.41 1.41M2 12h2M20 12h2M6.34 17.66l-1.41 1.41M19.07 4.93l-1.41 1.41"/></svg>',
    moon: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 3a6 6 0 0 0 9 9 9 9 0 1 1-9-9Z"/></svg>',
    eye: '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M2 12s3-7 10-7 10 7 10 7-3 7-10 7-10-7-10-7Z"/><circle cx="12" cy="12" r="3"/></svg>',
    eyeOff: '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M9.88 9.88a3 3 0 1 0 4.24 4.24"/><path d="M10.73 5.08A10.43 10.43 0 0 1 12 5c7 0 10 7 10 7a13.16 13.16 0 0 1-1.67 2.68"/><path d="M6.61 6.61A13.526 13.526 0 0 0 2 12s3 7 10 7a9.74 9.74 0 0 0 5.39-1.61"/><line x1="2" y1="2" x2="22" y2="22"/></svg>',
    check: '<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="20 6 9 17 4 12"/></svg>',
    alert: '<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4"><circle cx="12" cy="12" r="10"/><line x1="12" y1="8" x2="12" y2="12"/><line x1="12" y1="16" x2="12.01" y2="16"/></svg>',
    search: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><circle cx="11" cy="11" r="8"/><path d="m21 21-4.3-4.3"/></svg>',
    up: '<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"><polyline points="18 15 12 9 6 15"/></svg>'
  };

  function updateThemeButton() {
    var btn = document.getElementById("btnTheme");
    if (!btn) return;
    var isDark = document.documentElement.getAttribute("data-theme") === "dark";
    btn.innerHTML = (isDark ? ICONS.sun : ICONS.moon) + "<span>" + (isDark ? "Sáng" : "Tối") + "</span>";
    btn.setAttribute("aria-pressed", isDark ? "true" : "false");
  }

  window.ccToggleTheme = function () {
    var cur = document.documentElement.getAttribute("data-theme") === "dark" ? "dark" : "light";
    var next = cur === "dark" ? "light" : "dark";
    document.documentElement.setAttribute("data-theme", next);
    try { localStorage.setItem("cloudcampus-theme", next); } catch (e) { }
    updateThemeButton();
  };

  // Điền nhanh tài khoản Demo (Account/Login.aspx)
  window.ccFillDemo = function (email, pass) {
    var eInput = document.querySelector('input[id$="txtEmail"]');
    var pInput = document.querySelector('input[id$="txtPassword"]');
    if (eInput) { eInput.value = email; eInput.focus(); }
    if (pInput) { pInput.value = pass; }
    window.ccToast("Đã điền sẵn tài khoản demo " + email + " — bấm Đăng nhập ngay!", "ok");
  };

  // Điền nhanh preset Tường lửa (Customer/Firewall.aspx)
  window.ccFillFirewall = function (port, proto, action, sourceIp) {
    var p = document.querySelector('input[id$="txtPort"]');
    var pr = document.querySelector('select[id$="ddlProtocol"]');
    var ac = document.querySelector('select[id$="ddlAction"]');
    var ip = document.querySelector('input[id$="txtSourceIp"]');
    if (p) p.value = String(port);
    if (pr) pr.value = proto;
    if (ac) ac.value = action;
    if (ip) { ip.value = sourceIp; ip.focus(); }
    window.ccToast("Đã điền mẫu quy tắc cổng " + port + " (" + proto + " · " + sourceIp + ")", "ok");
  };

  // Điền nhanh mã giảm giá vào tất cả thẻ gói (Customer/Plans.aspx)
  window.ccApplyCouponAll = function (code) {
    var inputs = document.querySelectorAll('input[id*="txtCoupon"]');
    inputs.forEach(function (inp) { inp.value = code; });
    window.ccToast("Đã điền mã " + code + " vào tất cả gói dịch vụ!", "ok");
  };

  // Sao chép văn bản bất kỳ + hiện Toast phản hồi
  window.ccCopyText = function (text, label) {
    var val = (text || "").trim();
    if (!val) return;
    if (navigator.clipboard && navigator.clipboard.writeText) {
      navigator.clipboard.writeText(val).then(function () {
        window.ccToast("Đã sao chép " + (label || "nội dung") + " vào clipboard.", "ok");
      });
    }
  };

  // Hệ thống Toast nổi góc phải dưới
  window.ccToast = function (message, kind) {
    if (!message) return;
    var stack = document.getElementById("ccToastStack");
    if (!stack) {
      stack = document.createElement("div");
      stack.id = "ccToastStack";
      stack.className = "cc-toast-stack";
      stack.setAttribute("aria-live", "polite");
      document.body.appendChild(stack);
    }
    var item = document.createElement("div");
    item.className = "cc-toast " + (kind === "err" ? "err" : "ok");
    item.innerHTML =
      '<span class="cc-toast-ico">' + (kind === "err" ? ICONS.alert : ICONS.check) + '</span>' +
      '<span></span>' +
      '<button type="button" class="cc-toast-close" aria-label="Đóng">×</button>';
    item.querySelector("span:nth-child(2)").textContent = message;
    item.querySelector(".cc-toast-close").addEventListener("click", function () { item.remove(); });
    stack.appendChild(item);
    setTimeout(function () {
      item.style.opacity = "0";
      item.style.transition = "opacity 200ms ease";
      setTimeout(function () { item.remove(); }, 220);
    }, 4500);
  };

  function initServerMessageToasts() {
    document.querySelectorAll("main .msg-ok, main .msg-error").forEach(function (el) {
      var txt = (el.textContent || "").trim();
      if (!txt || el.offsetParent === null) return;
      var kind = el.classList.contains("msg-error") ? "err" : "ok";
      window.ccToast(txt, kind);
    });
  }

  function initWorkspaceShell() {
    var path = (window.location.pathname || "/").toLowerCase();
    var sidebar = document.getElementById("workspaceSidebar");
    var hasRoleLinks = sidebar && sidebar.querySelectorAll("a[data-role-link='1']").length > 0;

    if (hasRoleLinks) {
      document.body.classList.add("has-role");
      var firstRoleLink = sidebar.querySelector("a[data-role-link='1']");
      var jumpBtn = document.getElementById("btnConsoleJump");
      if (jumpBtn && firstRoleLink) {
        jumpBtn.setAttribute("href", firstRoleLink.getAttribute("href"));
      }
    }

    var isConsoleRoute = path.indexOf("/customer/") === 0 ||
                         path.indexOf("/admin/") === 0 ||
                         path.indexOf("/tech/") === 0;
    if (isConsoleRoute && hasRoleLinks) {
      document.body.classList.add("is-console");
    }

    var allNavLinks = document.querySelectorAll("header.top nav.top-nav a, #workspaceSidebar a");
    var activeLabel = "";
    allNavLinks.forEach(function (a) {
      var href = (a.getAttribute("href") || "").split("#")[0].toLowerCase();
      if (!href) return;
      var matched = path === href || (path === "/" && href === "/default.aspx");
      if (matched) {
        a.classList.add("nav-active");
        if (!activeLabel) activeLabel = (a.textContent || "").trim();
      }
    });

    if (isConsoleRoute) {
      var mainEl = document.querySelector("main.app-main");
      if (mainEl && !mainEl.querySelector(".cc-breadcrumb")) {
        var area = path.indexOf("/admin/") === 0 ? "Quản trị"
                 : path.indexOf("/tech/") === 0 ? "Kỹ thuật"
                 : "Khách hàng";
        var bc = document.createElement("div");
        bc.className = "cc-breadcrumb";
        bc.innerHTML = '<a href="/Default.aspx">CloudCampus</a><span class="sep">/</span>' +
          '<span>' + area + '</span>' +
          (activeLabel ? '<span class="sep">/</span><span class="cur">' + activeLabel + '</span>' : '');
        mainEl.insertBefore(bc, mainEl.firstChild);
      }
    }

    var userLabel = document.querySelector('[id$="lblUser"]');
    var avatar = document.getElementById("userAvatar");
    var chip = document.getElementById("userChip");
    if (userLabel && chip) {
      var raw = (userLabel.textContent || "").replace(/\s*·\s*$/, "").trim();
      if (raw) {
        userLabel.textContent = raw;
        if (avatar) avatar.textContent = raw.charAt(0).toUpperCase();
      } else {
        chip.style.display = "none";
      }
    }
  }

  function initDrawer() {
    var btn = document.getElementById("btnMobileMenu");
    var sidebar = document.getElementById("workspaceSidebar");
    var backdrop = document.getElementById("drawerBackdrop");
    if (!btn || !sidebar || !backdrop) return;

    function toggle(open) {
      sidebar.classList.toggle("drawer-open", open);
      backdrop.classList.toggle("open", open);
      btn.setAttribute("aria-expanded", open ? "true" : "false");
    }
    btn.addEventListener("click", function () {
      toggle(!sidebar.classList.contains("drawer-open"));
    });
    backdrop.addEventListener("click", function () { toggle(false); });
    document.addEventListener("keydown", function (e) {
      if (e.key === "Escape") toggle(false);
    });
  }

  function initCommandPalette() {
    var backdrop = document.getElementById("cmdBackdrop");
    var input = document.getElementById("cmdInput");
    var list = document.getElementById("cmdList");
    var trigger = document.getElementById("btnCmdOpen");
    if (!backdrop || !input || !list) return;

    var items = [];
    var seen = {};
    document.querySelectorAll("header.top nav.top-nav a, #workspaceSidebar a").forEach(function (a) {
      var href = a.getAttribute("href");
      var text = (a.textContent || "").trim();
      if (!href || !text || seen[href]) return;
      seen[href] = true;
      var group = a.getAttribute("data-group") || "Điều hướng";
      items.push({ label: text, href: href, group: group, search: foldVi(text + " " + group + " " + href) });
    });
    items.push({
      label: "Chuyển giao diện Sáng / Tối",
      action: function () { window.ccToggleTheme(); },
      group: "Hệ thống",
      search: "chuyen giao dien sang toi dark light theme"
    });

    var filtered = items.slice();
    var activeIdx = 0;

    function render() {
      list.innerHTML = "";
      if (!filtered.length) {
        list.innerHTML = '<div class="empty-note" style="padding:18px">Không tìm thấy trang phù hợp.</div>';
        return;
      }
      filtered.forEach(function (item, idx) {
        var btn = document.createElement("button");
        btn.type = "button";
        btn.className = "cmd-item" + (idx === activeIdx ? " active" : "");
        btn.innerHTML = '<span>' + item.label + '</span><span class="cmd-item-sub">' + item.group + '</span>';
        btn.addEventListener("click", function () { execute(item); });
        list.appendChild(btn);
      });
    }

    function execute(item) {
      close();
      if (item.action) item.action();
      else if (item.href) window.location.href = item.href;
    }

    function open() {
      backdrop.classList.add("open");
      input.value = "";
      filtered = items.slice();
      activeIdx = 0;
      render();
      setTimeout(function () { input.focus(); }, 20);
    }

    function close() { backdrop.classList.remove("open"); }

    if (trigger) trigger.addEventListener("click", open);
    backdrop.addEventListener("click", function (e) { if (e.target === backdrop) close(); });

    input.addEventListener("input", function () {
      var q = foldVi(input.value.trim());
      filtered = q ? items.filter(function (it) { return it.search.indexOf(q) !== -1; }) : items.slice();
      activeIdx = 0;
      render();
    });

    input.addEventListener("keydown", function (e) {
      if (e.key === "ArrowDown") {
        e.preventDefault();
        activeIdx = (activeIdx + 1) % Math.max(1, filtered.length);
        render();
      } else if (e.key === "ArrowUp") {
        e.preventDefault();
        activeIdx = (activeIdx - 1 + filtered.length) % Math.max(1, filtered.length);
        render();
      } else if (e.key === "Enter" && filtered[activeIdx]) {
        e.preventDefault();
        execute(filtered[activeIdx]);
      } else if (e.key === "Escape") {
        close();
      }
    });

    document.addEventListener("keydown", function (e) {
      if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === "k") {
        e.preventDefault();
        if (backdrop.classList.contains("open")) close();
        else open();
      } else if (e.key === "Escape" && backdrop.classList.contains("open")) {
        close();
      }
    });
  }

  // Tự động gắn thanh lọc nhanh tức thì cho mọi bảng dữ liệu dài (>= 4 dòng)
  function initTableInstantFilters() {
    document.querySelectorAll(".table-wrap").forEach(function (wrap) {
      if (wrap.querySelector(".cc-table-tools")) return;
      var table = wrap.querySelector("table.data");
      if (!table) return;
      var allRows = Array.prototype.slice.call(table.querySelectorAll("tr"));
      var dataRows = allRows.filter(function (tr) { return tr.querySelectorAll("td").length > 1; });
      if (dataRows.length < 4) return;

      var tools = document.createElement("div");
      tools.className = "cc-table-tools";
      tools.innerHTML =
        '<div class="cc-table-search">' + ICONS.search +
        '<input type="text" placeholder="Lọc nhanh trong bảng..." aria-label="Lọc nhanh trong bảng" /></div>' +
        '<span class="cc-table-count">' + dataRows.length + ' dòng</span>';
      wrap.insertBefore(tools, table);

      var inp = tools.querySelector("input");
      var counter = tools.querySelector(".cc-table-count");
      inp.addEventListener("input", function () {
        var q = foldVi(inp.value.trim());
        var shown = 0;
        dataRows.forEach(function (tr) {
          var ok = !q || foldVi(tr.textContent).indexOf(q) !== -1;
          tr.style.display = ok ? "" : "none";
          if (ok) shown++;
        });
        counter.textContent = shown + " / " + dataRows.length + " dòng";
      });
    });
  }

  function initSpotlight() {
    if (!window.matchMedia || !window.matchMedia("(hover: hover)").matches) return;
    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return;
    document.querySelectorAll(".card, .bento-tile").forEach(function (el) {
      var raf = 0;
      el.addEventListener("pointermove", function (e) {
        if (raf) return;
        raf = window.requestAnimationFrame(function () {
          var rect = el.getBoundingClientRect();
          el.style.setProperty("--mx", (e.clientX - rect.left) + "px");
          el.style.setProperty("--my", (e.clientY - rect.top) + "px");
          raf = 0;
        });
      }, { passive: true });
    });
  }

  function initPasswordToggles() {
    document.querySelectorAll('input[type="password"]').forEach(function (inp) {
      if (inp.parentElement && inp.parentElement.classList.contains("pw-wrap")) return;
      var wrap = document.createElement("div");
      wrap.className = "pw-wrap";
      inp.parentNode.insertBefore(wrap, inp);
      wrap.appendChild(inp);

      var btn = document.createElement("button");
      btn.type = "button";
      btn.className = "pw-toggle";
      btn.setAttribute("aria-label", "Hiện hoặc ẩn mật khẩu");
      btn.innerHTML = ICONS.eye;
      btn.addEventListener("click", function () {
        var show = inp.type === "password";
        inp.type = show ? "text" : "password";
        btn.innerHTML = show ? ICONS.eyeOff : ICONS.eye;
      });
      wrap.appendChild(btn);
    });
  }

  function initCopyButtons() {
    document.querySelectorAll(".console-box").forEach(function (box) {
      if (box.querySelector(".copy-btn")) return;
      var btn = document.createElement("button");
      btn.type = "button";
      btn.className = "copy-btn";
      btn.textContent = "Sao chép";
      btn.addEventListener("click", function () {
        var text = box.innerText.replace(/Sao chép|Đã chép/g, "").trim();
        window.ccCopyText(text, "lệnh console");
        btn.textContent = "Đã chép";
        setTimeout(function () { btn.textContent = "Sao chép"; }, 1600);
      });
      box.appendChild(btn);
    });
  }

  function initProgressAndScrollTop() {
    var bar = document.createElement("div");
    bar.className = "cc-progress";
    document.body.appendChild(bar);

    document.addEventListener("click", function (e) {
      var a = e.target && e.target.closest ? e.target.closest("a[href]") : null;
      if (!a) return;
      var href = a.getAttribute("href") || "";
      if (href.indexOf("#") === 0 || href.indexOf("javascript:") === 0 || a.target === "_blank") return;
      bar.style.opacity = "1";
      bar.style.width = "72%";
    });

    var topBtn = document.createElement("button");
    topBtn.type = "button";
    topBtn.className = "cc-top-btn";
    topBtn.setAttribute("aria-label", "Lên đầu trang");
    topBtn.innerHTML = ICONS.up;
    topBtn.addEventListener("click", function () {
      window.scrollTo({ top: 0, behavior: "smooth" });
    });
    document.body.appendChild(topBtn);

    window.addEventListener("scroll", function () {
      topBtn.classList.toggle("show", window.scrollY > 360);
    }, { passive: true });
  }

  function boot() {
    updateThemeButton();
    initWorkspaceShell();
    initDrawer();
    initCommandPalette();
    initTableInstantFilters();
    initSpotlight();
    initPasswordToggles();
    initCopyButtons();
    initServerMessageToasts();
    initProgressAndScrollTop();
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", boot);
  } else {
    boot();
  }
})();
