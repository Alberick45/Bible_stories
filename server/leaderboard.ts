// The worldwide trivia leaderboard (a Neon Function). It is public, so everything a caller sends is checked here.
// GET /top -> the 20 best players.  POST /scores {id, name, scores:{chapter:score}} -> keeps each chapter's best.
// The answers ship inside the game, so a determined person can still fake a score.
import { attachDatabasePool } from "@neon/functions";
import pg from "pg";
import trivia from "../godot/data/trivia.json";

const pool = new pg.Pool({ connectionString: process.env.DATABASE_URL, max: 5 });
attachDatabasePool(pool);

const questions = trivia as unknown as Record<string, unknown[]>;
const BLOCKED = /fuck|shit|bitch|cunt|nigg|fag|porn|sex|penis|vagina|rape|nazi|hitler|whore|slut/i;
const hits = new Map<string, { since: number; n: number }>(); // per isolate: slows floods, does not stop them

// The website (on another address) posts testers' reports, so the browser must be told that this is allowed.
const CORS = { "Access-Control-Allow-Origin": "*", "Access-Control-Allow-Methods": "POST, OPTIONS", "Access-Control-Allow-Headers": "Content-Type" };
const KINDS = ["Spelling or wording", "Scripture is wrong", "Translation", "Crash or stuck", "Looks wrong", "Missing or nice to add", "Other"];

const reply = (body: unknown, status = 200): Response => Response.json(body, { status, headers: CORS });

/** A tester's report. Only someone who was given the tester code can send one, and nobody can read them from here. */
async function report(req: Request): Promise<Response> {
  const text = await req.text();
  if (text.length > 8000) return reply({ error: "too large" }, 413);
  let body: Record<string, unknown>;
  try {
    body = (JSON.parse(text) ?? {}) as Record<string, unknown>;
  } catch {
    return reply({ error: "not json" }, 400);
  }
  const field = (key: string, max: number): string => (typeof body[key] === "string" ? (body[key] as string).trim().slice(0, max) : "");
  const code = process.env.TESTER_CODE;
  if (!code || field("code", 40).toUpperCase() !== code.toUpperCase()) return reply({ error: "bad code" }, 403);
  const [tester, chapter, kind, scripture, details] = [field("tester", 60), field("chapter", 60), field("kind", 40), field("scripture", 80), field("details", 3000)];
  if (tester.length < 2 || details.length < 3 || !KINDS.includes(kind)) return reply({ error: "incomplete" }, 400);
  if (chapter && !Object.hasOwn(questions, chapter)) return reply({ error: "bad chapter" }, 400);
  await pool.query("insert into tester_reports (tester, chapter, kind, scripture, details) values ($1, $2, $3, $4, $5)", [tester, chapter, kind, scripture, details]);
  return reply({ ok: true });
}

function tooMany(req: Request): boolean {
  const ip = (req.headers.get("x-forwarded-for") ?? "?").split(",")[0]!.trim();
  const now = Date.now();
  if (hits.size > 5000) hits.clear();
  const h = hits.get(ip);
  if (!h || now - h.since > 60_000) {
    hits.set(ip, { since: now, n: 1 });
    return false;
  }
  return ++h.n > 30;
}

async function top(): Promise<Response> {
  const { rows } = await pool.query(
    `select (array_agg(nickname order by updated_at desc))[1] as name, sum(score)::int as total, count(*)::int as chapters
       from trivia_scores group by player_id order by total desc, max(updated_at) asc limit 20`,
  );
  return reply(rows);
}

async function save(req: Request): Promise<Response> {
  const text = await req.text();
  if (text.length > 4000) return reply({ error: "too large" }, 413);
  let body: { id?: unknown; name?: unknown; scores?: unknown };
  try {
    body = JSON.parse(text);
  } catch {
    return reply({ error: "not json" }, 400);
  }
  const id = body?.id;
  const name = typeof body?.name === "string" ? body.name.trim() : "";
  if (typeof id !== "string" || !/^[0-9a-f]{32}$/.test(id)) return reply({ error: "bad id" }, 400);
  if (!/^[\p{L}\p{N} _-]{2,16}$/u.test(name) || BLOCKED.test(name.replace(/[ _-]/g, ""))) return reply({ error: "bad name" }, 400);
  const scores = Object.entries((body.scores ?? {}) as Record<string, unknown>);
  const valid = scores.every(
    ([ch, s]) => Object.hasOwn(questions, ch) && Array.isArray(questions[ch]) && Number.isInteger(s) && (s as number) >= 0 && (s as number) <= questions[ch]!.length,
  );
  if (scores.length === 0 || !valid) return reply({ error: "bad scores" }, 400);
  await pool.query(
    `insert into trivia_scores (player_id, chapter, nickname, score)
       select $1, c, $2, s from unnest($3::text[], $4::smallint[]) as t(c, s)
     on conflict (player_id, chapter)
       do update set score = greatest(trivia_scores.score, excluded.score), nickname = excluded.nickname, updated_at = now()`,
    [id, name, scores.map(([ch]) => ch), scores.map(([, s]) => s)],
  );
  return reply({ ok: true });
}

export default async function leaderboard(req: Request): Promise<Response> {
  if (tooMany(req)) return reply({ error: "slow down" }, 429);
  const path = new URL(req.url).pathname;
  if (req.method === "GET" && path === "/top") return top();
  if (req.method === "POST" && path === "/scores") return save(req);
  if (req.method === "OPTIONS" && path === "/reports") return new Response(null, { status: 204, headers: CORS });
  if (req.method === "POST" && path === "/reports") return report(req);
  return reply({ error: "not found" }, 404);
}
