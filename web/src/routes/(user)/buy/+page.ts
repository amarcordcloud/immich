import { authManager } from '#lib/managers/auth-manager.svelte.ts';
import { Route } from '#lib/route.ts';
import { authenticate } from '#lib/utils/auth.ts';
import { getFormatter } from '#lib/utils/i18n.ts';
import { activateProduct, getActivationKey } from '#lib/utils/license-utils.ts';
import { redirect } from '@sveltejs/kit';
import type { PageLoad } from './$types';

// Product keys are an Immich/FUTO purchase and are not offered here
const productKeysEnabled: boolean = false;

export const load = (async ({ url }) => {
  if (!productKeysEnabled) {
    redirect(307, Route.photos());
  }

  await authenticate(url);

  const $t = await getFormatter();
  const licenseKey = url.searchParams.get('licenseKey');
  let activationKey = url.searchParams.get('activationKey');
  let isActivated: boolean | undefined = undefined;

  try {
    if (licenseKey && !activationKey) {
      activationKey = await getActivationKey(licenseKey);
    }

    if (licenseKey && activationKey) {
      const response = await activateProduct(licenseKey, activationKey);
      if (response.activatedAt !== '') {
        isActivated = true;
        authManager.isPurchased = true;
      }
    }
  } catch (error) {
    isActivated = false;
    console.log('error navigating to /buy', error);
  }

  return {
    meta: {
      title: $t('buy'),
    },
    isActivated,
  };
}) satisfies PageLoad;
