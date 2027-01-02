<template>
  <v-btn
    v-tooltip="t('global.document')"
    icon="ri-book-marked-line"
    color="default"
    variant="text"
    @click="openDocs"
  />
</template>

<script setup>
import { useI18n } from "vue-i18n"

const { t } = useI18n()

// 文档按钮指向面板内置说明弹窗
const openDocs = () => {
  window.dispatchEvent(new Event('open-docs-dialog'))
}
</script>

