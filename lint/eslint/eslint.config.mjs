// The TypeScript / JavaScript quality profile: ESLint's and typescript-eslint's recommended rules, no type information.
// scripts/check-lint.sh copies this file next to the pinned node_modules and runs it on a clean copy of the repository.
import js from '@eslint/js';
import reactHooks from 'eslint-plugin-react-hooks';
import globals from 'globals';
import tseslint from 'typescript-eslint';

const miniProgram = { wx: 'readonly', App: 'readonly', Page: 'readonly', Component: 'readonly', Behavior: 'readonly', getApp: 'readonly', getCurrentPages: 'readonly' };

export default [
  { ignores: ['**/node_modules/**', '**/build/**', '**/*.d.ts'] },
  { files: ['**/*.{js,mjs,cjs,ts,tsx}'], ...js.configs.recommended },
  {
    files: ['**/*.{js,mjs,cjs}'],
    languageOptions: { ecmaVersion: 'latest', globals: { ...globals.node, ...globals.browser } },
  },
  { files: ['**/*.js'], languageOptions: { sourceType: 'commonjs' } },
  // The React Native package and its example's entry file are ES modules.
  { files: ['CrossPlatform/react-native-cylplaceholder/{test,example}/**/*.js'], languageOptions: { sourceType: 'module' } },
  { files: ['CrossPlatform/react-native-cylplaceholder/**/*.{ts,tsx}'], plugins: { 'react-hooks': reactHooks }, rules: reactHooks.configs.recommended.rules },
  { files: ['CrossPlatform/wechat-miniprogram-cylplaceholder/{src,example,scripts}/**/*.js'], languageOptions: { globals: miniProgram } },
  ...tseslint.configs.recommended.map((config) => ({ ...config, files: ['**/*.{ts,tsx}'] })),
];
