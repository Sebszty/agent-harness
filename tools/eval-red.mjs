#!/usr/bin/env node
// A new eval case must fail without the change it guards: a case that passes anyway stays green when the change is
// reverted, so it proves nothing. This copies <base> to a temp folder, lays the current cases folder (evals/) over it,
// runs there every case whose id <base>'s cases file does not have, and fails when one passes.
//   node tools/eval-red.mjs [--base <ref>] [--cases evals/harness.jsonl]
// --base defaults to the merge base of HEAD and main. A new case for behaviour the base already has carries
// "pins": "existing" and is skipped. The copy is not a git repository.
// Exit 0: every new case fails on the base, or none is new. 1: a new case passes on the base. 2: usage or git error.
import { spawnSync } from 'node:child_process';
import { cpSync, mkdtempSync, rmSync, writeFileSync, readFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const args = process.argv.slice(2);
const opt = (n, d) => { const i = args.indexOf(n); return i >= 0 ? args[i + 1] : d; };
const git = (a, o = {}) => spawnSync('git', a, { encoding: 'utf8', maxBuffer: 256 << 20, ...o });
const stop = (msg) => { console.error(msg); process.exit(2); };
const parse = (text) => text.split('\n').flatMap((l) => { try { const c = JSON.parse(l); return c?.id ? [c] : []; } catch { return []; } });

const casesFile = opt('--cases', 'evals/harness.jsonl');
const ref = opt('--base') ?? git(['merge-base', 'HEAD', 'main']).stdout.trim();
const base = ref ? git(['rev-parse', '--verify', '-q', `${ref}^{commit}`]).stdout.trim() : '';
if (!base) stop(`eval-red: no base commit (${ref || 'no merge base with main'}); pass --base <ref>`);
const old = new Set(parse(git(['show', `${base}:${casesFile}`]).stdout ?? '').map((c) => c.id));
const fresh = parse(readFileSync(casesFile, 'utf8')).filter((c) => !old.has(c.id) && c.pins !== 'existing');
if (!fresh.length) { console.log(`eval-red: no new case since ${base.slice(0, 7)}`); process.exit(0); }

const tmp = mkdtempSync(join(tmpdir(), 'eval-red-'));
try {
  const tar = git(['archive', base], { encoding: 'buffer' });
  if (tar.status !== 0 || spawnSync('tar', ['-x', '-C', tmp], { input: tar.stdout }).status !== 0) stop(`eval-red: cannot copy ${base}`);
  cpSync(dirname(casesFile), join(tmp, dirname(casesFile)), { recursive: true });
  const only = join(tmp, dirname(casesFile), '.eval-red.jsonl');
  writeFileSync(only, fresh.map((c) => JSON.stringify(c)).join('\n') + '\n');
  const run = spawnSync(process.execPath, [join(dirname(fileURLToPath(import.meta.url)), 'eval.mjs'), only, '--out', join(tmp, '.eval-red.json')], { cwd: tmp, encoding: 'utf8', maxBuffer: 64 << 20 });
  const green = [...(run.stdout ?? '').matchAll(/^PASS (\S+)/gm)].map((m) => m[1]);
  for (const id of green) console.log(`NOT RED ${id}: passes on ${base.slice(0, 7)} without the change (fix the case, or mark it "pins": "existing")`);
  console.log(`eval-red: ${fresh.length - green.length}/${fresh.length} new cases fail on ${base.slice(0, 7)}`);
  process.exitCode = green.length ? 1 : 0;
} finally { rmSync(tmp, { recursive: true, force: true }); }
