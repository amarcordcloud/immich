import { authenticate } from '#lib/utils/auth.ts';
import { getFormatter } from '#lib/utils/i18n.ts';
import { searchUsers } from '@immich/sdk';
import type { PageLoad } from './$types';

export const load = (async ({ url }) => {
  await authenticate(url);
  const users = await searchUsers();
  const $t = await getFormatter();

  return {
    users,
    meta: {
      title: $t('contacts'),
    },
  };
}) satisfies PageLoad;
