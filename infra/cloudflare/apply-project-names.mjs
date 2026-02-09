import fs from "node:fs";
import path from "node:path";

function parseArgs(argv) {
  const options = {};
  for (let i = 0; i < argv.length; i += 1) {
    const arg = argv[i];
    if (!arg.startsWith("--")) continue;
    const key = arg.slice(2);
    const value = argv[i + 1];
    if (!value || value.startsWith("--")) {
      options[key] = "true";
      continue;
    }
    options[key] = value;
    i += 1;
  }
  return options;
}

const args = parseArgs(process.argv.slice(2));
const slug = args.slug ?? "";

const root = process.cwd();
const backendPath = path.join(root, "services", "backend", "wrangler.jsonc");
const frontendPath = path.join(root, "services", "frontend", "wrangler.jsonc");

const backend = JSON.parse(fs.readFileSync(backendPath, "utf8"));
const frontend = JSON.parse(fs.readFileSync(frontendPath, "utf8"));

const inferredSlug = slug || path.basename(root).toLowerCase().replace(/[_\s]+/g, "-");
const backendName = args["backend-name"] ?? `${inferredSlug}-backend`;
const frontendName = args["frontend-name"] ?? `${inferredSlug}-frontend`;

backend.name = backendName;
frontend.name = frontendName;

if (Array.isArray(frontend.services)) {
  for (const service of frontend.services) {
    if (service.binding === "WORKER_SELF_REFERENCE") {
      service.service = frontendName;
    }
    if (service.binding === "BACKEND") {
      service.service = backendName;
    }
  }
}

fs.writeFileSync(backendPath, `${JSON.stringify(backend, null, 2)}\n`);
fs.writeFileSync(frontendPath, `${JSON.stringify(frontend, null, 2)}\n`);

console.log(`Updated Worker names:
- backend:  ${backendName}
- frontend: ${frontendName}`);
