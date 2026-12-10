// End-of-pass check of the memory bank. Prints only the anomalies, then one summary line.
// Exit code 1 if any anomaly is found. Run from anywhere: node .claude/skills/memory-bank-sync/check.mjs
import { execSync } from 'node:child_process';
import { existsSync, readdirSync, readFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '..', '..', '..');
const VAULT = join(ROOT, '.obsidian_vault');
const BANK = join(VAULT, '_memory_bank');

// Caps. `lines` and `bytes` bound a whole file; `row` bounds one table row of an index.
const CAPS = {
  'activeContext.md': { lines: 240, bytes: 12_000 },
  'progress.md': { lines: 600, bytes: 60_000, row: 800 },
  'productContext.md': { lines: 240, bytes: 10_000, row: 550 },
  'systemPatterns.md': { lines: 300, bytes: 14_000, row: 550 },
  'decisionLog.md': { lines: 500, bytes: 40_000, row: 400 },
};
const SHEET_CAP = { lines: 300, bytes: 24_000 };
const ROADMAP_CAP = { bytes: 80_000 };

// Paths cited in frozen bodies (ADR, release history) that never existed or were deleted.
// Correcting them would make the sentence around them false; they stay as they are.
const FROZEN_PATHS = new Set([
  'docs/lessons/flame_riverpod_sync.md', 'docs/lessons/state_immutability.md',
  'docs/implementation_plans/deck_merge_system.md', '.superpowers/sdd/progress.md', '../Prototypes/Web/',
  'cards.json', 'hero_cards.json', 'enemies.json', 'relics.json', 'events.json', 'forge_upgrades.json',
  'skills.json', 'skill_data.dart', 'skill_state.dart', 'skill_controller.dart',
  'tutorial_progress_service.dart',
  // Deleted in Nov.–Dec. 2026; the sheets cite them only to say they moved or left.
  'lib/ui/widgets/hud/intent_pips.dart', 'lib/ui/widgets/hud/signature_bar.dart',
  'test/widget/signature_bar_test.dart', 'assets/data/tier_frames.json',
]);

const problems = [];
const report = (where, what) => problems.push(`${where}: ${what}`);
const read = (p) => readFileSync(p, 'utf8').replace(/\r/g, '');
const rel = (p) => p.slice(ROOT.length + 1).replace(/\\/g, '/');
const mdFiles = (dir) => readdirSync(dir).filter((f) => f.endsWith('.md')).map((f) => join(dir, f));
const git = (cmd) => execSync(`git ${cmd}`, { cwd: ROOT, encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] }).trim();

function checkSize(path, cap) {
  const text = read(path);
  const lines = text.split('\n');
  const bytes = Buffer.byteLength(text);
  if (cap.lines && lines.length > cap.lines) report(rel(path), `${lines.length} lignes > ${cap.lines}`);
  if (cap.bytes && bytes > cap.bytes) report(rel(path), `${bytes} octets > ${cap.bytes}`);
  if (cap.row) {
    lines.forEach((l, i) => {
      if (l.startsWith('| ') && !l.startsWith('|:') && l.length > cap.row) {
        report(`${rel(path)}:${i + 1}`, `ligne de tableau de ${l.length} car. > ${cap.row}`);
      }
    });
  }
}

// 1. Caps.
for (const [name, cap] of Object.entries(CAPS)) checkSize(join(BANK, name), cap);
const sheets = ['_adr', '_rules', '_patterns'].flatMap((d) => mdFiles(join(VAULT, d)));
for (const s of sheets) checkSize(s, SHEET_CAP);
checkSize(join(ROOT, 'docs', 'ROADMAP.md'), ROADMAP_CAP);

// 2. Index <-> sheets bijection.
for (const [index, dir] of [['decisionLog.md', '_adr'], ['productContext.md', '_rules'], ['systemPatterns.md', '_patterns']]) {
  const text = read(join(BANK, index));
  const linked = new Set([...text.matchAll(new RegExp(`\\]\\(\\.\\./${dir}/([^)#]+)`, 'g'))].map((m) => decodeURI(m[1])));
  const onDisk = new Set(readdirSync(join(VAULT, dir)).filter((f) => f.endsWith('.md')));
  for (const f of onDisk) if (!linked.has(f)) report(index, `fiche sans ligne d'index : ${dir}/${f}`);
  for (const f of linked) if (!onDisk.has(f)) report(index, `ligne d'index sans fiche : ${dir}/${f}`);
}

// 3. ADR numbering: unique, sorted descending, no gap, as many as files.
{
  const text = read(join(BANK, 'decisionLog.md')).split('## Renum')[0];
  const nums = [...text.matchAll(/^\| `?ADR-(\d+)`? \|/gm)].map((m) => Number(m[1]));
  const adrFiles = readdirSync(join(VAULT, '_adr')).filter((f) => /^ADR-\d+/.test(f)).length;
  if (new Set(nums).size !== nums.length) report('decisionLog.md', 'numéros d\'ADR en double');
  if (nums.some((n, i) => i > 0 && n >= nums[i - 1])) report('decisionLog.md', 'index non trié par numéro décroissant');
  if (nums[0] !== nums.length || nums.length !== adrFiles) {
    report('decisionLog.md', `${nums.length} lignes, ADR max ${nums[0]}, ${adrFiles} fichiers : trou ou écart`);
  }
}

// 4. Every cited path resolves. Markdown link targets everywhere; backtick paths only in the
// living files — an ADR body is frozen, and the files it names may since have been deleted.
// A backtick path is checked only when it is complete: from the repo root, the vault, or `../`.
const EXT = /\.(dart|json|md|ya?ml|png|sh|mjs|js|html|css|py|txt|wav|mp3|aseprite|jsonl)$/;
const FROM_ROOT = /^(lib|test|assets|docs|tool|site|art_src|\.claude|\.github|\.obsidian_vault)\//;
const FROM_VAULT = /^_(memory_bank|adr|rules|patterns|archive)\//;
let checkedPaths = 0;
for (const file of [...mdFiles(BANK), ...sheets, join(ROOT, 'docs', 'ROADMAP.md')]) {
  const text = read(file);
  const here = dirname(file);
  const frozen = file.includes(`${join(VAULT, '_adr')}`);
  for (const m of text.matchAll(/\]\(([^)\s]+)\)/g)) {
    const target = m[1];
    if (/^(https?:|mailto:|#)/.test(target)) continue;
    if (target.startsWith('file:')) { report(rel(file), `lien absolu interdit : ${target}`); continue; }
    checkedPaths++;
    const path = decodeURI(target.split('#')[0]);
    if (!existsSync(resolve(here, path))) report(rel(file), `lien mort : ${target}`);
  }
  if (frozen) continue;
  for (const m of text.matchAll(/`([^`\s<>*]+)`/g)) {
    const p = m[1].replace(/:\d+(-\d+)?$/, '');
    if (!(EXT.test(p) || p.endsWith('/')) || /AAAA|<|\{/.test(p)) continue;
    const base = FROM_ROOT.test(p) ? ROOT : FROM_VAULT.test(p) ? VAULT : p.startsWith('../') ? here : null;
    if (!base || FROZEN_PATHS.has(p) || FROZEN_PATHS.has(p.split('/').filter(Boolean).pop())) continue;
    checkedPaths++;
    if (!existsSync(resolve(base, p))) report(rel(file), `chemin introuvable : \`${p}\``);
  }
}

// 5. Version: pubspec.yaml and the first patch note agree.
const pubspec = read(join(ROOT, 'pubspec.yaml')).match(/^version:\s*([0-9.]+)/m)?.[1];
const note = JSON.parse(read(join(ROOT, 'assets', 'data', 'patch_notes.json')))[0]?.version;
if (pubspec !== note) report('version', `pubspec.yaml ${pubspec} ≠ patch_notes.json ${note}`);

// 6. Dated metrics.
if (!/\*\*Vérifié le \d{4}-\d{2}-\d{2}\*\*/.test(read(join(BANK, 'progress.md')))) {
  report('progress.md', 'bloc de métriques sans **Vérifié le AAAA-MM-JJ**');
}

// 7. Sync anchor.
const anchor = read(join(BANK, 'activeContext.md')).match(/<!-- last-sync: (\d{4}-\d{2}-\d{2}) \| commit: ([0-9a-f]+) -->/);
let since = '?';
if (!anchor) report('activeContext.md', 'ancre last-sync absente de la première ligne');
else {
  try { since = git(`rev-list --count ${anchor[2]}..HEAD`); } catch { report('activeContext.md', `commit d'ancre inconnu : ${anchor[2]}`); }
}

for (const p of problems) console.log(`✗ ${p}`);
const bank = Object.keys(CAPS).map((n) => Buffer.byteLength(read(join(BANK, n)))).reduce((a, b) => a + b, 0);
console.log(`${problems.length ? '✗' : '✓'} ${problems.length} anomalie(s) · banque ${Math.round(bank / 1000)} Ko · ${sheets.length} fiches · ${checkedPaths} chemins vérifiés · version ${note} · ${since} commit(s) depuis l'ancre`);
process.exit(problems.length ? 1 : 0);
