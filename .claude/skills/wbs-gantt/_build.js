// Bundles index.html + css + js into a single standalone HTML file,
// seeded with sample data on first run (no existing localStorage).
// Run: node skill/_build/_build.js  (from repo root)
const fs = require('fs');
const path = require('path');

const ROOT = path.resolve(__dirname, '..', '..');
const DIST_DIR = path.resolve(__dirname, '..', 'skill_wbs-gantt_260417_임은정');
const OUT = path.join(DIST_DIR, 'wbs-gantt.html');

const html = fs.readFileSync(path.join(ROOT, 'index.html'), 'utf8');
const css = fs.readFileSync(path.join(ROOT, 'css', 'style.css'), 'utf8');
const jsFiles = ['utils.js', 'data.js', 'gantt.js', 'app.js', 'report.js'];
let js = jsFiles
  .map(f => '/* ===== ' + f + ' ===== */\n' + fs.readFileSync(path.join(ROOT, 'js', f), 'utf8'))
  .join('\n\n');

// Standalone bundle: neutralize auto-load of sibling data.json so seed logic
// (window.__SHARE_DATA__) is the only source for the first run.
js = js.replace(
  /async function loadFromJsonFile\(\) \{[\s\S]*?^\}/m,
  'async function loadFromJsonFile() { /* disabled in bundle */ return null; }'
);

const sampleJson = fs.readFileSync(path.join(__dirname, 'sample-data.json'), 'utf8').trim();

const seedScript = `<script>
// Seed sample data only on first run (skipped once localStorage has any saved state).
(function () {
  var SAMPLE = ${sampleJson};
  try {
    if (!localStorage.getItem('gantt-index') && !localStorage.getItem('gantt-v0.1')) {
      window.__SHARE_DATA__ = SAMPLE;
    }
  } catch (e) {
    window.__SHARE_DATA__ = SAMPLE;
  }
})();
</script>`;

let bundled = html.replace(
  /<link rel="stylesheet" href="css\/style\.css"\s*\/>/,
  '<style>\n' + css + '\n</style>'
);

bundled = bundled.replace(
  /<script src="js\/utils\.js"><\/script>[\s\S]*?<script src="js\/report\.js"><\/script>/,
  seedScript + '\n<script>\n' + js + '\n</script>'
);

fs.writeFileSync(OUT, bundled, 'utf8');
const size = fs.statSync(OUT).size;
console.log('OK: ' + path.relative(ROOT, OUT) + ' (' + (size / 1024).toFixed(1) + ' KB)');
