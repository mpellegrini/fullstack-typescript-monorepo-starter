import adapter from '@sveltejs/adapter-auto'
import { sveltekit } from '@sveltejs/kit/vite'
import tailwindcss from '@tailwindcss/vite'
import { defineConfig, mergeConfig } from 'vite'

import { defineTestConfig } from '@toolchain/vitest'

import packageJson from './package.json' with { type: 'json' }

const config = mergeConfig(
  defineTestConfig(packageJson),
  defineConfig({
    plugins: [
      sveltekit({
        adapter: adapter(),
      }),
      tailwindcss(),
    ],
  }),
)

export default config
