import { access, readFile } from 'node:fs/promises';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const scriptDir = dirname(fileURLToPath(import.meta.url));
const siteRoot = resolve(scriptDir, '..');

const requiredFiles = [
  'index.html',
  'robots.txt',
  'sitemap.xml',
  '.nojekyll',
  'assets/profile.js',
  'curriculum-tools/index.html',
  'ai-image-detector/index.html',
  'blog/pt-br/index.html',
  'blog/zh/index.html',
  'blog/sitemap-index.xml',
  'blog/sitemap-0.xml',
];

const main = async () => {
  const failures = [];

  for (const relPath of requiredFiles) {
    try {
      await access(resolve(siteRoot, relPath));
    } catch {
      failures.push(`Missing required file: ${relPath}`);
    }
  }

  const indexHtml = await readFile(resolve(siteRoot, 'index.html'), 'utf8');
  const attrPattern = /\b(?:src|href)="([^"]+)"/g;
  const checked = new Set();

  for (const match of indexHtml.matchAll(attrPattern)) {
    const rawTarget = match[1].trim();
    if (
      !rawTarget ||
      rawTarget.startsWith('#') ||
      rawTarget.startsWith('http://') ||
      rawTarget.startsWith('https://') ||
      rawTarget.startsWith('mailto:') ||
      rawTarget.startsWith('tel:') ||
      rawTarget.startsWith('data:')
    ) {
      continue;
    }

    const cleanTarget = rawTarget.split(/[?#]/)[0];
    const relTarget = cleanTarget.startsWith('/')
      ? cleanTarget.slice(1)
      : cleanTarget;

    if (!relTarget || checked.has(relTarget)) {
      continue;
    }
    checked.add(relTarget);

    const candidatePath = relTarget.endsWith('/')
      ? resolve(siteRoot, `${relTarget}index.html`)
      : resolve(siteRoot, relTarget);

    try {
      await access(candidatePath);
    } catch {
      failures.push(
        `Broken local reference in index.html: "${rawTarget}" (expected ${candidatePath})`,
      );
    }
  }

  const sitemapXml = await readFile(resolve(siteRoot, 'sitemap.xml'), 'utf8');
  for (const expectedLoc of [
    'https://paulorobertouri.github.io/',
    'https://paulorobertouri.github.io/curriculum-tools/',
    'https://paulorobertouri.github.io/ai-image-detector/',
    'https://paulorobertouri.github.io/blog/pt-br/',
    'https://paulorobertouri.github.io/blog/zh/',
  ]) {
    if (!sitemapXml.includes(`<loc>${expectedLoc}</loc>`)) {
      failures.push(`sitemap.xml missing expected <loc>: ${expectedLoc}`);
    }
  }

  if (failures.length > 0) {
    for (const failure of failures) {
      console.error(`FAIL: ${failure}`);
    }
    process.exitCode = 1;
    return;
  }

  console.log(
    `Site validation passed (${requiredFiles.length} required files, ${checked.size} local index.html references).`,
  );
};

await main().catch(error => {
  console.error(error instanceof Error ? error.message : String(error));
  process.exitCode = 1;
});
