<script lang="ts">
  import ReportModal from '#lib/modals/ReportModal.svelte';
  import {
    handleModerationError,
    reportAsset,
    type AssetReportReason,
    type AssetReportTarget,
  } from '#lib/services/moderation.service.ts';
  import { t } from 'svelte-i18n';

  type Props = {
    target: AssetReportTarget;
    onClose: (sent?: boolean) => void;
  };

  const { target, onClose }: Props = $props();

  const reasons = $derived<{ value: AssetReportReason; label: string }[]>([
    { value: 'SexualContentInvolvingMinor', label: $t('report_asset_reason_minor') },
    { value: 'IntimateImageWithoutConsent', label: $t('report_asset_reason_intimate') },
    { value: 'ViolenceHateOrTerrorism', label: $t('report_asset_reason_violence') },
    { value: 'ShowsMeWithoutConsent', label: $t('report_asset_reason_shows_me') },
    { value: 'CopyrightOrOtherRights', label: $t('report_asset_reason_copyright') },
    { value: 'Other', label: $t('report_reason_other') },
  ]);

  const onReport = async (reason: AssetReportReason, reasonText?: string) => {
    try {
      await reportAsset(target, reason, reasonText);
    } catch (error) {
      handleModerationError(error, $t('contacts_action_error'));
      return false;
    }

    return true;
  };
</script>

<ReportModal title={$t('report_asset_title')} subtitle={$t('report_asset_subtitle')} {reasons} {onReport} {onClose} />
