#!/usr/bin/env node
// PreToolUse hook: asks the user to confirm two kinds of actions the skills only describe in prose:
// - applying Seed4J modules, which must follow a validated plan;
// - editing the quality gates (architecture tests, Checkstyle, coverage thresholds).
// It never denies and never approves: without a match it stays silent and the normal permission flow applies.

import { existsSync, readFileSync } from 'node:fs';
import { basename } from 'node:path';

const GATE_FILES = new Set(['HexagonalArchTest.java', 'HexagonalArchTest.spec.ts', 'checkstyle.xml']);

// Lines carrying a coverage or test-skipping setting, by build file.
const GATE_LINES = {
  'pom.xml': /MISSEDCOUNT|COVEREDRATIO|<(maximum|minimum)>|<haltOnFailure>|<(skip|skipTests|skipITs|jacoco\.skip|checkstyle\.skip|maven\.test\.skip)>/,
  'build.gradle': /violationRules|MISSEDCOUNT|COVEREDRATIO|\b(maximum|minimum)\s*=/,
  'build.gradle.kts': /violationRules|MISSEDCOUNT|COVEREDRATIO|\b(maximum|minimum)\s*=/,
  'vitest.config.ts': /thresholds|perFile|autoUpdate|\b100:|\b(statements|branches|functions|lines):/,
};

const ask = reason => {
  process.stdout.write(
    JSON.stringify({ hookSpecificOutput: { hookEventName: 'PreToolUse', permissionDecision: 'ask', permissionDecisionReason: reason } }),
  );
};

const appliesModules = command =>
  command
    .replace(/\\\r?\n/g, ' ')
    .split(/&&|\|\||[;|\n]/)
    .some(part => /(^|[\s/"'(])seed4j(\s+--debug)?\s+apply(-set)?(\s|$)/.test(part) && !/\s(--plan|--help|-h)(\s|$|["')])/.test(part));

const gateLines = (text, pattern) =>
  text
    .split('\n')
    .map(line => line.trim())
    .filter(line => pattern.test(line))
    .join('\n');

const changesGate = (tool, input, path) => {
  if (!existsSync(path)) return false;
  const name = basename(path);
  if (GATE_FILES.has(name)) return true;
  const pattern = GATE_LINES[name];
  if (!pattern) return false;
  const [before, after] =
    tool === 'Write' ? [readFileSync(path, 'utf8'), input.content ?? ''] : [input.old_string ?? '', input.new_string ?? ''];
  return gateLines(before, pattern) !== gateLines(after, pattern);
};

const main = () => {
  const { tool_name: tool, tool_input: input = {} } = JSON.parse(readFileSync(0, 'utf8'));
  if (tool === 'Bash' && appliesModules(input.command ?? '')) {
    ask('Seed4J modules are about to be applied. Confirm that you validated the plan (modules, choices, parameters).');
    return;
  }
  if (tool === 'Edit' || tool === 'Write') {
    const path = (input.file_path ?? '').replaceAll('\\', '/');
    if (changesGate(tool, input, path)) {
      ask(`${basename(path)} holds a quality gate (architecture, style or coverage). Confirm this change: fix the code, not the check.`);
    }
  }
};

try {
  main();
} catch (error) {
  // A broken guard must not block the user: report on stderr and let the normal permission flow apply.
  process.stderr.write(`[seed4j] guard skipped: ${error.message}\n`);
}
