<script lang="ts">
  import { Button, Modal, ModalBody, ModalFooter } from '@immich/ui';
  import { mdiFlagOutline } from '@mdi/js';
  import { t } from 'svelte-i18n';

  type Props = {
    onClose: () => void;
  };

  const { onClose }: Props = $props();
</script>

<Modal title={$t('report_asset_sent_title')} icon={mdiFlagOutline} size="small" {onClose}>
  <ModalBody>
    <p>{$t('report_asset_sent_message')}</p>
  </ModalBody>
  <ModalFooter>
    <Button shape="round" fullWidth onclick={onClose}>{$t('ok')}</Button>
  </ModalFooter>
</Modal>
