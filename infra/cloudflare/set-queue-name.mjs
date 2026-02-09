import fs from "node:fs";

const configPath = process.argv[2];
const queueName = process.argv[3];

if (!configPath || !queueName) {
  console.error("Usage: node infra/cloudflare/set-queue-name.mjs <config-path> <queue-name>");
  process.exit(1);
}

const config = JSON.parse(fs.readFileSync(configPath, "utf8"));

if (!config.queues || !Array.isArray(config.queues.producers) || !config.queues.producers.length) {
  config.queues = {
    producers: [{ binding: "JOBS_QUEUE", queue: queueName }],
  };
} else {
  config.queues.producers[0].queue = queueName;
}

fs.writeFileSync(configPath, `${JSON.stringify(config, null, 2)}\n`);
console.log(`Updated queue binding to ${queueName}`);
