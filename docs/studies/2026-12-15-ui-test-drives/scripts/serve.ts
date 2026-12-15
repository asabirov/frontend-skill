// Standalone koin-box server for the test drives. It creates a database in the
// compose Postgres, runs the migrations, seeds one family with two kids, signs a
// session cookie and serves the app on the PORT env var (default 3100). It prints
// PORT=, COOKIE= and DB= so a Bombadil or agent-browser run can reuse the cookie.
import { SQL } from "bun";
import { createLocalJWKSet } from "jose";
import { createHandler } from "/tmp/builder-hard-30-frontend-skill/koin-box/src/app";
import { migrate } from "/tmp/builder-hard-30-frontend-skill/koin-box/src/migrate";
import { addKid } from "/tmp/builder-hard-30-frontend-skill/koin-box/src/kids";
import { signSession } from "/tmp/builder-hard-30-frontend-skill/koin-box/src/session";
import { testConfig } from "/tmp/builder-hard-30-frontend-skill/koin-box/test/helpers";

const config = testConfig();

const adminUrl = new URL(Bun.env.DATABASE_URL!);
const admin = new SQL(adminUrl.toString());
const dbName = `explore_${Math.random().toString(36).slice(2, 8)}`;
await admin.unsafe(`CREATE DATABASE ${dbName}`);
adminUrl.pathname = `/${dbName}`;
const db = new SQL(adminUrl.toString());
await migrate(db, "/tmp/builder-hard-30-frontend-skill/koin-box/migrations", undefined, "100000");
await db`UPDATE families SET name = 'Willow family' WHERE id = 1`;
const robinId = (await db`INSERT INTO members (email, role, family_id, is_owner, name, user_sub)
  VALUES ('robin@example.com', 'parent', 1, true, 'Robin', 'sub_robin') RETURNING id`)[0].id;
await addKid(db, "1", { name: "Mia", startAmountMinor: 13578n, startDate: "2026-09-01" });
await addKid(db, "1", { name: "Leo", startAmountMinor: 2500n, startDate: "2026-09-01" });
const signNow = Math.floor(Date.now() / 1000);
const cookie = signSession({ memberId: robinId, role: "parent", signedInAt: signNow, kind: "lepsto", aal: "aal2", email: "robin@example.com", factorAt: signNow }, config.sessionKey, signNow);

const port = Number(Bun.env.PORT ?? 3100);
const server = Bun.serve({
  port,
  fetch: createHandler({
    db,
    config,
    fetch: (async () => new Response(null, { status: 404 })) as unknown as typeof fetch,
    keyResolver: createLocalJWKSet({ keys: [] }),
  }),
  maxRequestBodySize: 256 * 1024,
});

console.log(`PORT=${server.port}`);
console.log(`COOKIE=${cookie}`);
console.log(`DB=${dbName}`);
