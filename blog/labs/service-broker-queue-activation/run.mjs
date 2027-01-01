#!/usr/bin/env node
// Standalone Docker lab runner for SQL From Hell.
// Uses Node.js built-ins only; zero npm install required.
// Usage: node run.mjs <up|run|test|down>

import { mkdirSync, readdirSync, writeFileSync } from 'node:fs';
import { spawnSync } from 'node:child_process';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const labDir = path.dirname(fileURLToPath(import.meta.url));
const labSlug = path.basename(labDir);
const composeFile = path.join(labDir, 'docker-compose.yml');
const outputDir = path.join(labDir, 'output');
const action = process.argv[2] ?? 'test';
const password = process.env.MSSQL_SA_PASSWORD ?? 'SqlFromHell_Local_2026!';
const composeEnv = {
  ...process.env,
  COMPOSE_PROJECT_NAME: process.env.COMPOSE_PROJECT_NAME ?? `sfh-${labSlug}`,
  MSSQL_SA_PASSWORD: password,
};

function sanitize(text) {
  return String(text ?? '')
    .replace(/\r\n/g, '\n')
    .replaceAll(password, '***REDACTED***')
    .replaceAll(labDir, '.')
    .replace(/[ \t]+$/gm, '')
    .trim();
}

function composeRun(args, { capture = false } = {}) {
  const result = spawnSync('docker', ['compose', '-f', composeFile, ...args], {
    cwd: labDir,
    env: composeEnv,
    encoding: 'utf8',
    stdio: capture ? 'pipe' : 'inherit',
  });
  if (result.error) throw result.error;
  if (result.status !== 0) {
    if (capture) {
      if (result.stdout) process.stdout.write(result.stdout);
      if (result.stderr) process.stderr.write(result.stderr);
    }
    process.exit(result.status ?? 1);
  }
  return capture ? sanitize(`${result.stdout ?? ''}\n${result.stderr ?? ''}`) : '';
}

function sqlExecFile(containerPath) {
  const result = spawnSync(
    'docker',
    [
      'compose',
      '-f',
      composeFile,
      'exec',
      '-T',
      'sqlserver',
      '/opt/mssql-tools18/bin/sqlcmd',
      '-b',
      '-C',
      '-W',
      '-w',
      '4000',
      '-S',
      'localhost',
      '-U',
      'sa',
      '-P',
      password,
      '-i',
      containerPath,
    ],
    {
      cwd: labDir,
      env: composeEnv,
      encoding: 'utf8',
      stdio: 'pipe',
    },
  );
  if (result.error) throw result.error;
  const combined = sanitize([result.stdout, result.stderr].filter(Boolean).join('\n'));
  if (combined) console.log(combined);
  if (result.status !== 0) {
    throw new Error(`SQL script failed (${containerPath}) with exit code ${result.status}`);
  }
  return combined;
}

function sqlQueryVersion() {
  const result = spawnSync(
    'docker',
    [
      'compose',
      '-f',
      composeFile,
      'exec',
      '-T',
      'sqlserver',
      '/opt/mssql-tools18/bin/sqlcmd',
      '-b',
      '-C',
      '-h',
      '-1',
      '-W',
      '-S',
      'localhost',
      '-U',
      'sa',
      '-P',
      password,
      '-Q',
      'SET NOCOUNT ON; SELECT LEFT(@@VERSION, CHARINDEX(CHAR(10), @@VERSION + CHAR(10)) - 1);',
    ],
    {
      cwd: labDir,
      env: composeEnv,
      encoding: 'utf8',
      stdio: 'pipe',
    },
  );
  if (result.error || result.status !== 0) return 'Microsoft SQL Server 2022 (Docker)';
  return sanitize(result.stdout).split('\n')[0] || 'Microsoft SQL Server 2022 (Docker)';
}

function listSqlFiles(subDir) {
  const full = path.join(labDir, subDir);
  return readdirSync(full, { withFileTypes: true })
    .filter((entry) => entry.isFile() && entry.name.endsWith('.sql'))
    .map((entry) => entry.name)
    .sort();
}

function runPipeline({ includeTests, includeCleanup }) {
  mkdirSync(outputDir, { recursive: true });
  composeRun(['up', '-d', '--build', '--wait']);

  const sqlServerVersion = sqlQueryVersion();
  const srcFiles = listSqlFiles('src');
  const setupAndDemo = srcFiles.filter((file) => !file.startsWith('09-'));
  const cleanupFiles = srcFiles.filter((file) => file.startsWith('09-'));
  const testFiles = listSqlFiles('tests');

  const logSections = [];
  const demoSections = [];
  const testSections = [];
  const stages = [];

  for (const file of setupAndDemo) {
    const label = `src/${file}`;
    console.log(`\n==> Running ${label}`);
    const out = sqlExecFile(`/opt/sqlfromhell-lab/src/${file}`);
    const block = `=== ${label} ===\n${out || '(no output)'}`;
    logSections.push(block);
    if (!file.startsWith('01-bootstrap')) demoSections.push(block);
    stages.push({ stage: label, kind: 'src', status: 'passed' });
  }

  if (includeTests) {
    for (const file of testFiles) {
      const label = `tests/${file}`;
      console.log(`\n==> Running ${label}`);
      const out = sqlExecFile(`/opt/sqlfromhell-lab/tests/${file}`);
      const block = `=== ${label} ===\n${out || '(no output)'}`;
      logSections.push(block);
      testSections.push(block);
      stages.push({ stage: label, kind: 'test', status: 'passed' });
    }
  }

  if (includeCleanup) {
    for (const file of cleanupFiles) {
      const label = `src/${file}`;
      console.log(`\n==> Running ${label}`);
      const out = sqlExecFile(`/opt/sqlfromhell-lab/src/${file}`);
      const block = `=== ${label} ===\n${out || '(no output)'}`;
      logSections.push(block);
      stages.push({ stage: label, kind: 'cleanup', status: 'passed' });
    }
  }

  writeFileSync(path.join(outputDir, 'demo.txt'), `${demoSections.join('\n\n')}\n`, 'utf8');
  if (includeTests) {
    writeFileSync(path.join(outputDir, 'tests.txt'), `${testSections.join('\n\n')}\n`, 'utf8');
    writeFileSync(path.join(outputDir, 'run.log'), `${logSections.join('\n\n')}\n`, 'utf8');
    const summary = {
      lab: labSlug,
      containerImage: 'mcr.microsoft.com/mssql/server:2022-latest',
      sqlServerVersion,
      executedAt: new Date().toISOString(),
      status: 'passed',
      stages,
    };
    writeFileSync(path.join(outputDir, 'summary.json'), `${JSON.stringify(summary, null, 2)}\n`, 'utf8');
  }

  console.log(`\nPASS: Lab "${labSlug}" completed (${stages.length} stages). Evidence saved in output/.`);
}

if (action === 'up') {
  composeRun(['up', '-d', '--build', '--wait']);
} else if (action === 'run') {
  runPipeline({ includeTests: false, includeCleanup: false });
} else if (action === 'test') {
  runPipeline({ includeTests: true, includeCleanup: true });
} else if (action === 'down') {
  composeRun(['down', '-v']);
} else {
  console.error('Usage: node run.mjs <up|run|test|down>');
  process.exit(2);
}
