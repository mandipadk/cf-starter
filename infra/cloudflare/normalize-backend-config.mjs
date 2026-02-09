import fs from "node:fs";
import path from "node:path";

const root = process.cwd();
const backendPath = path.join(root, "services", "backend", "wrangler.jsonc");

const PLACEHOLDER = {
  d1Name: "replace-me-d1",
  d1Id: "replace-me-d1-id",
  kvId: "replace-me-kv-id",
  r2Name: "replace-me-r2-bucket",
  queueName: "replace-me-queue",
};

function loadConfig() {
  return JSON.parse(fs.readFileSync(backendPath, "utf8"));
}

function saveConfig(config) {
  fs.writeFileSync(backendPath, `${JSON.stringify(config, null, 2)}\n`);
}

function pickBest(entries, predicate) {
  if (!entries.length) return null;
  return entries.find((entry) => predicate(entry)) ?? entries[0];
}

function normalize() {
  const config = loadConfig();

  const d1Entries = (config.d1_databases ?? []).filter((item) => item.binding === "DB");
  const d1 = pickBest(
    d1Entries,
    (item) => item.database_id && item.database_id !== PLACEHOLDER.d1Id,
  ) ?? {
    binding: "DB",
    database_name: PLACEHOLDER.d1Name,
    database_id: PLACEHOLDER.d1Id,
    migrations_dir: "../shared/db/migrations",
  };
  if (!d1.migrations_dir) d1.migrations_dir = "../shared/db/migrations";
  config.d1_databases = [d1];

  const kvEntries = (config.kv_namespaces ?? []).filter((item) => item.binding === "APP_KV");
  const kv = pickBest(kvEntries, (item) => item.id && item.id !== PLACEHOLDER.kvId) ?? {
    binding: "APP_KV",
    id: PLACEHOLDER.kvId,
  };
  config.kv_namespaces = [kv];

  const r2Entries = (config.r2_buckets ?? []).filter((item) => item.binding === "FILES");
  const r2 = pickBest(
    r2Entries,
    (item) => item.bucket_name && item.bucket_name !== PLACEHOLDER.r2Name,
  ) ?? {
    binding: "FILES",
    bucket_name: PLACEHOLDER.r2Name,
  };
  config.r2_buckets = [r2];

  const queueEntries = (config.queues?.producers ?? []).filter(
    (item) => item.binding === "JOBS_QUEUE",
  );
  const queue = pickBest(
    queueEntries,
    (item) => item.queue && item.queue !== PLACEHOLDER.queueName,
  ) ?? {
    binding: "JOBS_QUEUE",
    queue: PLACEHOLDER.queueName,
  };
  config.queues = { producers: [queue] };

  saveConfig(config);
}

function setNames({ dbName, r2Name, queueName }) {
  normalize();
  const normalized = loadConfig();

  const d1 = normalized.d1_databases[0];
  const r2 = normalized.r2_buckets[0];
  const queue = normalized.queues.producers[0];

  if (dbName && (!d1.database_name || d1.database_name === PLACEHOLDER.d1Name)) {
    d1.database_name = dbName;
  }
  if (r2Name && (!r2.bucket_name || r2.bucket_name === PLACEHOLDER.r2Name)) {
    r2.bucket_name = r2Name;
  }
  if (queueName && (!queue.queue || queue.queue === PLACEHOLDER.queueName)) {
    queue.queue = queueName;
  }

  saveConfig(normalized);
}

function getValue(key) {
  normalize();
  const config = loadConfig();
  const map = {
    d1_id: config.d1_databases?.[0]?.database_id ?? "",
    d1_name: config.d1_databases?.[0]?.database_name ?? "",
    kv_id: config.kv_namespaces?.[0]?.id ?? "",
    r2_name: config.r2_buckets?.[0]?.bucket_name ?? "",
    queue_name: config.queues?.producers?.[0]?.queue ?? "",
  };
  process.stdout.write(String(map[key] ?? ""));
}

function setIds({ d1Id, kvId }) {
  const config = loadConfig();
  normalize();
  const normalized = loadConfig();
  if (d1Id) normalized.d1_databases[0].database_id = d1Id;
  if (kvId) normalized.kv_namespaces[0].id = kvId;
  saveConfig(normalized);
}

const cmd = process.argv[2];

if (cmd === "normalize") {
  normalize();
  process.exit(0);
}

if (cmd === "set-names") {
  const dbName = process.argv[3] || "";
  const r2Name = process.argv[4] || "";
  const queueName = process.argv[5] || "";
  setNames({ dbName, r2Name, queueName });
  process.exit(0);
}

if (cmd === "set-ids") {
  const d1Id = process.argv[3] || "";
  const kvId = process.argv[4] || "";
  setIds({ d1Id, kvId });
  process.exit(0);
}

if (cmd === "get") {
  const key = process.argv[3];
  if (!key) {
    console.error("Usage: node normalize-backend-config.mjs get <key>");
    process.exit(1);
  }
  getValue(key);
  process.exit(0);
}

console.error(
  "Usage:\n" +
    "  node infra/cloudflare/normalize-backend-config.mjs normalize\n" +
    "  node infra/cloudflare/normalize-backend-config.mjs set-names <dbName> <r2Name> <queueName>\n" +
    "  node infra/cloudflare/normalize-backend-config.mjs set-ids <d1Id> <kvId>\n" +
    "  node infra/cloudflare/normalize-backend-config.mjs get <d1_id|d1_name|kv_id|r2_name|queue_name>",
);
process.exit(1);
