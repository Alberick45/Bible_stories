// Creates the leaderboard table. Run:  node --env-file=.env.local tools/neon/migrate.mjs
import { readFileSync } from "node:fs";
import pg from "pg";

const client = new pg.Client({ connectionString: process.env.DATABASE_URL_UNPOOLED });
await client.connect();
await client.query(readFileSync(new URL("./schema.sql", import.meta.url), "utf8"));
console.log("schema applied");
await client.end();
