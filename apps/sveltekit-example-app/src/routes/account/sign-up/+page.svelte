<script lang="ts">
  import * as Schema from 'effect/Schema'
  import { untrack } from 'svelte'
  import { fromAction } from 'svelte/attachments'
  import SuperDebug, { superForm } from 'sveltekit-superforms'
  import { standardClient } from 'sveltekit-superforms/adapters'

  import { SignUpFormSchema } from '#lib/schemas/index.js'

  import type { PageProps } from './$types.js'

  const { data }: PageProps = $props()

  const form = superForm(
    untrack(() => data.form),
    {
      validationMethod: 'auto',
      validators: standardClient(Schema.toStandardSchemaV1(SignUpFormSchema)),
    },
  )
  const { allErrors, constraints, enhance, errors, form: formData, message } = form
</script>

<div class="bg-muted flex min-h-screen items-center justify-center">
  <div class="bg-card text-card-foreground w-full max-w-md rounded-lg p-8 shadow-md">
    <h2 class="mb-6 text-center text-2xl font-bold">Create Your Account</h2>
    {#if $message}<h3 class="text-lg">{$message}</h3>{/if}

    <form class="space-y-6" {@attach fromAction(enhance)} method="POST" novalidate>
      <div>
        <label class="block" for="username">Email</label>
        <div class="mt-2">
          <input
            name="username"
            aria-invalid={$errors.username ? 'true' : undefined}
            data-invalid={$errors.username ? 'true' : undefined}
            type="email"
            bind:value={$formData.username}
            {...$constraints.username}
            class="block w-full border py-1.5" />

          {#if $errors.username}<span class="text-red-500">{$errors.username}</span>{/if}
        </div>
      </div>
      <div>
        <label class="block" for="password">Password</label>
        <div class="mt-2">
          <input
            name="password"
            aria-invalid={$errors.password ? 'true' : undefined}
            data-invalid={$errors.password ? 'true' : undefined}
            type="password"
            bind:value={$formData.password}
            {...$constraints.password}
            class="block w-full border py-1.5" />
          {#if $errors.password}<span class="text-red-500">{$errors.password}</span>{/if}
        </div>
      </div>
      <div>
        <label for="confirmPassword">Confirm Password</label>
        <div class="mt-2">
          <input
            name="confirmPassword"
            aria-invalid={$errors.confirmPassword ? 'true' : undefined}
            data-invalid={$errors.confirmPassword ? 'true' : undefined}
            type="password"
            bind:value={$formData.confirmPassword}
            {...$constraints.confirmPassword}
            class="block w-full border py-1.5" />
          {#if $errors.confirmPassword}<span class="text-red-500">
              {$errors.confirmPassword}
            </span>{/if}
        </div>
      </div>

      <button
        class="focus:ring-opacity-50 w-full rounded-md bg-blue-500 px-4 py-2 text-white hover:bg-blue-600 focus:ring-2 focus:ring-blue-500 focus:outline-none"
        disabled={$allErrors.length > 0}
        type="submit">
        Sign Up
      </button>
    </form>
    <div class="pt-10">
      <SuperDebug collapsible={true} data={$formData} />
    </div>
  </div>
</div>
