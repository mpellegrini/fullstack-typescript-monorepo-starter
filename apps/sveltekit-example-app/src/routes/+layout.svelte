<script lang="ts">
  import '../app.css'
  import { ModeWatcher } from 'mode-watcher'

  import favicon from '#lib/assets/favicon.svg'

  import type { LayoutProps } from './$types.js'

  const { children }: LayoutProps = $props()
</script>

<svelte:head>
  <link href={favicon} rel="icon" />
</svelte:head>

<ModeWatcher />
{@render children()}
