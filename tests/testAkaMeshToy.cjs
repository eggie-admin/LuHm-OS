const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");
const vm = require("node:vm");

const root = path.join(__dirname, "../tools/aka-mesh-toy");
const manifest = JSON.parse(fs.readFileSync(path.join(root, "plates.json"), "utf8"));
const source = fs.readFileSync(path.join(root, "app.js"), "utf8");
const context = vm.createContext({});
vm.runInContext(source.split('$("xSlider").addEventListener')[0], context);

test("all three lanes have an explicit 8 by 8 cell map", () => {
  assert.equal(context.validManifest(manifest), true);
  for (const rows of Object.values(manifest.lanes)) {
    assert.equal(rows.length, 8);
    for (const row of rows) {
      assert.equal(row.length, 8);
      for (const cell of row) {
        if (cell !== "OPEN") assert.ok(fs.existsSync(path.join(root, cell)), cell);
      }
    }
  }
});

test("manifest accepts local plate paths but rejects invalid cells and shapes", () => {
  const copy = () => structuredClone(manifest);
  const present = copy();
  present.lanes.mid[1][2] = "plates/mid-z2-x090.png";
  assert.equal(context.validManifest(present), true);
  for (const value of ["../private.png", "/private.png", "https://example.com/a.png",
    "plates/../../private.png", "plates/a.svg", "", null]) {
    const invalid = copy();
    invalid.lanes.close[0][0] = value;
    assert.equal(context.validManifest(invalid), false, String(value));
  }
  const missing = copy();
  missing.lanes.far.pop();
  assert.equal(context.validManifest(missing), false);
  const wrongAxis = copy();
  wrongAxis.xDegrees.reverse();
  assert.equal(context.validManifest(wrongAxis), false);
});
