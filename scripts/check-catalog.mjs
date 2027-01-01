#!/usr/bin/env node
// Checks that every module named in stack-defaults.md exists in the output of `seed4j list`.
// Usage: seed4j list > catalog.txt && node scripts/check-catalog.mjs catalog.txt [stack-defaults.md]

import { readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const DEFAULTS = join(dirname(fileURLToPath(import.meta.url)), '../skills/seed4j/references/stack-defaults.md');
const DATABASES = ['postgresql', 'mysql', 'mariadb', 'mssql'];
const BUILDS = ['maven', 'gradle'];
// This row holds parameter values, not modules.
const IGNORED_ROWS = ['Parameters'];

const [catalogPath, defaultsPath = DEFAULTS] = process.argv.slice(2);
if (!catalogPath) {
  console.error('Usage: check-catalog.mjs <output of "seed4j list"> [stack-defaults.md]');
  process.exit(2);
}

const catalog = new Set(
  readFileSync(catalogPath, 'utf8')
    .split('\n')
    .map(line => line.match(/^ {2}([a-z0-9][a-z0-9-]*) {2,}\S/)?.[1])
    .filter(Boolean),
);
if (catalog.size === 0) {
  console.error(`No module found in ${catalogPath}: has the format of "seed4j list" changed?`);
  process.exit(2);
}

const expand = slug => {
  if (slug.includes('<database>')) return DATABASES.map(database => slug.replace('<database>', database));
  if (slug.includes('<build>')) return BUILDS.map(build => slug.replace('<build>', build));
  return [slug];
};

const named = new Set();
for (const line of readFileSync(defaultsPath, 'utf8').split('\n')) {
  if (!line.startsWith('| ') || line.startsWith('| ---') || line.startsWith('| Capability')) continue;
  const [, capability, chosen, alternatives] = line.split('|').map(cell => cell.trim());
  if (IGNORED_ROWS.includes(capability)) continue;
  for (const [, slug] of `${chosen} ${alternatives}`.matchAll(/`([a-z0-9][a-z0-9<>-]*)`/g)) {
    expand(slug).forEach(name => named.add(name));
  }
}

const unknown = [...named].filter(slug => !catalog.has(slug)).sort();
if (unknown.length > 0) {
  console.error(`Modules of stack-defaults.md missing from the catalog (${catalog.size} modules):`);
  unknown.forEach(slug => console.error(`- ${slug}`));
  process.exit(1);
}
console.log(`${named.size} modules of stack-defaults.md found in the catalog (${catalog.size} modules).`);
