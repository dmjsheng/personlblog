/* 极简交互：主题切换 + 经验库筛选。不依赖任何框架或构建步骤。 */
(function () {
  "use strict";

  var root = document.documentElement;
  var STORAGE_KEY = "dmj-theme";

  /* ---------- 主题 ---------- */
  function applyTheme(theme) {
    root.setAttribute("data-theme", theme);
    var btn = document.getElementById("themeToggle");
    if (btn) {
      btn.setAttribute("aria-pressed", theme === "light" ? "true" : "false");
      btn.title = theme === "light" ? "切到暗色" : "切到亮色";
    }
  }

  /* 主题已由 <head> 里的内联脚本在首帧前决定，这里只负责同步按钮状态 */
  applyTheme(root.getAttribute("data-theme") === "light" ? "light" : "dark");

  var toggle = document.getElementById("themeToggle");
  if (toggle) {
    toggle.addEventListener("click", function () {
      var next = root.getAttribute("data-theme") === "light" ? "dark" : "light";
      applyTheme(next);
      try {
        localStorage.setItem(STORAGE_KEY, next);
      } catch (e) {
        /* 无痕模式下静默失败 */
      }
    });
  }

  /* ---------- 经验库筛选 ---------- */
  var filterBar = document.querySelector(".filters");
  if (filterBar) {
    var items = Array.prototype.slice.call(document.querySelectorAll("[data-tags]"));
    filterBar.addEventListener("click", function (event) {
      var btn = event.target.closest("button[data-filter]");
      if (!btn) return;
      var filter = btn.getAttribute("data-filter");

      filterBar.querySelectorAll("button").forEach(function (b) {
        b.classList.toggle("is-active", b === btn);
      });

      items.forEach(function (item) {
        var tags = (item.getAttribute("data-tags") || "").split(/\s+/);
        var show = filter === "all" || tags.indexOf(filter) !== -1;
        item.hidden = !show;
      });

      var empty = document.querySelector(".list-empty");
      if (empty) {
        var visible = items.filter(function (i) {
          return !i.hidden;
        }).length;
        empty.hidden = visible !== 0;
      }
    });
  }
})();
