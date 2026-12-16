import ReportAssetModal from '#lib/modals/ReportAssetModal.svelte';
import ReportSentModal from '#lib/modals/ReportSentModal.svelte';
import ReportUserModal from '#lib/modals/ReportUserModal.svelte';
import { handleError } from '#lib/utils/handle-error.ts';
import { getFormatter } from '#lib/utils/i18n.ts';
import type { UserResponseDto } from '@immich/sdk';
import { modalManager, toastManager } from '@immich/ui';
import { mdiAccountCancelOutline } from '@mdi/js';

/** Reasons accepted by the proxy for a user report. */
export type UserReportReason = 'Spam' | 'InappropriateContent' | 'HarassmentOrThreat' | 'Other';

/** Reasons accepted by the proxy for an asset report. */
export type AssetReportReason =
  | 'SexualContentInvolvingMinor'
  | 'IntimateImageWithoutConsent'
  | 'ViolenceHateOrTerrorism'
  | 'ShowsMeWithoutConsent'
  | 'CopyrightOrOtherRights'
  | 'Other';

export type AssetReportTarget = { assetId: string } & ({ albumId: string } | { sharedLinkId: string });

/**
 * Amarcord specific endpoints, served by the proxy under `/__amarcord` (not part of the Immich API).
 * The answer is 202: the request is processed asynchronously.
 */
const post = async (path: string, body: Record<string, unknown>) => {
  const response = await fetch(`/__amarcord${path}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    credentials: 'same-origin',
    body: JSON.stringify(body),
  });

  if (!response.ok) {
    let message = response.statusText || 'Request failed';
    try {
      const data = await response.json();
      if (typeof data?.message === 'string') {
        message = data.message;
      }
    } catch {
      // not json
    }
    throw new Error(message);
  }
};

const withReasonText = (reasonText?: string) => (reasonText?.trim() ? { reasonText: reasonText.trim() } : {});

export const blockUser = (userId: string) => post('/blocks', { userId });

export const reportUser = (userId: string, reason: UserReportReason, reasonText?: string) =>
  post('/reports/users', { userId, reason, ...withReasonText(reasonText) });

export const reportAsset = (target: AssetReportTarget, reason: AssetReportReason, reasonText?: string) =>
  post('/reports/assets', { ...target, reason, ...withReasonText(reasonText) });

export const handleModerationError = (error: unknown, localizedMessage: string) => handleError(error, localizedMessage);

export const handleReportUser = async (user: UserResponseDto) => {
  await modalManager.show(ReportUserModal, { user });
};

/** Asks why, sends the report, then tells the reporter the photo is gone. Resolves to true when it was sent. */
export const handleReportAsset = async (target: AssetReportTarget) => {
  const sent = await modalManager.show(ReportAssetModal, { target });
  if (sent) {
    await modalManager.show(ReportSentModal, {});
  }
  return !!sent;
};

/** Resolves to true when the user was blocked. */
export const handleBlockUser = async (user: UserResponseDto) => {
  const $t = await getFormatter();

  const confirmed = await modalManager.showDialog({
    title: $t('block_user_title', { values: { name: user.name } }),
    prompt: $t('block_user_content', { values: { name: user.name } }),
    confirmText: $t('block'),
    icon: mdiAccountCancelOutline,
  });
  if (!confirmed) {
    return false;
  }

  try {
    await blockUser(user.id);
    toastManager.success($t('user_blocked', { values: { name: user.name } }));
    return true;
  } catch (error) {
    handleModerationError(error, $t('contacts_action_error'));
    return false;
  }
};
