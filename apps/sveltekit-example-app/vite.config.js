import adapter from '@sveltejs/adapter-node'
import { sveltekit } from '@sveltejs/kit/vite'
import { svelteDevtools } from '@sveltejs/vite-devtools-svelte'
import tailwindcss from '@tailwindcss/vite'
import { defineConfig, mergeConfig } from 'vite'

import { defineTestConfig } from '@toolchain/vitest'

import packageJson from './package.json' with { type: 'json' }

const config = mergeConfig(
  defineTestConfig(packageJson),
  defineConfig({
    devtools: {
      apply: 'serve',
      clientAuth: true,
    },
    plugins: [
      svelteDevtools(),
      sveltekit({
        adapter: adapter(),
        compilerOptions: {
          // Force runes mode for the project, except for libraries. Can be removed in svelte 6.
          experimental: { async: true },
          runes: ({ filename }) =>
            filename.split(/[/\\]/).includes('node_modules') ? undefined : true,
        },
        experimental: {
          forkPreloads: true,
          remoteFunctions: true,
        },
      }),
      tailwindcss(),
    ],
  }),
)

export default config
