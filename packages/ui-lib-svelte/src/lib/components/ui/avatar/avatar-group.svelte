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
  class={cn(
    'group/avatar-group *:data-[slot=avatar]:ring-background flex -space-x-2 *:data-[slot=avatar]:ring-2',
    className,
  )}
  data-slot="avatar-group"
  {...restProps}>
  {@render children?.()}
</div>
