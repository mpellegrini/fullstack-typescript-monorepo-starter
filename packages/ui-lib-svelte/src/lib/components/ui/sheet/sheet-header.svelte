<script lang="ts">
  import type { HTMLAttributes } from 'svelte/elements'

  import { type WithElementRef, cn } from '#lib/utils.js'

  let {
    children,
    class: className,
    ref = $bindable(null),
    ...restProps
  }: WithElementRef<HTMLAttributes<HTMLDivElement>> = $props()
</script>

<div
  bind:this={ref}
  class={cn('flex flex-col gap-0.5 p-4', className)}
  data-slot="sheet-header"
  {...restProps}>
  {@render children?.()}
</div>
