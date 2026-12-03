// Voyager — exports the game content (js/data.js) and version (js/version.js) to JSON for the Godot port.
// js/data.js stays the single source of content: run this after every change to it.
//   node tools/godot/export_data.js
// Functions (the old exploration events' effects) are dropped; Infinity becomes 1e18 (Godot: INF_LEVELS).
const fs = require('fs'), path = require('path'), vm = require('vm');
const root = path.join(__dirname, '..', '..');
const ctx = { Math, JSON, Object, Array, console };
vm.createContext(ctx);
for (const f of ['js/version.js', 'js/data.js']) vm.runInContext(fs.readFileSync(path.join(root, f), 'utf8').replace(/^const (\w+) =/m, 'globalThis.$1 ='), ctx);
// data.js defines DATA with `const DATA = {}` and then DATA.x = ...; re-run so the global holds it
const out = JSON.stringify({ version: ctx.VERSION, data: ctx.DATA }, (k, v) => (typeof v === 'function' ? undefined : v === Infinity ? 1e18 : v));
fs.writeFileSync(path.join(root, 'godot/data/data.json'), out);
console.log('wrote godot/data/data.json', out.length, 'bytes');
