<script lang="ts">
  import { ScrollArea as ScrollAreaPrimitive } from 'bits-ui'

  import { type WithoutChild, cn } from '#lib/utils.js'

  import Scrollbar from './scroll-area-scrollbar.svelte'

  let {
    children,
    class: className,
    orientation = 'vertical',
    ref = $bindable(null),
    scrollbarXClasses = '',
    scrollbarYClasses = '',
    viewportRef = $bindable(null),
    ...restProps
  }: WithoutChild<ScrollAreaPrimitive.RootProps> & {
    orientation?: undefined | 'both' | 'horizontal' | 'vertical'
    scrollbarXClasses?: string | undefined
    scrollbarYClasses?: string | undefined
    viewportRef?: HTMLElement | null
  } = $props()
</script>

<ScrollAreaPrimitive.Root
  class={cn('relative', className)}
  data-slot="scroll-area"
  bind:ref
  {...restProps}>
  <ScrollAreaPrimitive.Viewport
    class="focus-visible:ring-ring/50 size-full rounded-[inherit] transition-[color,box-shadow] outline-none focus-visible:ring-[3px] focus-visible:outline-1"
    data-slot="scroll-area-viewport"
    bind:ref={viewportRef}>
    {@render children?.()}
  </ScrollAreaPrimitive.Viewport>
  {#if orientation === 'vertical' || orientation === 'both'}
    <Scrollbar class={scrollbarYClasses} orientation="vertical" />
  {/if}
  {#if orientation === 'horizontal' || orientation === 'both'}
    <Scrollbar class={scrollbarXClasses} orientation="horizontal" />
  {/if}
  <ScrollAreaPrimitive.Corner />
</ScrollAreaPrimitive.Root>
