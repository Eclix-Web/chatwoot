<script setup>
import { computed } from 'vue';
import { useI18n } from 'vue-i18n';
import { useMapGetter } from 'dashboard/composables/store';
import { useConversationLabels } from 'dashboard/composables/useConversationLabels';
import { IMPORTANT_LABEL } from 'dashboard/constants/labels';

import Button from 'dashboard/components-next/button/Button.vue';

const { t } = useI18n();
const { accountLabels, savedLabels, onUpdateLabels } = useConversationLabels();
const uiFlags = useMapGetter('conversationLabels/getUIFlags');

const isAvailable = computed(() =>
  accountLabels.value.some(({ title }) => title === IMPORTANT_LABEL)
);
const isImportant = computed(() => savedLabels.value.includes(IMPORTANT_LABEL));
const tooltip = computed(() =>
  isImportant.value
    ? t('CONVERSATION.HEADER.REMOVE_IMPORTANT')
    : t('CONVERSATION.HEADER.MARK_IMPORTANT')
);

const toggleImportant = () => {
  const otherLabels = savedLabels.value.filter(
    title => title !== IMPORTANT_LABEL
  );
  onUpdateLabels(
    isImportant.value ? otherLabels : [...otherLabels, IMPORTANT_LABEL]
  );
};
</script>

<template>
  <Button
    v-if="isAvailable"
    v-tooltip.top="tooltip"
    :icon="isImportant ? 'i-ph-star-fill' : 'i-lucide-star'"
    :color="isImportant ? 'amber' : 'slate'"
    :aria-label="tooltip"
    :aria-pressed="isImportant"
    :disabled="uiFlags.isUpdating"
    size="sm"
    no-animation
    @click="toggleImportant"
  />
</template>
