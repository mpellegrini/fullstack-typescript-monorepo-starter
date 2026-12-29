<script lang="ts">
  import '../app.css'
  import { Toaster } from '@packages/ui-lib-svelte/components/ui/sonner'

  import favicon from '#lib/assets/favicon.svg'

  import type { LayoutProps } from './$types.js'

  const { children }: LayoutProps = $props()
</script>

<svelte:head>
  <link href={favicon} rel="icon" />
</svelte:head>

<Toaster position="top-center" />
{@render children()}
