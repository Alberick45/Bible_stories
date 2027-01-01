// Saves testers' reports to build/reports.csv (opens in Excel). Run:  node --env-file=.env.local tools/neon/reports.mjs
// build/ is never committed: the file holds testers' names.
import { mkdirSync, writeFileSync } from "node:fs";
import pg from "pg";

const client = new pg.Client({ connectionString: process.env.DATABASE_URL_UNPOOLED });
await client.connect();
const { rows } = await client.query("select created_at, tester, chapter, kind, scripture, details from tester_reports order by chapter, created_at");
await client.end();

const cell = (v) => {
  let s = v instanceof Date ? v.toISOString().slice(0, 16).replace("T", " ") : String(v);
  if (/^[=+\-@\t]/.test(s)) s = "'" + s; // Excel must show what a tester typed, never run it as a formula
  return `"${s.replace(/"/g, '""')}"`;
};
const head = ["sent", "tester", "chapter", "kind", "scripture", "details"];
const lines = [head.join(","), ...rows.map((r) => [r.created_at, r.tester, r.chapter, r.kind, r.scripture, r.details].map(cell).join(","))];
mkdirSync("build", { recursive: true });
writeFileSync("build/reports.csv", "\ufeff" + lines.join("\r\n"));
console.log(`${rows.length} reports saved to build/reports.csv`);
