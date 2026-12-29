<script lang="ts">
  import '../app.css'

  import favicon from '#lib/assets/favicon.svg'

  import type { LayoutProps } from './$types.js'

  const { children }: LayoutProps = $props()
</script>

<svelte:head>
  <link href={favicon} rel="icon" />
</svelte:head>

{@render children()}
