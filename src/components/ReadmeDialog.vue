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
      <v-card-text class="px-6 pb-0 d-flex align-center flex-wrap gap-2">
        <span class="text-caption">{{ t('global.readme.snoozeTip') }}</span>
        <v-btn
          variant="text"
          size="small"
          @click="setSnooze(1)"
        >
          {{ t('global.readme.snooze1') }}
        </v-btn>
        <v-btn
          variant="text"
          size="small"
          @click="setSnooze(3)"
        >
          {{ t('global.readme.snooze3') }}
        </v-btn>
        <v-btn
          variant="text"
          size="small"
          @click="setSnooze(7)"
        >
          {{ t('global.readme.snooze7') }}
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

// simpfun 定制提示：面板每次打开都会弹出，以提醒使用者这是定制版、并非原作者版本；
// 「我已知晓」仅关闭本次，下次打开仍会弹出；也可设置最长 7 天的不打扰（仅存本机浏览器 localStorage，不随账号同步）。
const SNOOZE_KEY = 'simpfun-custom-guide-snooze-until'
const MAX_SNOOZE_DAYS = 7
const DAY_MS = 24 * 60 * 60 * 1000

const snoozeUntil = () => {
  try {
    return Number(localStorage.getItem(SNOOZE_KEY)) || 0
  } catch {
    return 0
  }
}

const checkReadme = token => {
  if (!token) {
    dialogVisible.value = false

    return
  }

  if (Date.now() >= snoozeUntil()) {
    dialogVisible.value = true
  }
}

const acknowledge = () => {
  dialogVisible.value = false
}

const setSnooze = days => {
  const clampedDays = Math.min(Math.max(Number(days) || 0, 0), MAX_SNOOZE_DAYS)

  try {
    localStorage.setItem(SNOOZE_KEY, String(Date.now() + clampedDays * DAY_MS))
  } catch {
    // localStorage 不可用时无法不打扰，每次打开仍会提醒
  }
  dialogVisible.value = false
}

const openDocs = () => {
  window.dispatchEvent(new Event('open-docs-dialog'))
}

watch(() => userStore.token, checkReadme, { immediate: true })
</script>
