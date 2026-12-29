const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const { test } = require("node:test");
const read = file => fs.readFileSync(path.join(__dirname, "..", file), "utf8");

test("layouts share a native disclosure without IE conditionals or plugin scripts", () => {
  const nav = read("_includes/nav.html");
  assert.match(nav, /<details>\s*<summary>Menu<\/summary>/);
  assert.match(nav, /site\.data\.navigation/);
  for (const layout of ["home", "page", "post", "post-list"]) {
    const html = read("_layouts/" + layout + ".html");
    assert.match(html, /include nav\.html/);
    assert.doesNotMatch(html, /<!--\[if|wow\.min\.js/);
  }
  const scripts = read("_includes/scripts.html") + read("_includes/head.html") + read("assets/js/scripts.js");
  assert.doesNotMatch(scripts, /jquery|modernizr|magnificPopup|fitVids|dlmenu|\$\(/i);
});
