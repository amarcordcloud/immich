<script lang="ts">
  import { SOURCE_CODE_URL, UPSTREAM_PROJECT_URL } from '#lib/constants.ts';
  import FormatMessage from '#lib/elements/FormatMessage.svelte';
  import { Link, Text } from '@immich/ui';
  import { t } from 'svelte-i18n';
</script>

<Text size="small" color="muted">
  <FormatMessage key="based_on_immich">
    {#snippet children({ message })}
      <Link href={UPSTREAM_PROJECT_URL}>{message}</Link>
    {/snippet}
  </FormatMessage>
  <Link href={SOURCE_CODE_URL}>{$t('source')}</Link>
</Text>
