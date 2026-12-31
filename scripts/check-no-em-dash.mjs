#!/usr/bin/env node

import { readFileSync, readdirSync, statSync } from 'node:fs';
import path from 'node:path';

const roots = process.argv.slice(2);
if (roots.length === 0) {
  console.log('No em dash scan targets supplied.');
  process.exit(0);
}

const failures = [];
function scan(target) {
  const absolute = path.resolve(target);
  const stat = statSync(absolute, { throwIfNoEntry: false });
  if (!stat) return;
  if (stat.isDirectory()) {
    for (const name of readdirSync(absolute)) {
      if (name === '.git' || name === 'node_modules') continue;
      scan(path.join(absolute, name));
    }
    return;
  }
  if (!/\.(md|mjs|js|ts|tsx|json|yaml|yml|astro|css|html|sql|ps1|sh)$/.test(target)) return;
  if (readFileSync(absolute, 'utf8').includes('\u2014')) {
    failures.push(path.relative(process.cwd(), absolute));
  }
}

for (const root of roots) scan(root);
if (failures.length > 0) {
  console.error(`Em dash found in: ${failures.join(', ')}`);
  process.exit(1);
}
