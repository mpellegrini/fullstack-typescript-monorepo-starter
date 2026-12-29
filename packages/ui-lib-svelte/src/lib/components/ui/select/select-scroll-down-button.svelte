<script lang="ts">
  import ChevronDownIcon from '@lucide/svelte/icons/chevron-down'
  import { Select as SelectPrimitive } from 'bits-ui'

  import { type WithoutChildrenOrChild, cn } from '#lib/utils.js'

  let {
    class: className,
    ref = $bindable(null),
    ...restProps
  }: WithoutChildrenOrChild<SelectPrimitive.ScrollDownButtonProps> = $props()
</script>

<SelectPrimitive.ScrollDownButton
  class={cn(
    "bg-popover z-10 flex cursor-default items-center justify-center py-1 [&_svg:not([class*='size-'])]:size-4",
    className,
  )}
  data-slot="select-scroll-down-button"
  bind:ref
  {...restProps}>
  <ChevronDownIcon />
</SelectPrimitive.ScrollDownButton>
