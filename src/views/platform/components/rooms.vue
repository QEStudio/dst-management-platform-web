<template>
  <v-card>
    <v-card-text>
      <v-row>
        <v-col cols="12">
          <v-text-field
            v-model="search"
            :label="t('platform.user.search.label')"
            :placeholder="t('platform.user.search.placeholder')"
            persistent-placeholder
            clearable
            @keyup.enter="getRoomsData({page: roomsData.page,
                                        itemsPerPage: roomsData.pageSize,
                                        sortBy: undefined,
            })"
            @click:clear="getRoomsData({page: roomsData.page,
                                        itemsPerPage: roomsData.pageSize,
                                        sortBy: undefined,
            })"
          />
        </v-col>
        <v-col cols="12">
          <v-sheet
            rounded
            border
          >
            <v-data-table-server
              v-model:items-per-page="roomsData.pageSize"
              :items="roomsData.rows"
              :items-length="roomsData.total"
              :page="roomsData.page"
              :loading="getRoomsDataLoading"
              :headers="headers"
              @update:options="getRoomsData"
            >
              <template #top>
                <v-toolbar flat>
                  <v-toolbar-title>
                    <v-icon
                      icon="ri-instance-line"
                      start
                    />
                    <span v-if="!mobile">{{ t('platform.rooms.title') }}</span>
                  </v-toolbar-title>
                  <v-btn
                    prepend-icon="ri-refresh-line"
                    :loading="getRoomsDataLoading"
                    color="default"
                    @click="getRoomsData({page: roomsData.page,
                                          itemsPerPage: roomsData.pageSize,
                                          sortBy: undefined,
                    })"
                  >
                    {{ t('platform.user.table.refresh') }}
                  </v-btn>
                </v-toolbar>
              </template>
              <template #item.id="{value}">
                <v-chip
                  label
                  color="primary"
                >
                  {{ value }}
                </v-chip>
              </template>
              <template #item.status="{value}">
                <v-chip
                  v-if="value"
                  color="success"
                  label
                >
                  {{ t('platform.rooms.activate') }}
                </v-chip>
                <v-chip
                  v-else
                  color="warning"
                  label
                >
                  {{ t('platform.rooms.deactivate') }}
                </v-chip>
              </template>
              <template #item.maxPlayer="{value}">
                <v-chip label>
                  {{ value }}
                </v-chip>
              </template>
              <template #item.worldNum="{item}">
                <v-chip
                  label
                  color="info"
                >
                  {{ item.worlds.length }}
                </v-chip>
              </template>
              <template #item.modNum="{item}">
                <v-chip
                  label
                  color="info"
                >
                  {{ item.modInOne?parseModLua(item.modData).length:parseModLua(item.worlds[0].modData).length }}
                </v-chip>
              </template>
              <template #item.serverPort="{item}">
                <v-chip
                  label
                  color="info"
                >
                  {{ item.worlds.map(item => item.serverPort).join(',') }}
                </v-chip>
              </template>
              <template #item.actions="{ item }">
                <v-btn
                  color="info"
                  append-icon="ri-arrow-drop-down-line"
                  variant="text"
                  :loading="activateLoading||deactivateLoading||deleteRoomLoading"
                >
                  {{ t('platform.user.table.actions') }}
                  <v-menu activator="parent">
                    <v-list>
                      <v-list-item
                        class="text-info"
                        @click="handleAction('details', item)"
                      >
                        <template #prepend>
                          <v-icon
                            icon="ri-information-2-line"
                            size="22"
                          />
                        </template>
                        <v-list-item-title>
                          {{ t('platform.rooms.actions.details') }}
                        </v-list-item-title>
                      </v-list-item>
                      <v-list-item
                        class="text-primary"
                        @click="handleAction('customCmd', item)"
                      >
                        <template #prepend>
                          <v-icon
                            icon="ri-terminal-box-line"
                            size="22"
                          />
                        </template>
                        <v-list-item-title>
                          {{ t('platform.rooms.actions.customCmd') }}
                        </v-list-item-title>
                      </v-list-item>
                      <v-list-item
                        class="text-success"
                        :disabled="item.status"
                        @click="handleAction('activate', item)"
                      >
                        <template #prepend>
                          <v-icon
                            icon="ri-play-large-line"
                            size="22"
                          />
                        </template>
                        <v-list-item-title>
                          {{ t('platform.rooms.actions.activate') }}
                        </v-list-item-title>
                      </v-list-item>
                      <v-list-item
                        class="text-warning"
                        :disabled="!item.status"
                        @click="handleAction('deactivate', item)"
                      >
                        <template #prepend>
                          <v-icon
                            icon="ri-stop-large-line"
                            size="22"
                          />
                        </template>
                        <v-list-item-title>
                          {{ t('platform.rooms.actions.deactivate') }}
                        </v-list-item-title>
                      </v-list-item>
                      <v-list-item
                        class="text-error"
                        @click="handleAction('delete', item)"
                      >
                        <template #prepend>
                          <v-icon
                            icon="ri-delete-bin-line"
                            size="22"
                          />
                        </template>
                        <v-list-item-title>
                          {{ t('platform.rooms.actions.delete') }}
                        </v-list-item-title>
                      </v-list-item>
                    </v-list>
                  </v-menu>
                </v-btn>
              </template>
            </v-data-table-server>
          </v-sheet>
        </v-col>
      </v-row>
    </v-card-text>
  </v-card>
  <v-dialog
    v-model="detailDialog"
    :width="mobile?'90%':'60%'"
  >
    <v-card>
      <template v-if="!detailDialogLoading">
        <v-card-title>
          {{ t('platform.rooms.dialog.title') }}
        </v-card-title>
        <v-card-text class="ma-4">
          <v-row class="d-flex align-center">
            <v-col>
              <v-chip
                label
                color="info"
                class="mr-4"
              >
                ID
              </v-chip>
              <span>
                {{ detailForm.id }}
              </span>
            </v-col>
          </v-row>
          <v-row class="d-flex align-center">
            <v-col>
              <v-chip
                label
                color="info"
                class="mr-4"
              >
                {{ t('platform.rooms.dialog.data.gameName') }}
              </v-chip>
              <span>
                {{ detailForm.gameName }}
              </span>
            </v-col>
          </v-row>
          <v-row class="d-flex align-center">
            <v-col>
              <v-chip
                label
                color="info"
                class="mr-4"
              >
                {{ t('platform.rooms.dialog.data.gameMode') }}
              </v-chip>
              <span>
                {{ t(`game.base.step1.gameMode.modes.${detailForm.gameMode}`) }}
              </span>
            </v-col>
          </v-row>
          <v-row class="d-flex align-center">
            <v-col>
              <v-chip
                label
                color="info"
                class="mr-4"
              >
                {{ t('platform.rooms.dialog.data.ports') }}
              </v-chip>
              <span>
                {{ detailForm.ports.join(",") }}
              </span>
            </v-col>
          </v-row>
          <v-row class="d-flex align-center mt-2">
            <v-col>
              <v-chip
                label
                color="success"
                class="mr-4"
              >
                EasyTier
              </v-chip>
              <span>{{ t('platform.rooms.dialog.easytier.title') }}</span>
            </v-col>
          </v-row>
          <v-row>
            <v-col
              cols="12"
              md="6"
            >
              <v-text-field
                v-model="etPeerHost"
                :label="t('platform.rooms.dialog.easytier.peerHost')"
                :hint="t('platform.rooms.dialog.easytier.peerHint')"
                persistent-hint
                density="compact"
                @update:model-value="saveEtPeerHost"
              />
              <v-chip
                v-if="etListenPort"
                label
                color="info"
                class="mt-2"
              >
                udp://{{ etPeerHost || 'IP/域名' }}:{{ etListenPort }}
              </v-chip>
            </v-col>
            <v-col
              cols="12"
              md="6"
            >
              <div class="text-caption mb-2">
                {{ t('platform.rooms.dialog.easytier.direct') }}
              </div>
              <v-chip
                v-for="addr in etDirectAddrs"
                :key="addr"
                label
                color="info"
                class="mr-2"
              >
                {{ addr }}
              </v-chip>
              <span v-if="etDirectAddrs.length===0">-</span>
            </v-col>
          </v-row>
          <v-row v-if="etDevices.length!==0">
            <v-col>
              <div class="text-caption mb-2">
                {{ t('platform.rooms.dialog.easytier.members') }}
              </div>
              <v-chip
                v-for="d in etDevices"
                :key="d.id"
                label
                class="mr-2 mb-2"
              >
                {{ d.name }} · {{ d.virtualIP }}
                <v-btn
                  size="x-small"
                  variant="text"
                  color="primary"
                  class="ml-1"
                  @click="downloadEtClientConfig(d)"
                >
                  {{ t('platform.rooms.dialog.easytier.download') }}
                </v-btn>
                <v-btn
                  size="x-small"
                  variant="text"
                  color="success"
                  @click="copyEtSubscribeLink(d)"
                >
                  {{ t('platform.rooms.dialog.easytier.subLink') }}
                </v-btn>
              </v-chip>
            </v-col>
          </v-row>
          <v-row>
            <v-col>
              <div class="text-caption mb-2">
                {{ t('platform.rooms.dialog.easytier.roomSubTitle', { id: detailForm.id }) }}
              </div>
              <v-btn
                size="small"
                color="primary"
                variant="tonal"
                prepend-icon="ri-links-line"
                @click="copyEtGroupSubscribeLink"
              >
                {{ t('platform.rooms.dialog.easytier.roomSubLink') }}
              </v-btn>
              <div class="text-caption text-medium-emphasis mt-2">
                {{ t('platform.rooms.dialog.easytier.roomSubHint') }}
              </div>
            </v-col>
          </v-row>
          <v-row class="d-flex align-center">
            <v-col
              cols="12"
              md="6"
            >
              <v-text-field
                v-model="etNewDeviceName"
                :label="t('platform.rooms.dialog.easytier.deviceName')"
                density="compact"
                hide-details
                @keyup.enter="createEtDeviceAndDownload"
              />
            </v-col>
            <v-col
              cols="12"
              md="6"
              class="d-flex align-center"
            >
              <v-btn
                color="success"
                prepend-icon="ri-download-line"
                :loading="etCreating"
                @click="createEtDeviceAndDownload"
              >
                {{ t('platform.rooms.dialog.easytier.createAndDownload') }}
              </v-btn>
            </v-col>
          </v-row>
          <v-alert
            color="info"
            density="compact"
            variant="tonal"
            class="mt-2 mb-4"
          >
            {{ t('platform.rooms.dialog.easytier.tip') }}
          </v-alert>
          <v-alert
            v-if="detailForm.screens.length!==0"
            color="primary"
            density="compact"
            class="mt-8 mb-4"
          >
            {{ t('platform.rooms.dialog.data.screenTip') }}
          </v-alert>
          <v-alert
            v-if="detailForm.screens.length===0"
            color="warning"
            density="compact"
            class="mt-8 mb-4"
          >
            {{ t('platform.rooms.dialog.data.noScreenTip') }}
          </v-alert>
          <v-row
            v-for="screenName in detailForm.screens"
            v-if="detailForm.screens.length!==0"
          >
            <v-col cols="6">
              <v-chip label>
                {{ screenName }}
              </v-chip>
            </v-col>
            <v-col cols="6">
              <v-btn
                density="compact"
                :loading="killLoading"
                @click="killScreen(screenName)"
              >
                {{ t('platform.rooms.dialog.data.kill') }}
              </v-btn>
            </v-col>
          </v-row>
        </v-card-text>
      </template>
      <template v-else>
        <result
          type="info"
          :title="t('logs.fetching')"
          :height="400"
        />
      </template>
    </v-card>
  </v-dialog>
  <v-dialog
    v-model="customCmdDialogVisible"
    :persistent="customCmdSubmitLoading"
    :width="mobile?'90%':'60%'"
  >
    <v-card>
      <v-card-title>
        <div class="card-header">
          <span>
            {{ t('platform.rooms.customDialog.title') }}
          </span>
          <v-chip
            label
            color="primary"
          >
            {{ selectedRoom.gameName }}({{ selectedRoom.id }})
          </v-chip>
        </div>
      </v-card-title>
      <v-card-text class="my-4">
        <v-alert
          border="start"
          color="info"
          variant="tonal"
          class="mt-4"
        >
          <div>
            {{ t('platform.rooms.customDialog.info1') }}
          </div>
          <div class="mt-2">
            {{ t('platform.rooms.customDialog.info2') }}
          </div>
          <div>
            {{ t('platform.rooms.customDialog.info3') }}
          </div>
        </v-alert>
        <v-row
          v-for="(world, index) in selectWorlds"
          :key="world.id"
          class="mt-4"
        >
          <v-col
            v-if="mobile"
            cols="12"
          >
            <v-chip
              color="info"
              label
            >
              {{ world.worldName }}
              ({{ world.id }})
            </v-chip>
          </v-col>
          <v-col>
            <v-text-field
              v-model="world.customStartupCmd"
              :label="t('platform.rooms.customDialog.label')"
              density="compact"
              clearable
              :placeholder="t('placeholders.platform.customStartup')"
            >
              <template
                v-if="!mobile"
                #prepend
              >
                <v-chip
                  color="info"
                  label
                >
                  {{ world.worldName }}
                  ({{ world.id }})
                </v-chip>
              </template>
              <template #append>
                <v-btn
                  color="info"
                  @click="addTaskset(index)"
                >
                  {{ t('platform.rooms.customDialog.buttonTaskset') }}
                  {{ index }}
                </v-btn>
              </template>
            </v-text-field>
          </v-col>
        </v-row>
      </v-card-text>
      <v-card-actions>
        <v-btn
          color="x"
          @click="customCmdDialogVisible=false"
        >
          {{ t('global.confirm.cancel') }}
        </v-btn>
        <v-btn
          :loading="customCmdSubmitLoading"
          @click="handleUpdateCustomCmd"
        >
          {{ t('global.confirm.confirm') }}
        </v-btn>
      </v-card-actions>
    </v-card>
  </v-dialog>
  <confirm-box
    v-model="confirmVisible"
    type="warning"
    :title="t('global.confirm.title')"
    :content="t('global.confirm.content')"
    :confirm-text="t('global.confirm.confirm')"
    :cancel-text="t('global.confirm.cancel')"
    :confirm-loading="deleteRoomLoading"
    @confirm="deleteRoom"
    @cancel="confirmVisible=false"
  />
</template>

<script setup>
import { useDisplay } from "vuetify/framework"
import { useI18n } from "vue-i18n"
import roomApi from "@/api/room.js"
import platformApi from "@/api/platform.js"
import easytierApi from "@/api/easytier.js"
import { parseModLua } from "@/utils/tools.js"
import useGlobalStore from "@store/global.js"
import { showSnackbar } from "@/utils/snackbar.js"
import Result from "@/components/Result.vue"

const { mobile } = useDisplay()
const { t } = useI18n()
const globalStore = useGlobalStore()

const search = ref('')

const roomsData = ref({
  rows: [],
  page: 1,
  pageSize: 10,
  total: 0,
})

const getRoomsDataLoading = ref(false)

const getRoomsData = ({ page, itemsPerPage, sortBy }) => {
  const reqFrom = {
    gameName: search.value,
    page: page,
    pageSize: itemsPerPage,
  }

  getRoomsDataLoading.value = true
  roomApi.list.get(reqFrom).then(response => {
    roomsData.value = response.data
    roomsData.value.rows = response.data.rows || []
  }).finally(() => {
    getRoomsDataLoading.value = false
  })
}

const headers = [
  { title: 'ID', value: 'id' },
  { title: t('platform.rooms.headers.gameName'), value: 'gameName', minWidth: 150 },
  { title: t('platform.rooms.headers.status'), value: 'status' },
  { title: t('platform.rooms.headers.maxPlayer'), value: 'maxPlayer', minWidth: 120 },
  { title: t('platform.rooms.headers.worldNum'), value: 'worldNum' },
  { title: t('platform.rooms.headers.modNum'), value: 'modNum' },
  { title: t('platform.rooms.headers.serverPort'), value: 'serverPort' },
  { title: t('platform.rooms.headers.actions'), value: 'actions' },
]

const detailDialog = ref(false)

const detailForm = ref({
  id: undefined,
  gameName: '',
  gameMode: '',
  ports: [],
  screens: [],
})

const detailDialogLoading = ref(false)

// EasyTier 组网接入（房间详情弹窗）：展示接入地址与直连地址，
// 可直接登记设备到本房间组并下载 client.toml（常规 VPN 客户端快速接入方式）。
const etListenPort = ref(0)
const etVirtualIP = ref('')
const etDirectAddrs = ref([])
const etDevices = ref([])
const etNewDeviceName = ref('')
const etPeerHost = ref(localStorage.getItem('dmp.easytier.peerHost') || '')
const etCreating = ref(false)

const saveEtPeerHost = value => {
  localStorage.setItem('dmp.easytier.peerHost', value || '')
}

const loadEtDevices = async roomID => {
  try {
    const response = await easytierApi.devices.get()
    if (response.code === 200 && response.data && response.data.devices) {
      etDevices.value = response.data.devices.filter(d => d.group === `room-${roomID}`)
    }
  } catch (_) {
    etDevices.value = []
  }
}

const loadRoomEasyTier = async row => {
  try {
    const response = await easytierApi.settings.get()
    if (response.code === 200 && response.data) {
      etListenPort.value = response.data.listenPort || 0
      etVirtualIP.value = response.data.virtualIP || ''
    }
  } catch (_) {}
  etDirectAddrs.value = etVirtualIP.value && row.worlds ? row.worlds.map(w => `${etVirtualIP.value}:${w.serverPort}`) : []
  await loadEtDevices(row.id)
}

const buildEtClientToml = cfg => {
  const prefix = (cfg.virtualSubnet || '').split('/')[1] || '24'
  const host = (etPeerHost.value || '').trim()

  return `# DMP 面板生成：easytier-core -c client.toml 即可入网（需管理员权限开启 TUN）
hostname = "${cfg.deviceName || 'player'}"
ipv4 = "${cfg.deviceVirtualIP}/${prefix}"

[network_identity]
network_name = "${cfg.networkName}"
network_secret = "${cfg.networkSecret}"

[[peer]]
uri = "udp://${host}:${cfg.listenPort}"

[flags]
bind_device = false

[secure_mode]
enabled = true
`
}

const downloadEtClientConfig = async device => {
  if (!(etPeerHost.value || '').trim()) {
    showSnackbar(t('platform.rooms.dialog.easytier.peerRequired'), 'error')

    return false
  }
  const response = await easytierApi.clientConfig.get({ deviceId: device.id })
  if (response.code !== 200) {
    showSnackbar(response.message, 'error')

    return false
  }
  const cfg = response.data
  const blob = new Blob([buildEtClientToml(cfg)], { type: 'text/plain;charset=utf-8' })
  const link = document.createElement('a')

  link.href = URL.createObjectURL(blob)
  link.download = `easytier-${(cfg.deviceName || device.name || 'player').replace(/[^\w.-]+/g, '_')}.toml`
  link.click()
  URL.revokeObjectURL(link.href)

  return true
}

// 订阅链接：免登录拉取该设备 client.toml 的链接（带 peer 时拨入主机固定为所填公网地址）
const copyEtSubscribeLink = async device => {
  const response = await easytierApi.subscribe.post({ deviceId: device.id })
  if (response.code !== 200) {
    showSnackbar(response.message, 'error')

    return
  }
  const peer = (etPeerHost.value || '').trim()
  const listenPort = response.data.listenPort || 0


  // 同端口订阅服务在接入端口号的 TCP 上（与 UDP 隧道同号），有公网地址时链接直拼该端口
  let url = `${location.origin}${response.data.path}`
  if (peer && listenPort) {
    url = `http://${peer}:${listenPort}${response.data.path}`
  } else if (peer) {
    url = `${url}?peer=${encodeURIComponent(peer)}`
  }

  try {
    await navigator.clipboard.writeText(url)
    showSnackbar(t('platform.rooms.dialog.easytier.subCopied'))
  } catch (_) {
    showSnackbar(t('platform.rooms.dialog.easytier.subCopyFailed'), 'error')
  }
}

// 房间订阅分组链接：一行拉取 room-<id> 组全部启用设备各自的订阅行（组令牌）
const copyEtGroupSubscribeLink = async () => {
  const response = await easytierApi.groupSubscribe.post({ group: `room-${detailForm.value.id}` })
  if (response.code !== 200) {
    showSnackbar(response.message, 'error')

    return
  }
  const peer = (etPeerHost.value || '').trim()
  const listenPort = response.data.listenPort || 0
  let url = `${location.origin}${response.data.path}`
  if (peer && listenPort) {
    url = `http://${peer}:${listenPort}${response.data.path}`
  } else if (peer) {
    url = `${url}?peer=${encodeURIComponent(peer)}`
  }
  try {
    await navigator.clipboard.writeText(url)
    showSnackbar(t('platform.rooms.dialog.easytier.subCopied'))
  } catch (_) {
    showSnackbar(t('platform.rooms.dialog.easytier.subCopyFailed'), 'error')
  }
}

const createEtDeviceAndDownload = async () => {
  const name = (etNewDeviceName.value || '').trim()
  if (!name) {
    showSnackbar(t('platform.rooms.dialog.easytier.nameRequired'), 'error')

    return
  }
  if (!(etPeerHost.value || '').trim()) {
    showSnackbar(t('platform.rooms.dialog.easytier.peerRequired'), 'error')

    return
  }
  etCreating.value = true
  try {
    const response = await easytierApi.devices.post({ name, group: `room-${detailForm.value.id}` })
    if (response.code !== 200) {
      showSnackbar(response.message, 'error')

      return
    }
    if (await downloadEtClientConfig(response.data)) {
      showSnackbar(t('platform.rooms.dialog.easytier.created', { ip: response.data.virtualIP }))
    }
    etNewDeviceName.value = ''
    await loadEtDevices(detailForm.value.id)
  } finally {
    etCreating.value = false
  }
}

const openDetailDialog = async row => {
  detailDialog.value = true
  detailDialogLoading.value = true

  detailForm.value = {
    id: undefined,
    gameName: '',
    gameMode: '',
    ports: [],
    screens: [],
  }

  const reqForm = {
    roomID: row.id,
  }

  const screens = []
  const response = await platformApi.screen.running.get(reqForm)
  for (let n of response.data) {
    if (n !== "") {
      screens.push(n)
    }
  }

  const ports = []

  ports.push(row.masterPort)
  for (let world of row.worlds) {
    ports.push(world.serverPort)
    ports.push(world.masterServerPort)
    ports.push(world.authenticationPort)
  }

  detailForm.value = {
    id: row.id,
    gameName: row.gameName,
    gameMode: row.gameMode,
    ports: ports,
    screens: screens,
  }
  await loadRoomEasyTier(row)
  detailDialogLoading.value = false
}

const killLoading = ref(false)

const killScreen = screenName => {
  killLoading.value = true

  const reqForm = {
    screenName: screenName,
  }

  platformApi.screen.kill.post(reqForm).then(response => {
    showSnackbar(response.message)
  }).finally(() => {
    killLoading.value = false
  })
}

const handleAction = (actionType, row) => {
  switch (actionType) {
    case 'details':
      openDetailDialog(row)
      break
    case 'customCmd':
      openCustomCmdDialog(row)
      break
    case 'activate':
      activate(row)
      break
    case 'deactivate':
      deactivate(row)
      break
    case 'delete':
      currentRoomID.value = row.id
      confirmVisible.value = true
      break
  }
}

const activateLoading = ref(false)

const activate = row => {
  activateLoading.value = true

  const reqForm = {
    roomID: row.id,
  }

  roomApi.activate.post(reqForm).then(response => {
    showSnackbar(response.message)
    getRoomsData({
      page: roomsData.value.page,
      itemsPerPage: roomsData.value.pageSize,
      sortBy: undefined,
    })
  }).finally(() => {
    activateLoading.value = false
  })
}

const deactivateLoading = ref(false)

const deactivate = row => {
  deactivateLoading.value = true

  const reqForm = {
    roomID: row.id,
  }

  roomApi.deactivate.post(reqForm).then(response => {
    showSnackbar(response.message)
    getRoomsData({
      page: roomsData.value.page,
      itemsPerPage: roomsData.value.pageSize,
      sortBy: undefined,
    })
  }).finally(() => {
    deactivateLoading.value = false
  })
}

const confirmVisible = ref(false)
const currentRoomID = ref(0)
const deleteRoomLoading = ref(false)

const deleteRoom = () => {
  deleteRoomLoading.value = true

  const reqForm = {
    roomID: currentRoomID.value,
  }

  roomApi.base.delete(reqForm).then(response => {
    confirmVisible.value = false
    showSnackbar(response.message)
    getRoomsData({
      page: roomsData.value.page,
      itemsPerPage: roomsData.value.pageSize,
      sortBy: undefined,
    })
    globalStore.deleteRoom(currentRoomID.value)
  }).finally(() => {
    deleteRoomLoading.value = false
  })
}

const selectWorlds = ref([])

const selectedRoom = ref({
  id: undefined,
  gameName: '',
})

const customCmdDialogVisible = ref(false)
const customCmdSubmitLoading = ref(false)

const openCustomCmdDialog = row => {
  selectedRoom.value = {
    id: row.id,
    gameName: row.gameName,
  }
  selectWorlds.value = row.worlds
  customCmdDialogVisible.value = true
}

const handleUpdateCustomCmd = () => {
  customCmdSubmitLoading.value = true

  const reqForm = {
    roomID: selectedRoom.value.id,
    worldCustomStartupCmd: [],
  }

  for (let world of selectWorlds.value) {
    reqForm.worldCustomStartupCmd.push({
      worldID: world.id,
      customStartupCmd: world.customStartupCmd,
    })
  }

  roomApi.customCmd.put(reqForm).then(response => {
    showSnackbar(response.message)
    getRoomsData({
      page: roomsData.value.page,
      itemsPerPage: roomsData.value.pageSize,
      sortBy: undefined,
    })
    customCmdDialogVisible.value = false
  }).finally(() => {
    customCmdSubmitLoading.value = false
  })
}

const addTaskset = index => {
  const world = selectWorlds.value[index]
  if (world) {
    world.customStartupCmd = `taskset -c ${index}`
  }
}
</script>

