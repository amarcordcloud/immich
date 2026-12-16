<script lang="ts">
  import UserPageLayout from '#lib/components/layouts/UserPageLayout.svelte';
  import UserAvatar from '#lib/components/shared-components/UserAvatar.svelte';
  import { authManager } from '#lib/managers/auth-manager.svelte.ts';
  import { handleBlockUser, handleReportUser } from '#lib/services/moderation.service.ts';
  import { type UserResponseDto } from '@immich/sdk';
  import { Button, Text } from '@immich/ui';
  import { mdiAccountCancelOutline, mdiFlagOutline } from '@mdi/js';
  import { sortBy } from 'lodash-es';
  import { t } from 'svelte-i18n';
  import type { PageData } from './$types';

  type Props = {
    data: PageData;
  };

  let { data }: Props = $props();

  // Blocked in this session: hidden right away, the next load drops them for good.
  let blockedIds = $state<string[]>([]);

  const contacts = $derived(
    sortBy(
      data.users.filter((user) => user.id !== authManager.user.id && !blockedIds.includes(user.id)),
      [(user) => user.name.toLowerCase(), (user) => user.email.toLowerCase()],
    ),
  );

  const block = async (user: UserResponseDto) => {
    if (await handleBlockUser(user)) {
      blockedIds = [...blockedIds, user.id];
    }
  };
</script>

<UserPageLayout title={data.meta.title}>
  <Text color="muted" size="small" class="mb-4">{$t('contacts_subtitle')}</Text>

  {#if contacts.length === 0}
    <Text color="muted" class="py-6">{$t('contacts_empty')}</Text>
  {:else}
    <div class="flex flex-col divide-y divide-gray-200 dark:divide-gray-700">
      {#each contacts as user (user.id)}
        <div class="flex items-center gap-4 py-3">
          <UserAvatar {user} size="md" />
          <div class="grow">
            <Text fontWeight="medium">{user.name}</Text>
            <Text size="tiny" color="muted">{user.email}</Text>
          </div>
          <Button
            size="small"
            shape="round"
            variant="ghost"
            color="secondary"
            leadingIcon={mdiFlagOutline}
            onclick={() => handleReportUser(user)}
          >
            {$t('report')}
          </Button>
          <Button
            size="small"
            shape="round"
            variant="ghost"
            color="danger"
            leadingIcon={mdiAccountCancelOutline}
            onclick={() => block(user)}
          >
            {$t('block')}
          </Button>
        </div>
      {/each}
    </div>
  {/if}
</UserPageLayout>
