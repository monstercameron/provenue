// Small helps for readers with JavaScript: the switch between light and dark, the search fields and the filter of the diary. Every page can be read without them.
(() => {
  const root = document.documentElement;
  const key = "provenue-site-mode";
  // Reading or writing the memory of the browser can be forbidden.
  const remembered = () => { try { return localStorage.getItem(key); } catch { return null; } };
  const remember = (mode) => { try { localStorage.setItem(key, mode); } catch { /* the choice lasts for this page only */ } };
  const saved = remembered();
  if (saved === "light" || saved === "dark") root.dataset.theme = saved;

  const system = matchMedia("(prefers-color-scheme: dark)");
  const isDark = () => (root.dataset.theme ?? (system.matches ? "dark" : "light")) === "dark";

  function switchModes(button) {
    const name = () => { button.textContent = isDark() ? "Light" : "Dark"; button.setAttribute("aria-label", isDark() ? "Light colours" : "Dark colours"); };
    button.hidden = false;
    name();
    system.addEventListener("change", name);
    button.addEventListener("click", () => {
      root.dataset.theme = isDark() ? "light" : "dark";
      remember(root.dataset.theme);
      name();
    });
  }

  function search(box) {
    const list = document.getElementById(box.dataset.search);
    const input = box.querySelector("input");
    const count = box.querySelector(".count");
    const items = [...list.querySelectorAll("[data-item]")].map((node) => ({ node, text: node.textContent.toLowerCase() }));
    const groups = [...list.querySelectorAll("[data-group]")].map((node) => ({ node, items: [...node.querySelectorAll("[data-item]")] }));
    const show = () => {
      const words = input.value.toLowerCase().split(/\s+/).filter(Boolean);
      let shown = 0;
      for (const item of items) {
        const hit = words.every((word) => item.text.includes(word));
        item.node.hidden = !hit;
        if (hit) shown++;
      }
      for (const group of groups) group.node.hidden = group.items.every((node) => node.hidden);
      count.textContent = words.length === 0 ? "" : shown === 0 ? "Nothing contains these words. Try a shorter word." : `${shown} of ${items.length} shown`;
      const address = new URL(location.href);
      if (words.length) address.searchParams.set("q", input.value.trim()); else address.searchParams.delete("q");
      if (address.href !== location.href) history.replaceState(null, "", address);
    };
    box.hidden = false;
    input.value = new URLSearchParams(location.search).get("q") ?? "";
    if (input.value) show();
    input.addEventListener("input", show);
  }

  function filter(bar) {
    const list = document.getElementById(bar.dataset.filter);
    const buttons = [...bar.querySelectorAll("button")];
    bar.hidden = false;
    for (const button of buttons) {
      button.addEventListener("click", () => {
        for (const other of buttons) other.setAttribute("aria-pressed", String(other === button));
        for (const item of list.querySelectorAll("[data-item]")) item.hidden = button.dataset.kind !== "" && item.dataset.kind !== button.dataset.kind;
      });
    }
  }

  // A link to a diary entry opens it.
  function openTarget() {
    const target = location.hash && document.getElementById(decodeURIComponent(location.hash.slice(1)));
    if (!target) return;
    target.hidden = false;
    const details = target.querySelector(":scope > details") ?? target.closest("details");
    if (details) details.open = true;
    target.scrollIntoView();
  }

  addEventListener("DOMContentLoaded", () => {
    document.querySelectorAll("[data-mode]").forEach(switchModes);
    document.querySelectorAll("[data-search]").forEach(search);
    document.querySelectorAll("[data-filter]").forEach(filter);
    openTarget();
    addEventListener("hashchange", openTarget);
  });
})();
