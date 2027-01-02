<template>
  <v-dialog
    v-model="visible"
    max-width="520"
  >
    <v-card :title="t('global.docsDialog.title')">
      <v-card-text>
        {{ t('global.docsDialog.content') }}
      </v-card-text>
      <v-card-actions>
        <v-btn
          variant="tonal"
          href="https://miraclesses.top/"
          target="_blank"
          rel="noopener noreferrer"
        >
          <v-icon
            icon="ri-book-marked-line"
            size="16"
            class="me-1"
          />
          {{ t('global.docsDialog.original') }}
        </v-btn>
        <v-spacer />
        <v-btn
          color="primary"
          @click="visible = false"
        >
          {{ t('global.docsDialog.close') }}
        </v-btn>
      </v-card-actions>
    </v-card>
  </v-dialog>
</template>

<script setup>
import { useI18n } from 'vue-i18n'

const { t } = useI18n()

const visible = ref(false)

// 文档按钮统一打开本内置弹窗（Document 按钮、页脚链接、定制提示弹窗均通过该事件触发）
const open = () => {
  visible.value = true
}

onMounted(() => window.addEventListener('open-docs-dialog', open))
onBeforeUnmount(() => window.removeEventListener('open-docs-dialog', open))
</script>
