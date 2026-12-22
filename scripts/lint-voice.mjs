#!/usr/bin/env node
/**
 * Zero-token voice & brand linter for Black Monolith Interactive copy.
 * Implements the measurable rules from the `black-monolith-voice` skill and
 * `black-monolith-brand` links table.
 *
 * Usage:
 *   node scripts/lint-voice.mjs [--strict] [file-or-dir ...]
 * Defaults to scanning `src/content/blog` for `*.mdx` in the current repo.
 */
import fs from 'node:fs';
import path from 'node:path';

const BANNED_HYPE_RE = /\b(excited to announce|game-changing|revolutionary|leverage|unlock|dive in|delve)\b/gi;
const US_SPELLING_RE = /\b(color|colors|colored|coloring|optimize|optimized|optimizing|behavior|behaviors|gray|center|centered)\b/gi;
const HASHTAG_RE = /(?:^|\s)#[a-zA-Z][a-zA-Z0-9_]+\b/g;
const EMOJI_RE = /\p{Extended_Pictographic}/gu;
const HANDLE_RE = /@(?:blackmonolith|blkmonolith)[a-zA-Z0-9_.]*/gi;
const ALLOWED_HANDLES = new Set([
  '@blkmonolith.bsky.social',
  '@blackmonolith_',
  '@BlackMonolithInteractive',
  '@blackmonolithinteractive',
]);
const HEX_COLOR_RE = /^#(?:[0-9a-fA-F]{3}|[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$/;

const argv = process.argv.slice(2);
const strict = argv.includes('--strict');
const targets = argv.filter((a) => !a.startsWith('--'));
const roots = targets.length > 0 ? targets : [path.join(process.cwd(), 'src', 'content', 'blog')];

function collectFiles(entry, out = []) {
  if (!fs.existsSync(entry)) return out;
  const st = fs.statSync(entry);
  if (st.isFile()) {
    if (/\.(mdx|md)$/i.test(entry)) out.push(entry);
    return out;
  }
  for (const d of fs.readdirSync(entry, { withFileTypes: true })) {
    if (d.name === 'node_modules' || d.name === '.git' || d.name === 'dist') continue;
    const full = path.join(entry, d.name);
    if (d.isDirectory()) collectFiles(full, out);
    else if (d.isFile() && (/\.mdx$/i.test(d.name) || /^copy\.md$/i.test(d.name))) out.push(full);
  }
  return out;
}

function stripFrontmatter(src) {
  return src.replace(/^---[\s\S]*?---\r?\n/, '');
}

function extractProse(filePath, raw) {
  const isMdx = /\.mdx$/i.test(filePath);
  let text = stripFrontmatter(raw);

  if (!isMdx) {
    // Marketing copy.md: ignore status/tracking footer and keep ```text blocks
    text = text.replace(/\r?\n##\s+Published Status[\s\S]*$/i, '');
    // Strip non-text fenced blocks, unwrap ```text blocks
    text = text.replace(/```(?!text\b)[a-zA-Z0-9_-]*\r?\n[\s\S]*?```/gi, '');
    text = text.replace(/```text\r?\n([\s\S]*?)```/gi, '$1');
  } else {
    // MDX devlog posts: strip all fenced code blocks & import statements
    text = text.replace(/```[\s\S]*?```/g, '');
    text = text.replace(/^\s*import\s+.*$/gm, '');
  }

  // Strip inline code, HTML/JSX tags, URLs, and markdown heading hashes
  text = text.replace(/`[^`]*`/g, ' ');
  text = text.replace(/<[^>]+>/g, ' ');
  text = text.replace(/https?:\/\/[^\s)>]+/g, ' ');
  text = text.replace(/^#{1,6}\s+/gm, '');
  return { isMdx, prose: text };
}

function findMatches(re, str) {
  re.lastIndex = 0;
  return [...str.matchAll(re)].map((m) => m[0].trim());
}

const files = [];
for (const r of roots) collectFiles(path.resolve(r), files);

if (files.length === 0) {
  console.log('[lint-voice] No target .mdx / copy.md files found.');
  process.exit(0);
}

let errorCount = 0;
let warnCount = 0;

for (const file of files) {
  const raw = fs.readFileSync(file, 'utf8');
  const rel = path.relative(process.cwd(), file).replace(/\\/g, '/');
  const { isMdx, prose } = extractProse(file, raw);
  const errors = [];
  const warnings = [];

  const hype = [...new Set(findMatches(BANNED_HYPE_RE, prose).map((w) => w.toLowerCase()))];
  if (hype.length > 0) errors.push(`banned marketing word(s): ${hype.join(', ')}`);

  const us = [...new Set(findMatches(US_SPELLING_RE, prose).map((w) => w.toLowerCase()))];
  if (us.length > 0) errors.push(`US spelling leak(s): ${us.join(', ')}`);

  const emojis = findMatches(EMOJI_RE, prose);
  if (emojis.length > 0) errors.push(`emoji detected (${emojis.length}): ${[...new Set(emojis)].join(' ')}`);

  if (isMdx) {
    const tags = findMatches(HASHTAG_RE, prose).filter((t) => !HEX_COLOR_RE.test(t));
    if (tags.length > 0) errors.push(`hashtag(s) detected: ${[...new Set(tags)].join(', ')}`);
  }

  const excl = (prose.match(/!/g) || []).length;
  if (excl > 1) errors.push(`${excl} exclamation marks in body (max 1)`);

  // Check Black Monolith handles across raw file (including headings/copy)
  const handles = findMatches(HANDLE_RE, raw);
  const badHandles = [...new Set(handles.filter((h) => !ALLOWED_HANDLES.has(h)))];
  if (badHandles.length > 0) errors.push(`non-canonical handle(s): ${badHandles.join(', ')}`);

  if (isMdx) {
    const emdashes = (prose.match(/\u2014/g) || []).length;
    if (emdashes > 2) warnings.push(`${emdashes} em-dashes in prose (target <= 2)`);

    const words = prose.trim().split(/\s+/).filter(Boolean).length;
    if (words < 700 || words > 1600) {
      warnings.push(`word count ${words} outside typical 800-1,200 target band`);
    }
  }

  if (errors.length === 0 && warnings.length === 0) {
    console.log(`  [PASS] ${rel}`);
  } else {
    if (errors.length > 0) {
      errorCount += errors.length;
      console.error(`  [FAIL] ${rel}: ${errors.join(' | ')}`);
    } else {
      console.log(`  [WARN] ${rel}: ${warnings.join(' | ')}`);
    }
    if (errors.length > 0 && warnings.length > 0) {
      console.log(`         warn: ${warnings.join(' | ')}`);
    }
    warnCount += warnings.length;
  }
}

console.log(`[lint-voice] Checked ${files.length} file(s): ${errorCount} error(s), ${warnCount} warning(s)${strict ? ' (--strict)' : ''}`);
if (errorCount > 0 || (strict && warnCount > 0)) {
  process.exit(1);
}
