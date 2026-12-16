<script lang="ts">
  import ReportModal from '#lib/modals/ReportModal.svelte';
  import { handleModerationError, reportUser, type UserReportReason } from '#lib/services/moderation.service.ts';
  import { type UserResponseDto } from '@immich/sdk';
  import { toastManager } from '@immich/ui';
  import { t } from 'svelte-i18n';

  type Props = {
    user: UserResponseDto;
    onClose: () => void;
  };

  const { user, onClose }: Props = $props();

  const reasons = $derived<{ value: UserReportReason; label: string }[]>([
    { value: 'Spam', label: $t('report_reason_spam') },
    { value: 'InappropriateContent', label: $t('report_reason_inappropriate_content') },
    { value: 'HarassmentOrThreat', label: $t('report_reason_harassment_or_threats') },
    { value: 'Other', label: $t('report_reason_other') },
  ]);

  const onReport = async (reason: UserReportReason, reasonText?: string) => {
    try {
      await reportUser(user.id, reason, reasonText);
      toastManager.success($t('report_sent'));
      return true;
    } catch (error) {
      handleModerationError(error, $t('contacts_action_error'));
      return false;
    }
  };
</script>

<ReportModal
  title={$t('report_user_title')}
  subtitle={$t('report_user_subtitle')}
  {reasons}
  {onReport}
  onClose={() => onClose()}
/>
