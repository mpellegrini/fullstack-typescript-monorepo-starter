<script lang="ts">
  import ChevronUpIcon from '@lucide/svelte/icons/chevron-up'
  import { Select as SelectPrimitive } from 'bits-ui'

  import { type WithoutChildrenOrChild, cn } from '#lib/utils.js'

  let {
    class: className,
    ref = $bindable(null),
    ...restProps
  }: WithoutChildrenOrChild<SelectPrimitive.ScrollUpButtonProps> = $props()
</script>

<SelectPrimitive.ScrollUpButton
  class={cn(
    "bg-popover z-10 flex cursor-default items-center justify-center py-1 [&_svg:not([class*='size-'])]:size-4",
    className,
  )}
  data-slot="select-scroll-up-button"
  bind:ref
  {...restProps}>
  <ChevronUpIcon />
</SelectPrimitive.ScrollUpButton>
