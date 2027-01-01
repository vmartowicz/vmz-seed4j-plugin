#!/usr/bin/env node
// Checks the WCAG AA contrast of the pairs listed in design/contrast.json, in light and dark themes.
// Usage: node design/check-contrast.mjs [design directory]

import { readFileSync } from 'node:fs';
import { join } from 'node:path';

const MINIMUM = { text: 4.5, large: 3, ui: 3 };
const design = process.argv[2] ?? 'design';
const read = path => JSON.parse(readFileSync(join(design, path), 'utf8'));

const flatten = (node, path = [], tokens = {}) => {
  for (const [key, value] of Object.entries(node)) {
    if (key.startsWith('$') || value === null || typeof value !== 'object') continue;
    if ('$value' in value) tokens[[...path, key].join('.')] = value.$value;
    else flatten(value, [...path, key], tokens);
  }
  return tokens;
};

const resolve = (tokens, name, seen = []) => {
  if (seen.includes(name)) throw new Error(`Circular alias: ${[...seen, name].join(' -> ')}`);
  const value = tokens[name];
  if (value === undefined) throw new Error(`Unknown token: ${name}`);
  const alias = typeof value === 'string' && value.match(/^\{(.+)\}$/)?.[1];
  if (alias) return resolve(tokens, alias, [...seen, name]);
  const hex = typeof value === 'string' ? value : value.hex;
  if (!/^#[0-9a-f]{6}$/i.test(hex ?? '')) throw new Error(`${name} needs an opaque six-digit hex value`);
  return hex;
};

const luminance = hex => {
  const [red, green, blue] = [1, 3, 5]
    .map(start => parseInt(hex.slice(start, start + 2), 16) / 255)
    .map(channel => (channel <= 0.04045 ? channel / 12.92 : ((channel + 0.055) / 1.055) ** 2.4));
  return 0.2126 * red + 0.7152 * green + 0.0722 * blue;
};

const contrast = (first, second) => {
  const [light, dark] = [luminance(first), luminance(second)].sort((a, b) => b - a);
  return (light + 0.05) / (dark + 0.05);
};

let failures = 0;
const primitives = flatten(read('tokens/primitive.tokens.json'));
const light = flatten(read('tokens/light.tokens.json'));
const themes = { light, dark: { ...light, ...flatten(read('tokens/dark.tokens.json')) } };

for (const [theme, semantics] of Object.entries(themes)) {
  const tokens = { ...primitives, ...semantics };
  for (const { foreground, background, use } of read('contrast.json')) {
    const minimum = MINIMUM[use];
    if (!minimum) throw new Error(`Unknown use "${use}": expected ${Object.keys(MINIMUM).join(', ')}`);
    const ratio = contrast(resolve(tokens, foreground), resolve(tokens, background));
    const valid = ratio >= minimum;
    if (!valid) failures += 1;
    console.log(`${valid ? 'ok  ' : 'FAIL'} ${theme}: ${foreground} on ${background} ${ratio.toFixed(2)} (minimum ${minimum})`);
  }
}
process.exit(failures > 0 ? 1 : 0);
