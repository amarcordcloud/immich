<script lang="ts" generics="Reason extends string">
  import { FormModal, Text, Textarea } from '@immich/ui';
  import { mdiFlagOutline } from '@mdi/js';
  import { t } from 'svelte-i18n';

  type Props = {
    title: string;
    subtitle: string;
    reasons: { value: Reason; label: string }[];
    /** Called with the chosen reason; resolves to true when the report was sent. */
    onReport: (reason: Reason, reasonText?: string) => Promise<boolean>;
    onClose: (sent?: boolean) => void;
  };

  const { title, subtitle, reasons, onReport, onClose }: Props = $props();

  let reason = $state<Reason>();
  let reasonText = $state('');

  const isOther = $derived(reason === 'Other');
  const disabled = $derived(!reason || (isOther && reasonText.trim().length === 0));

  const onSubmit = async () => {
    if (!reason) {
      return;
    }
    if (await onReport(reason, isOther ? reasonText : undefined)) {
      onClose(true);
    }
  };
</script>

<FormModal
  size="small"
  {title}
  submitText={$t('send_report')}
  cancelText={$t('back')}
  icon={mdiFlagOutline}
  {disabled}
  {onSubmit}
  onClose={() => onClose()}
>
  <Text size="small" color="muted" class="mb-4">{subtitle}</Text>
  <div class="flex flex-col gap-3" role="radiogroup" aria-label={title}>
    {#each reasons as option (option.value)}
      <label class="flex cursor-pointer items-center gap-3">
        <input type="radio" name="report-reason" value={option.value} bind:group={reason} />
        <span>{option.label}</span>
      </label>
    {/each}
  </div>
  {#if isOther}
    <Textarea class="mt-4" maxlength={1000} placeholder={$t('report_reason_other_hint')} bind:value={reasonText} />
  {/if}
</FormModal>
