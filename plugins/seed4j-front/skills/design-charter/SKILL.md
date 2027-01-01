---
name: design-charter
description: Define or apply a visual identity in a Seed4J project - design tokens, light and dark themes, base components, contrast checks. Use when the user mentions a brand, a style guide, colors, a theme, or wants screens to look consistent.
---

# Skill: visual identity as tokens

The identity lives in versioned tokens. Components use their names, never their values.

Read [`references/tikui-tokens.md`](references/tikui-tokens.md) before writing files.

## 1. Check the style library

- `tikui` is applied: continue.
- No style library: propose `tikui` through the `seed4j` skill, then continue.
- Another library is in place (Tailwind, a company library...): keep it. Use steps 2, 3 and 5, and feed the tokens into that library's own theme instead of step 4.

## 2. Collect the identity

Use what the user provides: style guide, existing site, screenshots, logo. Otherwise ask, in one message: main color, mood in three words, font, density, dark theme or not, existing constraints.

Don't guess an exact brand color from a screenshot: give the value you read and ask for confirmation.

## 3. Propose and get it validated

Show a short proposal and wait for the user's validation:

- primitives (raw palette, spacing, radius) and the semantic roles mapped to them;
- both themes, with the contrast of each text pair;
- a sample with a title, a paragraph, a form with an error, and primary and secondary buttons;
- the font, its license and how it is loaded.

If a brand color fails the contrast minimum, say so and offer a close shade for text and buttons. Keep the exact color for the logo.

## 4. Implement

1. Copy the files of `${CLAUDE_PLUGIN_ROOT}/skills/design-charter/assets/` to `design/` in the project, and replace the sample values with the validated ones. Never overwrite an existing `design/` file without asking.
2. Write `design/charter.md`: intent, role of each token, do and don't, tone of the interface texts.
3. Wire the generation as described in the reference, then run it.
4. Adapt Tikui's existing components. Add a component only when a screen needs it.

## 5. Check

- `npm run check:contrast` passes in both themes.
- Stylelint rejects hard-coded colors outside the token directory.
- Look at the pattern library and one real screen, in light and dark themes and on a narrow width.

Report the tokens changed, the contrast results, and any deviation from the identity the user provided.
