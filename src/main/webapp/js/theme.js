// Theme & Mobile Menu management script
(function () {
  const savedTheme = localStorage.getItem("theme") || "dark";
  document.documentElement.setAttribute("data-theme", savedTheme);

  window.toggleTheme = function () {
    const currentTheme = document.documentElement.getAttribute("data-theme") || "dark";
    const newTheme = currentTheme === "light" ? "dark" : "light";
    document.documentElement.setAttribute("data-theme", newTheme);
    localStorage.setItem("theme", newTheme);

    // Call any callbacks registered by other scripts (like Three.js in main.js)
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
    }
  };

  window.closeMnav = function () {
    const mnav = document.getElementById("mnav");
    const hbg = document.getElementById("hbg");
    if (mnav && hbg) {
      mnav.classList.remove("open");
      hbg.classList.remove("active");
      hbg.setAttribute("aria-expanded", "false");
    }
  };

  function resolveBasePath() {
    if (typeof window.contextPath === "string") {
      return window.contextPath;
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
        return logoUrl.pathname.replace(/\/index\.jsp.*$/, "");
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

  function appendDrawerLink(mnav, seenHrefs, href, label, isActive, extraClass) {
    if (!href || !label) return;
    let normalizedHref = href;
    try {
      normalizedHref = new URL(href, window.location.href).href;
    } catch (e) { /* keep raw href */ }
    if (seenHrefs.has(normalizedHref)) return;
    seenHrefs.add(normalizedHref);

    const a = document.createElement("a");
    a.href = href;
    a.textContent = label;
    if (isActive) a.classList.add("active");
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
        appendDrawerLink(
          mnav,
          seenHrefs,
          link.getAttribute("href"),
          link.textContent.trim(),
          link.classList.contains("active"),
          "mnav-auth"
        );
      });
    }

    header.parentNode.insertBefore(mnav, header.nextSibling);
  }

  // Insert theme toggle button and mobile menu dynamically once DOM is loaded
  window.addEventListener("DOMContentLoaded", () => {
    // 0. Ensure header aligns to top: 0 when no promo banner exists
    if (!document.getElementById("promo-banner")) {
      document.body.classList.add("no-banner");
    }

    // 1. Insert Theme Toggle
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

    // 2. Ensure Mobile Hamburger Button and Menu Drawer exist and include all links
    const header = document.getElementById("hdr");
    if (header) {
      ensureHamburger(header);
      ensureMobileDrawer(header);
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
