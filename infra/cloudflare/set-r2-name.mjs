import fs from "node:fs";

const configPath = process.argv[2];
const bucketName = process.argv[3];

if (!configPath || !bucketName) {
  console.error("Usage: node infra/cloudflare/set-r2-name.mjs <config-path> <bucket-name>");
  process.exit(1);
}

const config = JSON.parse(fs.readFileSync(configPath, "utf8"));
const entry = {
  binding: "FILES",
  bucket_name: bucketName,
};

config.r2_buckets = [entry];

fs.writeFileSync(configPath, `${JSON.stringify(config, null, 2)}\n`);
console.log(`Updated R2 binding to ${bucketName}`);
