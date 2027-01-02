<template>
  <v-dialog
    v-model="dialogVisible"
    persistent
    max-width="520"
  >
    <v-card :title="t('global.readme.title')">
      <v-card-text>
        {{ t('global.readme.content') }}
      </v-card-text>
      <v-card-text class="px-6 pb-0 d-flex flex-wrap gap-2">
        <v-btn
          variant="tonal"
          size="small"
          @click="openDocs"
        >
          <v-icon
            icon="ri-book-marked-line"
            size="16"
            class="me-1"
          />
          {{ t('global.document') }}
        </v-btn>
        <v-btn
          variant="tonal"
          size="small"
          href="https://github.com/QEStudio/dst-management-platform-api"
          target="_blank"
          rel="noopener noreferrer"
        >
          <v-icon
            icon="ri-github-line"
            size="16"
            class="me-1"
          />
          {{ t('global.github') }}
        </v-btn>
      </v-card-text>
      <v-card-actions>
        <v-spacer />
        <v-btn
          color="primary"
          @click="acknowledge"
        >
          {{ t('global.readme.confirm') }}
        </v-btn>
      </v-card-actions>
    </v-card>
  </v-dialog>
</template>

<script setup>
import { useI18n } from 'vue-i18n'
import useUserStore from '@store/user'

const { t } = useI18n()
const userStore = useUserStore()

const dialogVisible = ref(false)

// simpfun 定制提示：每次新的登录会话首次打开页面时显示，点「我已知晓」后本会话不再重复弹出；
// sessionStorage 随标签页会话失效，关闭重开或重新登录后会再次提醒。
const GUIDE_SEEN_KEY = 'simpfun-custom-guide-seen'

const hasSeenGuide = () => {
  try {
    return sessionStorage.getItem(GUIDE_SEEN_KEY) === '1'
  } catch {
    return false
  }
}

const markGuideSeen = () => {
  try {
    sessionStorage.setItem(GUIDE_SEEN_KEY, '1')
  } catch {
    // sessionStorage 不可用时每次打开仍会提醒
  }
}

const clearGuideSeen = () => {
  try {
    sessionStorage.removeItem(GUIDE_SEEN_KEY)
  } catch {
    // 忽略
  }
}

const checkReadme = token => {
  if (!token) {
    // 退出登录后清掉本会话标记，下次登录重新提醒
    clearGuideSeen()
    dialogVisible.value = false

    return
  }

  if (!hasSeenGuide()) {
    dialogVisible.value = true
  }
}

const acknowledge = () => {
  markGuideSeen()
  dialogVisible.value = false
}

const openDocs = () => {
  window.dispatchEvent(new Event('open-docs-dialog'))
}

watch(() => userStore.token, checkReadme, { immediate: true })
</script>
