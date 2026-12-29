<script lang="ts">
  import type { ComponentProps } from 'svelte'

  import { LinkPreview as HoverCardPrimitive } from 'bits-ui'

  import { type WithoutChildrenOrChild, cn } from '#lib/utils.js'

  import HoverCardPortal from './hover-card-portal.svelte'

  let {
    align = 'center',
    class: className,
    portalProps,
    ref = $bindable(null),
    side = 'bottom',
    sideOffset = 4,
    ...restProps
  }: HoverCardPrimitive.ContentProps & {
    portalProps?: WithoutChildrenOrChild<ComponentProps<typeof HoverCardPortal>>
  } = $props()
</script>

<HoverCardPortal {...portalProps}>
  <HoverCardPrimitive.Content
    class={cn(
      'data-open:animate-in data-closed:animate-out data-closed:fade-out-0 data-open:fade-in-0 data-closed:zoom-out-95 data-open:zoom-in-95 data-[side=bottom]:slide-in-from-top-2 data-[side=left]:slide-in-from-right-2 data-[side=right]:slide-in-from-left-2 data-[side=top]:slide-in-from-bottom-2 ring-foreground/10 bg-popover text-popover-foreground z-50 w-64 origin-(--bits-link-preview-content-transform-origin) rounded-lg p-2.5 text-sm shadow-md ring-1 outline-hidden duration-100',
      className,
    )}
    {align}
    data-slot="hover-card-content"
    {side}
    {sideOffset}
    bind:ref
    {...restProps} />
</HoverCardPortal>
