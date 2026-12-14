// Theme & Mobile Menu management script
(function () {
  const savedTheme = localStorage.getItem("theme") || "dark";
  document.documentElement.setAttribute("data-theme", savedTheme);

  window.toggleTheme = function () {
    const currentTheme = document.documentElement.getAttribute("data-theme") || "dark";
    const newTheme = currentTheme === "light" ? "dark" : "light";
    document.documentElement.setAttribute("data-theme", newTheme);
    localStorage.setItem("theme", newTheme);

    if (window.themeChangeListeners) {
      window.themeChangeListeners.forEach(listener => {
        try { listener(newTheme); } catch (e) { console.error(e); }
      });
    }
  };

  // Mobile Menu Helpers
  window.toggleMnav = function () {
    const mnav = document.getElementById("mnav");
    const hbg = document.getElementById("hbg");
    if (mnav && hbg) {
      const isOpen = mnav.classList.toggle("open");
      hbg.classList.toggle("active", isOpen);
      hbg.setAttribute("aria-expanded", String(isOpen));
      document.body.classList.toggle("mnav-open", isOpen);
    }
  };

  window.closeMnav = function () {
    const mnav = document.getElementById("mnav");
    const hbg = document.getElementById("hbg");
    if (mnav && hbg) {
      mnav.classList.remove("open");
      hbg.classList.remove("active");
      hbg.setAttribute("aria-expanded", "false");
      document.body.classList.remove("mnav-open");
    }
  };

  function resolveBasePath() {
    if (typeof window.contextPath === "string") {
      return window.contextPath === "/" ? "" : window.contextPath.replace(/\/+$/, "");
    }
    const themeScript = document.querySelector('script[src*="js/theme.js"]');
    if (themeScript) {
      try {
        const scriptUrl = new URL(themeScript.getAttribute("src"), window.location.href);
        return scriptUrl.pathname.replace(/\/js\/theme\.js.*$/, "");
      } catch (e) { /* ignore malformed URL */ }
    }
    const logoLink = document.querySelector("#hdr a.logo");
    if (logoLink) {
      try {
        const logoUrl = new URL(logoLink.getAttribute("href"), window.location.href);
        return logoUrl.pathname.replace(/\/(index|admin\/dashboard)\.jsp.*$/, "");
      } catch (e) { /* ignore malformed URL */ }
    }
    return "";
  }

  function ensureHamburger(header) {
    let hbg = document.getElementById("hbg");
    if (!hbg) {
      hbg = document.createElement("button");
      hbg.className = "hamburger";
      hbg.id = "hbg";
      hbg.type = "button";
      hbg.setAttribute("aria-label", "Toggle Navigation Menu");
      hbg.innerHTML = "<span></span><span></span><span></span>";
      const actions = header.querySelector(".hactions");
      if (actions) {
        actions.appendChild(hbg);
      } else {
        header.appendChild(hbg);
      }
    }
    hbg.setAttribute("aria-expanded", "false");
    if (!hbg.getAttribute("onclick")) {
      hbg.addEventListener("click", () => window.toggleMnav());
    }
    return hbg;
  }

  function normalizePathname(href) {
    try {
      return new URL(href, window.location.href).pathname.replace(/\/+$/, "");
    } catch (e) {
      return href;
    }
  }

  function appendDrawerLink(mnav, seenHrefs, href, label, isActive, extraClass) {
    if (!href || !label) return;
    let normalizedHref = href;
    let targetPath = "";
    try {
      const parsed = new URL(href, window.location.href);
      normalizedHref = parsed.href;
      targetPath = parsed.pathname.replace(/\/+$/, "");
    } catch (e) { /* keep raw href */ }
    if (seenHrefs.has(normalizedHref)) return;
    seenHrefs.add(normalizedHref);

    const currentPath = window.location.pathname.replace(/\/+$/, "");
    const pathMatches = targetPath && currentPath === targetPath;

    const a = document.createElement("a");
    a.href = href;
    a.textContent = label;
    if (isActive || pathMatches) a.classList.add("active");
    if (extraClass) a.classList.add(extraClass);
    a.addEventListener("click", window.closeMnav);
    mnav.appendChild(a);
  }

  function ensureMobileDrawer(header) {
    if (document.getElementById("mnav")) return;

    const mnav = document.createElement("div");
    mnav.className = "mnav";
    mnav.id = "mnav";

    const greeting = header.querySelector(".auth-header-container .user-greeting");
    if (greeting && greeting.textContent.trim()) {
      const greetEl = document.createElement("div");
      greetEl.className = "mnav-greeting";
      greetEl.textContent = greeting.textContent.trim();
      mnav.appendChild(greetEl);
    }

    const seenHrefs = new Set();
    const navLinks = header.querySelectorAll("nav a[href]");
    navLinks.forEach(link => {
      appendDrawerLink(
        mnav,
        seenHrefs,
        link.getAttribute("href"),
        link.textContent.trim(),
        link.classList.contains("active"),
        ""
      );
    });

    if (navLinks.length === 0) {
      const ctx = resolveBasePath();
      [
        ["/index.jsp", "Home"],
        ["/restaurants.jsp", "Restaurants"],
        ["/menu.jsp", "Menu"],
        ["/cart.jsp", "Cart"],
        ["/orders.jsp", "Orders"]
      ].forEach(([path, text]) => {
        appendDrawerLink(mnav, seenHrefs, ctx + path, text, false, "");
      });
    }

    const authLinks = header.querySelectorAll(".auth-header-container a[href]");
    if (authLinks.length > 0) {
      const divider = document.createElement("div");
      divider.className = "mnav-divider";
      mnav.appendChild(divider);

      authLinks.forEach(link => {
        const isLogout = link.classList.contains("auth-btn-logout") || /logout/i.test(link.getAttribute("href") || "");
        appendDrawerLink(
          mnav,
          seenHrefs,
          link.getAttribute("href"),
          link.textContent.trim(),
          link.classList.contains("active"),
          isLogout ? "mnav-auth mnav-logout" : "mnav-auth"
        );
      });
    }

    header.parentNode.insertBefore(mnav, header.nextSibling);
  }

  function createIconSvg(kind) {
    const icons = {
      home: '<path d="M3 9.5L12 3l9 6.5V20a1 1 0 0 1-1 1h-5v-6H9v6H4a1 1 0 0 1-1-1V9.5z"/>',
      restaurants: '<path d="M3 7h18M5 7l1 12a1 1 0 0 0 1 1h10a1 1 0 0 0 1-1l1-12M9 7V5a3 3 0 0 1 6 0v2"/>',
      menu: '<path d="M4 6h16M4 12h16M4 18h10"/><circle cx="18" cy="18" r="2"/>',
      cart: '<circle cx="9" cy="20" r="1.5"/><circle cx="18" cy="20" r="1.5"/><path d="M2 3h3l2.2 11.2a1 1 0 0 0 1 .8h9.6a1 1 0 0 0 1-.8L21 7H6"/>',
      account: '<circle cx="12" cy="8" r="4"/><path d="M4 20c1.6-3.8 5-5.5 8-5.5s6.4 1.7 8 5.5"/>',
      login: '<path d="M15 3h4a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-4"/><polyline points="10 17 15 12 10 7"/><line x1="15" y1="12" x2="3" y2="12"/>',
      dashboard: '<rect x="3" y="3" width="7" height="7" rx="1.5"/><rect x="14" y="3" width="7" height="7" rx="1.5"/><rect x="3" y="14" width="7" height="7" rx="1.5"/><rect x="14" y="14" width="7" height="7" rx="1.5"/>',
      orders: '<path d="M9 5H7a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V7a2 2 0 0 0-2-2h-2"/><rect x="9" y="3" width="6" height="4" rx="1"/><path d="M9 12h6M9 16h4"/>',
      more: '<line x1="4" y1="6" x2="20" y2="6"/><line x1="4" y1="12" x2="20" y2="12"/><line x1="4" y1="18" x2="20" y2="18"/>',
      delivery: '<circle cx="6" cy="17" r="3"/><circle cx="18" cy="17" r="3"/><path d="M9 17h6l2-7h-4l-2-4H7v5h6"/>'
    };
    return '<svg class="mbn-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round">' +
      (icons[kind] || icons.home) +
      '</svg>';
  }

  function syncBottomCartBadge() {
    const topBadge = document.getElementById("cbadge");
    const bottomBadge = document.getElementById("mobile-bottom-cbadge");
    if (!topBadge || !bottomBadge) return;
    const countText = (topBadge.textContent || "0").trim();
    const numeric = parseInt(countText, 10);
    bottomBadge.textContent = isNaN(numeric) ? countText : String(numeric);
    bottomBadge.style.display = (!isNaN(numeric) && numeric <= 0) ? "none" : "inline-flex";
  }

  function ensureMobileBottomBar(header) {
    if (document.getElementById("mobile-bottom-nav")) return;

    const ctx = resolveBasePath();
    const path = window.location.pathname.toLowerCase();
    const isAdminPage = header.classList.contains("admin-hdr") || path.indexOf("/admin/") !== -1;
    const isDeliveryPage = path.indexOf("/delivery/") !== -1;

    const authContainer = header.querySelector(".auth-header-container");
    const isLoggedIn = !!(authContainer && authContainer.querySelector('a[href*="logout"], a[href*="profile.jsp"]'));

    let items = [];
    if (isAdminPage) {
      const morePages = ["users.jsp", "payments.jsp", "reports.jsp", "loginhistory.jsp", "coupons.jsp", "reviews.jsp", "addcoupon.jsp", "adduser.jsp", "edituser.jsp", "orderdetails.jsp"];
      const isMoreActive = morePages.some(p => path.endsWith("/" + p));
      items = [
        { label: "Dash", href: ctx + "/admin/dashboard.jsp", icon: "dashboard", active: path.endsWith("/admin/dashboard.jsp") },
        { label: "Restos", href: ctx + "/admin/restaurants.jsp", icon: "restaurants", active: path.indexOf("restaurant") !== -1 },
        { label: "Menus", href: ctx + "/admin/menus.jsp", icon: "menu", active: path.indexOf("menu") !== -1 },
        { label: "Orders", href: ctx + "/admin/orders.jsp", icon: "orders", active: path.endsWith("/admin/orders.jsp") },
        { label: "More", action: "toggleMnav", icon: "more", active: isMoreActive }
      ];
    } else if (isDeliveryPage) {
      items = [
        { label: "Home", href: ctx + "/index.jsp", icon: "home", active: false },
        { label: "Delivery", href: ctx + "/delivery/dashboard.jsp", icon: "delivery", active: true },
        { label: "Orders", href: ctx + "/orders.jsp", icon: "orders", active: false },
        { label: "Profile", href: ctx + "/profile.jsp", icon: "account", active: false },
        { label: "Menu", action: "toggleMnav", icon: "more", active: false }
      ];
    } else {
      const isHome = path === "" || path === "/" || path.endsWith("/index.jsp") || path.endsWith("/home.jsp") || path === normalizePathname(ctx + "/");
      const isRestos = path.endsWith("/restaurants.jsp");
      const isMenu = path.endsWith("/menu.jsp") || path.endsWith("/restaurantdetails.jsp");
      const isCart = path.endsWith("/cart.jsp") || path.endsWith("/checkout.jsp") || path.endsWith("/payment.jsp");
      const isAccount = path.endsWith("/login.jsp") || path.endsWith("/register.jsp") || path.endsWith("/forgotpassword.jsp") ||
        path.endsWith("/resetpassword.jsp") || path.endsWith("/verifyotp.jsp") || path.endsWith("/profile.jsp") ||
        path.endsWith("/editprofile.jsp") || path.endsWith("/addresses.jsp") || path.endsWith("/addaddress.jsp") ||
        path.endsWith("/orders.jsp") || path.endsWith("/orderdetails.jsp") || path.endsWith("/ordersuccess.jsp");

      items = [
        { label: "Home", href: ctx + "/index.jsp", icon: "home", active: isHome },
        { label: "Restos", href: ctx + "/restaurants.jsp", icon: "restaurants", active: isRestos },
        { label: "Menu", href: ctx + "/menu.jsp", icon: "menu", active: isMenu },
        { label: "Cart", href: ctx + "/cart.jsp", icon: "cart", active: isCart, badgeId: "mobile-bottom-cbadge" },
        isLoggedIn
          ? { label: "Profile", href: ctx + "/profile.jsp", icon: "account", active: isAccount }
          : { label: "Sign In", href: ctx + "/login.jsp", icon: "login", active: isAccount }
      ];
    }

    const bar = document.createElement("nav");
    bar.className = "mobile-bottom-nav";
    bar.id = "mobile-bottom-nav";
    bar.setAttribute("aria-label", "Mobile Navigation");

    items.forEach(item => {
      const el = document.createElement(item.action ? "button" : "a");
      el.className = "mbn-item" + (item.active ? " active" : "");
      if (item.action) {
        el.type = "button";
        el.addEventListener("click", () => window.toggleMnav());
      } else {
        el.href = item.href;
      }

      const badgeHtml = item.badgeId
        ? '<span class="mbn-badge" id="' + item.badgeId + '">0</span>'
        : "";
      el.innerHTML =
        '<span class="mbn-icon-wrap">' + createIconSvg(item.icon) + badgeHtml + '</span>' +
        '<span class="mbn-label">' + item.label + '</span>';

      bar.appendChild(el);
    });

    document.body.appendChild(bar);
    document.body.classList.add("has-mobile-bar");

    syncBottomCartBadge();
    const topBadge = document.getElementById("cbadge");
    if (topBadge && typeof MutationObserver === "function") {
      const observer = new MutationObserver(syncBottomCartBadge);
      observer.observe(topBadge, { childList: true, characterData: true, subtree: true });
    }
  }

  function ensureFavicon() {
    const ctx = resolveBasePath();
    const pngHref = ctx + "/images/favicon.png?v=20261214f";
    const icoHref = ctx + "/favicon.ico?v=20261214f";
    let iconLink = document.querySelector('link[rel="icon"]');
    if (!iconLink) {
      iconLink = document.createElement("link");
      iconLink.rel = "icon";
      iconLink.type = "image/png";
      document.head.appendChild(iconLink);
    }
    iconLink.href = pngHref;

    let shortcutLink = document.querySelector('link[rel="shortcut icon"]');
    if (!shortcutLink) {
      shortcutLink = document.createElement("link");
      shortcutLink.rel = "shortcut icon";
      document.head.appendChild(shortcutLink);
    }
    shortcutLink.href = icoHref;
  }

  window.addEventListener("DOMContentLoaded", () => {
    ensureFavicon();
    if (!document.getElementById("promo-banner")) {
      document.body.classList.add("no-banner");
    }

    if (!document.getElementById("theme-toggle")) {
      const toggleHTML = `
        <button class="theme-btn" id="theme-toggle" onclick="toggleTheme()" aria-label="Toggle Light/Dark Theme" style="position: relative; overflow: hidden; background: none; border: 1px solid var(--border); color: var(--text); width: 40px; height: 40px; border-radius: 50%; cursor: pointer; display: flex; align-items: center; justify-content: center; transition: all 0.3s;">
          <svg class="theme-icon sun" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" style="width: 18px; height: 18px; position: absolute; transition: transform 0.4s ease, opacity 0.4s ease;">
            <circle cx="12" cy="12" r="5"></circle>
            <line x1="12" y1="1" x2="12" y2="3"></line>
            <line x1="12" y1="21" x2="12" y2="23"></line>
            <line x1="4.22" y1="4.22" x2="5.64" y2="5.64"></line>
            <line x1="18.36" y1="18.36" x2="19.78" y2="19.78"></line>
            <line x1="1" y1="12" x2="3" y2="12"></line>
            <line x1="21" y1="12" x2="23" y2="12"></line>
            <line x1="4.22" y1="19.78" x2="5.64" y2="18.36"></line>
            <line x1="18.36" y1="5.64" x2="19.78" y2="4.22"></line>
          </svg>
          <svg class="theme-icon moon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" style="width: 18px; height: 18px; position: absolute; transition: transform 0.4s ease, opacity 0.4s ease;">
            <path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z"></path>
          </svg>
        </button>
      `;

      let container = document.querySelector("#hdr .hactions") || document.querySelector(".auth-header-container");
      if (container) {
        const tempDiv = document.createElement("div");
        tempDiv.innerHTML = toggleHTML.trim();
        const btn = tempDiv.firstChild;
        container.insertBefore(btn, container.firstChild);
      } else {
        const floatDiv = document.createElement("div");
        floatDiv.style.position = "fixed";
        floatDiv.style.top = "20px";
        floatDiv.style.right = "20px";
        floatDiv.style.zIndex = "9999";
        floatDiv.innerHTML = toggleHTML.trim();
        document.body.appendChild(floatDiv);
      }
    }

    const header = document.getElementById("hdr");
    if (header) {
      ensureHamburger(header);
      ensureMobileDrawer(header);
      ensureMobileBottomBar(header);
    }

    document.addEventListener("keydown", (e) => {
      if (e.key === "Escape") {
        window.closeMnav();
      }
    });

    window.addEventListener("resize", () => {
      if (window.innerWidth > 960) {
        window.closeMnav();
      }
    });
  });
})();
