// Generates src/main/style/token/_brand.scss from design/tokens. Run with: npm run build:tokens
import { readFile, writeFile } from 'node:fs/promises';
import StyleDictionary from 'style-dictionary';

const OUTPUT = 'src/main/style/token/_brand.scss';

const variables = async (sources, destination) => {
  const dictionary = new StyleDictionary({
    log: { verbosity: 'silent' },
    include: ['design/tokens/primitive.tokens.json'],
    source: sources,
    platforms: {
      css: {
        transformGroup: 'css',
        buildPath: 'target/tokens/',
        files: [
          {
            destination,
            format: 'css/variables',
            // Primitives feed the semantic tokens, they are not exposed to components.
            filter: token => !token.filePath.endsWith('primitive.tokens.json'),
            options: { showFileHeader: false },
          },
        ],
      },
    },
  });
  await dictionary.buildAllPlatforms();
  return (await readFile(`target/tokens/${destination}`, 'utf8')).trim();
};

const light = await variables(['design/tokens/light.tokens.json'], 'light.css');
const dark = await variables(['design/tokens/dark.tokens.json'], 'dark.css');
const nested = dark.replace(/^/gm, '  ');

await writeFile(OUTPUT, `// Generated from design/tokens by build-tokens.mjs. Do not edit.\n${light}\n\n@media (prefers-color-scheme: dark) {\n${nested}\n}\n`);
console.log(`${OUTPUT} generated`);
