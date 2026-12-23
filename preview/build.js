/* Local preview of the PT_Gantt Charts app. No APEX or database needed.
 *
 *   npm run preview        (then open preview/out/index.html)
 *
 * It builds three static pages with the same left menu as the app:
 *   Home, Schedule Gantt, Schedule Data.
 * - Schedule Gantt runs the REAL shared-components/static-files/ptg-core.js, ptg-gantt.js and
 *   ptg-gantt.css against tests/fixtures/activities.json, so label and layout changes show exactly.
 * - Schedule Data is a MOCK: APEX Interactive Grids cannot run outside APEX. Region names, button
 *   labels, help text and column headings are read from pages/p00005-schedule-data.apx, so renames
 *   show up; the rows are sample values.
 * - Menu labels are read from shared-components/lists.apx.
 * The look (header, menu colours) approximates APEX Universal Theme; it is not pixel exact. */
"use strict";
const fs = require("fs");
const path = require("path");

const root = path.join(__dirname, "..");
const out = path.join(__dirname, "out");
const read = (p) => fs.readFileSync(path.join(root, p), "utf8");
const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]));

/* ---------- read labels from the APEX export ---------- */
const lists = read("shared-components/lists.apx");
const navLabel = (entry, fallback) => {
  const m = lists.match(new RegExp("entry " + entry + " \\(\\s*label: ([^\\n]+)"));
  return m ? m[1].trim() : fallback;
};
const NAV = [
  { file: "index.html", label: navLabel("home", "Home"), icon: "⌂" },
  { file: "gantt.html", label: navLabel("schedule-gantt", "Schedule Gantt"), icon: "▤" },
  { file: "data.html", label: navLabel("schedule-data", "Schedule Data"), icon: "▦" },
];
const appName = (read("pages/p00001-home.apx").match(/title: ([^\n]+)/) || [, "PT_Gantt Charts"])[1].trim();

const p5 = read("pages/p00005-schedule-data.apx");
const lines = p5.split(/\r?\n/);
const idxOf = (re) => lines.findIndex((l) => re.test(l));
function block(startRe, endRe) {
  const s = idxOf(startRe);
  let e = lines.findIndex((l, i) => i > s && endRe.test(l));
  if (e < 0) e = lines.length;
  return lines.slice(s, e);
}
const regionName = (b) => ((b.find((l) => /^\s+name:/.test(l)) || "").split("name:")[1] || "").trim();
const headings = (b) => b.filter((l) => /^\s+heading:/.test(l)).map((l) => l.split("heading:")[1].trim());
const importBlock = (id) => {
  const region = block(new RegExp("^    region " + id + " \\("), /^    (region|button|process) /);
  const html = region.join("\n");
  const title = (html.match(/class="sd-title"[^>]*>([^<]+)</) || [, regionName(region)])[1];
  const help = [...html.matchAll(/<p>([^<]+)<\/p>/g)].map((m) => m[1]);
  const fileLabel = (region.find((l) => /^\s+label:/.test(l)) || "").split("label:")[1];
  const button = block(new RegExp("^    button " + id + " \\("), /^    (region|button|process) /);
  const buttonLabel = ((button.find((l) => /^\s+label:/.test(l)) || "").split("label:")[1] || title).trim();
  return { title, help, fileLabel: (fileLabel || "Choose File").trim(), buttonLabel };
};
const importJobs = importBlock("import-jobs");
const importMo = importBlock("import-manufacturing-orders");
const importOps = importBlock("import-operations");
const jobsRegion = block(/^    region pt-jobs \(/, /^    (region|process) (?!pt-jobs)/);
const moRegion = block(/^    region pt-manufacturing-orders \(/, /^    (region|process) (?!pt-manufacturing-orders)/);
const opsRegion = block(/^    region pt-operations \(/, /^    (region|process) (?!pt-operations)/);

/* ---------- sample rows for the Schedule Data mock ---------- */
const fx = JSON.parse(read("tests/fixtures/activities.json"));
const acts = fx.acts;
const fmt = (t) => (t ? t.replace(/^(\d{4})-(\d\d)-(\d\d)T(.*)$/, "$3-$2-$1 $4") : "");
/* Job > Manufacturing Order > Operation. In the fixture, proj is the job and jobId the manufacturing order. */
const uniqueBy = (key) => {
  const seen = new Map();
  acts.forEach((a) => { if (!seen.has(a[key])) seen.set(a[key], a); });
  return [...seen.values()];
};
function sampleJobRow(h, a, i) { /* Jobs grid: Job ID, Job Name, Notes, Product, Qty, Need Date, Job No */
  const k = h.toLowerCase();
  if (/\bid\b/.test(k)) return a.proj;
  if (/name/.test(k)) return a.proj;
  if (/notes/.test(k)) return "";
  if (/product/.test(k)) return a.product;
  if (/qty/.test(k)) return a.qty;
  if (/need/.test(k)) return fmt(a.need);
  return String(4515 + i);
}
function sampleMoRow(h, a, i) { /* Manufacturing Orders grid */
  const k = h.toLowerCase();
  if (/order id/.test(k)) return a.jobId;
  if (/name/.test(k)) return a.job;
  if (k === "job") return a.proj;
  if (/product/.test(k)) return a.product;
  if (/qty/.test(k)) return a.qty;
  if (/need/.test(k)) return fmt(a.need);
  return String(4516 + i * 66); /* Manufacturing Order No */
}
function sampleOp(h, a) {
  const k = h.toLowerCase();
  if (/external/.test(k)) return a.opId;
  if (/name/.test(k)) return a.op;
  if (/product/.test(k)) return "";
  if (/start/.test(k)) return fmt(a.s);
  if (/end/.test(k)) return fmt(a.e);
  if (/need/.test(k)) return fmt(a.need);
  if (/resource/.test(k)) return a.res;
  if (/late/.test(k)) return a.late ? "Yes" : "No";
  return a.jobId; /* first column: the manufacturing order */
}
function grid(title, heads, rows, total) {
  return `<section class="card"><div class="gtools"><input placeholder="Search: All Text Columns" disabled><button>Actions ▾</button><button>Edit</button><button class="pri">Save</button><button>Add Row</button></div>
<div class="gwrap"><table><thead><tr><th class="c"></th>${heads.map((h) => `<th>${esc(h)}</th>`).join("")}</tr></thead><tbody>
${rows.map((r) => `<tr><td class="c"><input type="checkbox"></td>${r.map((c) => `<td>${esc(c)}</td>`).join("")}</tr>`).join("\n")}
</tbody></table></div><div class="gfoot"><span>${esc(title)}</span><span>Total ${total} (sample rows)</span></div></section>`;
}
function importCard(c) {
  return `<section class="card imp"><span class="imp-title">${esc(c.title)}</span><div class="file">🗀 ${esc(c.fileLabel)}</div><button class="pri">⇪ ${esc(c.buttonLabel)}</button>
<span class="info" tabindex="0">i<span class="pop">${c.help.map((p) => `<p>${esc(p)}</p>`).join("")}</span></span></section>`;
}

/* ---------- page shell ---------- */
const css = `
*{box-sizing:border-box}body{margin:0;font:14px/1.4 system-ui,Segoe UI,Arial,sans-serif;background:#f2f2f2;color:#222}
.top{height:60px;background:#2b2b2b;color:#fff;display:flex;align-items:center;justify-content:space-between;padding:0 18px;position:fixed;inset:0 0 auto 0;z-index:5}
.top b{font-size:18px;margin-left:14px}.top span{font-size:13px}
.side{position:fixed;top:60px;bottom:0;left:0;width:270px;background:#333;padding-top:0}
.side a{display:flex;gap:14px;align-items:center;padding:16px 18px;color:#eee;text-decoration:none;font-weight:600;border-bottom:1px solid #444}
.side a.on{background:#222;border-left:4px solid #0a8fb4;padding-left:14px}.side i{font-style:normal;font-size:20px;width:24px;text-align:center}
main{margin:60px 0 0 270px;padding:0 18px 40px}h1{font-size:34px;margin:22px 0 18px;font-weight:700}
.note{background:#fff7d6;border:1px solid #e6d58a;padding:6px 10px;border-radius:6px;font-size:12px;margin:12px 0}
.card{background:#fff;border:1px solid #ddd;border-radius:8px;margin-bottom:16px;padding:14px}
.imp{display:flex;align-items:center;gap:20px;position:relative}.imp-title{font-size:18px;font-weight:600;min-width:200px}
.file{flex:1;border:1px solid #ccc;border-radius:6px;padding:8px 12px;color:#444;max-width:620px}
button{font:inherit;font-size:13px;padding:7px 14px;border:1px solid #ccc;background:#f5f5f5;border-radius:6px}.pri{background:#111;color:#fff;border-color:#111;font-weight:600}
.info{margin-left:auto;position:relative;width:22px;height:22px;border:1px solid #666;border-radius:50%;text-align:center;font:italic 600 13px/21px Georgia,serif;cursor:help}
.info .pop{display:none;position:absolute;top:30px;right:-8px;width:420px;background:#fff;border:1px solid #ddd;box-shadow:0 6px 24px rgba(0,0,0,.18);padding:10px 12px;border-radius:8px;font:13px/1.5 system-ui;font-style:normal;font-weight:400;text-align:left;z-index:9}
.info:hover .pop,.info:focus .pop{display:block}.info .pop p{margin:0 0 8px}
.gtools{display:flex;gap:10px;margin-bottom:10px}.gtools input{width:245px;padding:7px 10px;border:1px solid #ccc;border-radius:6px}
.gwrap{overflow:auto;max-height:300px;border:1px solid #e3e3e3}table{border-collapse:collapse;width:100%;font-size:13px}
th{position:sticky;top:0;background:#fff;text-align:left;padding:10px 12px;border-bottom:2px solid #ddd;white-space:nowrap}
td{padding:8px 12px;border-bottom:1px solid #eee;white-space:nowrap;max-width:230px;overflow:hidden;text-overflow:ellipsis}.c{width:34px}
.gfoot{display:flex;justify-content:space-between;color:#666;font-size:12px;padding-top:8px}
.hero{background:#fff;border:1px solid #ddd;border-radius:8px;padding:60px;text-align:center;font-size:28px;font-weight:700}
`;
function shell(active, title, body, extraHead = "", extraBody = "", mock = false) {
  return `<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><title>${esc(title)} (local preview)</title><style>${css}</style>${extraHead}</head><body>
<div class="top"><div><b>${esc(appName)}</b></div><span>preview.user@example.com ▾</span></div>
<nav class="side">${NAV.map((n) => `<a href="${n.file}" class="${n.file === active ? "on" : ""}"><i>${n.icon}</i>${esc(n.label)}</a>`).join("")}</nav>
<main><h1>${esc(title)}</h1>${mock ? '<div class="note">Local preview: this page is a MOCK. Labels and headings come from the APEX export; rows are sample values. The real grids only run inside APEX.</div>' : ""}${body}</main>${extraBody}</body></html>`;
}

/* ---------- write the pages ---------- */
fs.mkdirSync(out, { recursive: true });
const W = (f, s) => fs.writeFileSync(path.join(out, f), s);

W("index.html", shell("index.html", "Home", `<div class="hero">${esc(appName)}</div>`));

const lib = "../../shared-components/static-files/";
const ganttHead = `<link rel="stylesheet" href="${lib}ptg-gantt.css">
<script>window.apex={util:{makeApplicationUrl:function(){return "data.html";}}};</script>`;
const ganttBody = `<script type="application/json" id="ptg-data">${JSON.stringify(fx).replace(/</g, "\\u003c")}</script>
<script src="${lib}ptg-core.js"></script><script src="${lib}ptg-gantt.js"></script>`;
W("gantt.html", shell("gantt.html", NAV[1].label, '<div class="note">Local preview: real Gantt code and styles, sample data from tests/fixtures/activities.json.</div><div id="ptg" class="ptg"></div>', ganttHead, ganttBody));

const jr = uniqueBy("proj");   /* jobs */
const mr = uniqueBy("jobId");  /* manufacturing orders */
const jh = headings(jobsRegion);
const mh = headings(moRegion);
const oh = headings(opsRegion);
/* same order as the page: Jobs, Manufacturing Orders, Operations */
const dataBody =
  importCard(importJobs) +
  grid(regionName(jobsRegion), jh, jr.map((a, i) => jh.map((h) => sampleJobRow(h, a, i))), jr.length) +
  importCard(importMo) +
  grid(regionName(moRegion), mh, mr.map((a, i) => mh.map((h) => sampleMoRow(h, a, i))), mr.length) +
  importCard(importOps) +
  grid(regionName(opsRegion), oh, acts.slice(0, 24).map((a) => oh.map((h) => sampleOp(h, a))), acts.length);
W("data.html", shell("data.html", NAV[2].label, dataBody, "", "", true));

console.log("Preview built. Open: " + path.join(out, "index.html"));
