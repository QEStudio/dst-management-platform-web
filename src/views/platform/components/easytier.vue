<template>
  <v-card
    class="mb-4"
    :loading="statusLoading"
  >
    <v-card-title>
      <div class="card-header">
        <div>
          {{ t('platform.easytier.title') }}
          <v-chip
            class="ml-2"
            size="small"
            label
            variant="tonal"
            :color="status.running ? 'success' : 'secondary'"
          >
            {{ status.running ? t('platform.easytier.status.running') : t('platform.easytier.status.stopped') }}
          </v-chip>
        </div>
        <div>
          <v-btn
            class="mr-2"
            variant="tonal"
            icon="ri-refresh-line"
            :loading="statusLoading"
            @click="refreshAll"
          />
          <v-btn
            v-if="!status.running"
            color="primary"
            :loading="actionLoading"
            @click="handleAction('start')"
          >
            {{ t('platform.easytier.status.start') }}
          </v-btn>
          <template v-else>
            <v-btn
              class="mr-2"
              color="warning"
              variant="tonal"
              :loading="actionLoading"
              @click="handleAction('restart')"
            >
              {{ t('platform.easytier.status.restart') }}
            </v-btn>
            <v-btn
              color="error"
              variant="tonal"
              :loading="actionLoading"
              @click="handleAction('stop')"
            >
              {{ t('platform.easytier.status.stop') }}
            </v-btn>
          </template>
        </div>
      </div>
    </v-card-title>
    <v-card-text>
      <v-alert
        color="warning"
        density="compact"
        variant="tonal"
        class="mb-4"
        icon="ri-alert-line"
        :text="t('platform.easytier.tip')"
      />
      <v-alert
        v-if="settings && !settings.coreFound"
        color="error"
        density="compact"
        variant="tonal"
        class="mb-4"
        icon="ri-error-warning-line"
        :text="t('platform.easytier.status.coreMissing')"
      />
      <v-row v-if="status">
        <v-col
          cols="12"
          sm="6"
          md="3"
        >
          <div class="text-medium-emphasis text-caption">
            {{ t('platform.easytier.status.pid') }}
          </div>
          <div>{{ status.pid || '-' }}</div>
        </v-col>
        <v-col
          cols="12"
          sm="6"
          md="3"
        >
          <div class="text-medium-emphasis text-caption">
            {{ t('platform.easytier.status.listenAddr') }}
          </div>
          <div>{{ `udp://0.0.0.0:${status.listenPort}` }}</div>
        </v-col>
        <v-col
          cols="12"
          sm="6"
          md="3"
        >
          <div class="text-medium-emphasis text-caption">
            {{ t('platform.easytier.status.virtualIP') }}
          </div>
          <div>{{ status.virtualIP || '-' }}</div>
        </v-col>
        <v-col
          cols="12"
          sm="6"
          md="3"
        >
          <div class="text-medium-emphasis text-caption">
            {{ t('platform.easytier.status.peerCount') }}
          </div>
          <div>{{ status.peerCount ?? 0 }}</div>
        </v-col>
      </v-row>
      <div
        v-if="status.exitError"
        class="text-error text-caption mt-2"
      >
        {{ status.exitError }}
      </div>
    </v-card-text>
  </v-card>

  <v-card
    v-if="settings"
    class="mb-4"
    :loading="settingsLoading"
  >
    <v-card-title>
      <div class="card-header">
        <div>{{ t('platform.easytier.settings.title') }}</div>
        <div>
          <v-btn
            :loading="settingsSaving"
            color="primary"
            @click="saveSettings"
          >
            {{ t('platform.easytier.settings.save') }}
          </v-btn>
        </div>
      </div>
    </v-card-title>
    <v-card-text>
      <v-row>
        <v-col
          cols="12"
          md="4"
        >
          <v-switch
            v-model="form.enabled"
            :label="t('platform.easytier.settings.enabled')"
            color="primary"
            density="comfortable"
            hide-details
          />
        </v-col>
        <v-col
          cols="12"
          md="4"
        >
          <v-switch
            :model-value="true"
            disabled
            :label="t('platform.easytier.settings.noTun')"
            color="primary"
            density="comfortable"
            hide-details
            :hint="t('platform.easytier.settings.noTunTip')"
            persistent-hint
          />
        </v-col>
        <v-col
          cols="12"
          md="4"
        >
          <v-text-field
            :model-value="settings.mgmtPort"
            disabled
            :label="t('platform.easytier.settings.mgmtPort')"
            density="comfortable"
            hide-details
          />
        </v-col>
        <v-col
          cols="12"
          sm="6"
          md="4"
        >
          <v-number-input
            v-model="form.listenPort"
            :label="t('platform.easytier.settings.listenPort')"
            :hint="t('platform.easytier.settings.listenPortHint', { port: settings.listenPortEnvDefault })"
            persistent-hint
            :min="1"
            :max="65535"
            density="comfortable"
          />
        </v-col>
        <v-col
          cols="12"
          sm="6"
          md="4"
        >
          <v-text-field
            v-model="form.virtualIP"
            :label="t('platform.easytier.settings.virtualIP')"
            :hint="`${t('platform.easytier.settings.virtualSubnet')}: ${settings.virtualSubnet}`"
            persistent-hint
            density="comfortable"
          />
        </v-col>
        <v-col
          cols="12"
          sm="6"
          md="4"
        >
          <v-text-field
            v-model="form.networkName"
            :label="t('platform.easytier.settings.networkName')"
            density="comfortable"
          />
        </v-col>
        <v-col
          cols="12"
          sm="6"
          md="4"
        >
          <v-text-field
            v-model="newSecret"
            type="password"
            autocomplete="new-password"
            :label="t('platform.easytier.settings.networkSecret')"
            :hint="settings.hasSecret ? t('platform.easytier.settings.networkSecretHint') : t('platform.easytier.settings.networkSecretUnset')"
            persistent-hint
            density="comfortable"
          />
        </v-col>
        <v-col
          cols="12"
          sm="6"
          md="4"
        >
          <v-text-field
            v-model="form.corePath"
            :label="t('platform.easytier.settings.corePath')"
            :hint="settings.corePathResolved"
            persistent-hint
            density="comfortable"
          />
        </v-col>
        <v-col
          cols="12"
          sm="6"
          md="4"
        >
          <v-text-field
            v-model="form.rpcPortal"
            :label="t('platform.easytier.settings.rpcPortal')"
            :hint="t('platform.easytier.settings.rpcPortalHint')"
            persistent-hint
            density="comfortable"
          />
        </v-col>
        <v-col cols="12">
          <div class="text-subtitle-2">
            {{ t('platform.easytier.settings.defaultGroup') }}
          </div>
        </v-col>
        <v-col
          cols="12"
          md="6"
        >
          <v-text-field
            v-model="form.tcpPorts"
            :label="t('platform.easytier.settings.tcpPorts')"
            :hint="t('platform.easytier.settings.portsHint')"
            persistent-hint
            density="comfortable"
          />
        </v-col>
        <v-col
          cols="12"
          md="6"
        >
          <v-text-field
            v-model="form.udpPorts"
            :label="t('platform.easytier.settings.udpPorts')"
            :hint="t('platform.easytier.settings.portsHint')"
            persistent-hint
            density="comfortable"
          />
        </v-col>
        <v-col cols="12">
          <div class="text-subtitle-2">
            {{ t('platform.easytier.settings.adminGroup') }}
          </div>
          <div class="text-caption text-medium-emphasis">
            {{ t('platform.easytier.settings.adminGroupTip') }}
          </div>
        </v-col>
        <v-col
          cols="12"
          md="6"
        >
          <v-text-field
            v-model="form.adminTcpPorts"
            :label="t('platform.easytier.settings.adminTcpPorts')"
            :hint="t('platform.easytier.settings.portsHint')"
            persistent-hint
            density="comfortable"
          />
        </v-col>
        <v-col
          cols="12"
          md="6"
        >
          <v-text-field
            v-model="form.adminUdpPorts"
            :label="t('platform.easytier.settings.adminUdpPorts')"
            :hint="t('platform.easytier.settings.portsHint')"
            persistent-hint
            density="comfortable"
          />
        </v-col>
      </v-row>
      <div class="text-caption text-medium-emphasis mt-2">
        {{ t('platform.easytier.settings.effectiveTcp') }}: {{ settings.effectiveTcpPorts || '-' }}
      </div>
      <div class="text-caption text-medium-emphasis">
        {{ t('platform.easytier.settings.effectiveUdp') }}: {{ settings.effectiveUdpPorts || '-' }}
      </div>
      <div class="text-caption text-medium-emphasis">
        {{ t('platform.easytier.settings.effectiveAdminTcp') }}: {{ settings.effectiveAdminTcpPorts || '-' }}
      </div>
      <div class="text-caption text-medium-emphasis">
        {{ t('platform.easytier.settings.effectiveAdminUdp') }}: {{ settings.effectiveAdminUdpPorts || '-' }}
      </div>
      <div class="text-caption text-medium-emphasis mt-2">
        {{ t('platform.easytier.settings.adminJoinFile') }}: {{ settings.adminJoinFile || '-' }}
      </div>
    </v-card-text>
  </v-card>

  <v-card :loading="devicesLoading">
    <v-card-title>
      <div class="card-header">
        <div>{{ t('platform.easytier.devices.title') }}</div>
        <div>
          <v-btn
            class="mr-2"
            variant="tonal"
            @click="applyACL"
          >
            {{ t('platform.easytier.acl.apply') }}
          </v-btn>
          <v-btn
            variant="tonal"
            @click="showACLStats"
          >
            {{ t('platform.easytier.acl.stats') }}
          </v-btn>
        </div>
      </div>
    </v-card-title>
    <v-card-text>
      <v-alert
        color="primary"
        density="compact"
        variant="tonal"
        class="mb-4"
        :text="t('platform.easytier.devices.firstAdminTip')"
      />
      <v-alert
        v-if="unregisteredPeers.length"
        color="warning"
        density="compact"
        variant="tonal"
        class="mb-4"
      >
        <div>{{ t('platform.easytier.devices.unregistered') }}:</div>
        <div
          v-for="peer in unregisteredPeers"
          :key="peer.ipv4"
          class="text-caption"
        >
          {{ peer.ipv4 }} ({{ peer.hostname }})
        </div>
      </v-alert>

      <v-row>
        <v-col
          cols="12"
          md="3"
        >
          <v-text-field
            v-model="newDevice.name"
            :label="t('platform.easytier.devices.name')"
            density="comfortable"
            hide-details
          />
        </v-col>
        <v-col
          cols="12"
          md="2"
        >
          <v-select
            v-model="newDevice.group"
            :items="groupItems"
            :label="t('platform.easytier.devices.group')"
            density="comfortable"
            hide-details
          />
        </v-col>
        <v-col
          cols="12"
          md="2"
        >
          <v-text-field
            v-model="newDevice.virtualIP"
            :label="t('platform.easytier.devices.virtualIP')"
            :placeholder="t('platform.easytier.devices.virtualIPAuto')"
            density="comfortable"
            hide-details
          />
        </v-col>
        <v-col
          cols="12"
          md="3"
        >
          <v-text-field
            v-model="newDevice.remark"
            :label="t('platform.easytier.devices.remark')"
            density="comfortable"
            hide-details
          />
        </v-col>
        <v-col
          cols="12"
          md="2"
          class="d-flex align-center"
        >
          <v-btn
            color="primary"
            prepend-icon="ri-add-line"
            :loading="deviceCreating"
            :disabled="!newDevice.name.trim()"
            @click="createDevice"
          >
            {{ t('platform.easytier.devices.add') }}
          </v-btn>
        </v-col>
      </v-row>

      <v-sheet
        rounded
        border
        class="mt-4"
      >
        <v-table>
          <thead>
            <tr>
              <th class="text-left">
                {{ t('platform.easytier.devices.name') }}
              </th>
              <th class="text-left">
                {{ t('platform.easytier.devices.virtualIP') }}
              </th>
              <th class="text-left">
                {{ t('platform.easytier.devices.group') }}
              </th>
              <th class="text-left">
                {{ t('platform.easytier.devices.state') }}
              </th>
              <th class="text-left">
                {{ t('platform.easytier.devices.lastSeen') }}
              </th>
              <th class="text-left">
                {{ t('platform.easytier.devices.enabled') }}
              </th>
              <th class="text-right">
                {{ t('platform.easytier.devices.actions') }}
              </th>
            </tr>
          </thead>
          <tbody>
            <tr v-if="devices.length === 0">
              <td
                colspan="7"
                class="text-center text-medium-emphasis py-6"
              >
                {{ t('platform.easytier.devices.empty') }}
              </td>
            </tr>
            <tr
              v-for="device in devices"
              :key="device.id"
            >
              <td>
                {{ device.name }}
                <v-chip
                  v-if="device.isAdmin"
                  class="ml-1"
                  size="x-small"
                  color="primary"
                  label
                  variant="tonal"
                >
                  {{ t('platform.easytier.devices.admin') }}
                </v-chip>
              </td>
              <td>{{ device.virtualIP }}</td>
              <td>
                <v-select
                  :model-value="deviceGroup(device)"
                  :items="groupItems"
                  density="compact"
                  variant="underlined"
                  hide-details
                  :disabled="device.isAdmin"
                  @update:model-value="value => changeGroup(device, value)"
                />
              </td>
              <td>
                <v-chip
                  size="small"
                  label
                  variant="tonal"
                  :color="device.online ? 'success' : 'secondary'"
                >
                  {{ device.online ? t('platform.easytier.devices.online') : t('platform.easytier.devices.offline') }}
                </v-chip>
              </td>
              <td class="text-caption">
                {{ device.lastSeenAt ? new Date(device.lastSeenAt).toLocaleString() : '-' }}
              </td>
              <td>
                <v-switch
                  :model-value="device.enabled"
                  color="primary"
                  density="compact"
                  hide-details
                  @update:model-value="value => toggleDevice(device, value)"
                />
              </td>
              <td class="text-right">
                <v-btn
                  size="small"
                  variant="text"
                  @click="showClientConfig(device)"
                >
                  {{ t('platform.easytier.devices.clientConfig') }}
                </v-btn>
                <v-btn
                  size="small"
                  variant="text"
                  :disabled="device.isAdmin"
                  @click="transferAdmin(device)"
                >
                  {{ t('platform.easytier.devices.transferAdmin') }}
                </v-btn>
                <v-btn
                  size="small"
                  variant="text"
                  color="error"
                  :disabled="device.isAdmin"
                  @click="askDelete(device)"
                >
                  {{ t('platform.easytier.devices.delete') }}
                </v-btn>
              </td>
            </tr>
          </tbody>
        </v-table>
      </v-sheet>
    </v-card-text>
  </v-card>

  <v-dialog
    v-model="clientConfigDialog"
    max-width="640"
  >
    <v-card>
      <v-card-title>{{ t('platform.easytier.clientConfig.title') }}</v-card-title>
      <v-card-text>
        <v-textarea
          :model-value="clientConfigText"
          readonly
          rows="12"
          variant="outlined"
        />
        <div class="text-caption text-medium-emphasis">
          {{ t('platform.easytier.clientConfig.tip') }}
        </div>
      </v-card-text>
      <v-card-actions>
        <v-spacer />
        <v-btn
          variant="text"
          @click="clientConfigDialog = false"
        >
          {{ t('common.close') }}
        </v-btn>
        <v-btn
          color="primary"
          variant="tonal"
          @click="copyClientConfig"
        >
          {{ t('platform.easytier.clientConfig.copy') }}
        </v-btn>
      </v-card-actions>
    </v-card>
  </v-dialog>

  <v-dialog
    v-model="aclStatsDialog"
    max-width="860"
  >
    <v-card>
      <v-card-title>{{ t('platform.easytier.acl.statsTitle') }}</v-card-title>
      <v-card-text>
        <pre class="text-caption acl-stats">{{ aclStatsText }}</pre>
      </v-card-text>
      <v-card-actions>
        <v-spacer />
        <v-btn
          variant="text"
          @click="aclStatsDialog = false"
        >
          {{ t('common.close') }}
        </v-btn>
      </v-card-actions>
    </v-card>
  </v-dialog>

  <v-dialog
    v-model="deleteDialog"
    max-width="420"
  >
    <v-card>
      <v-card-title>{{ t('platform.easytier.devices.delete') }}</v-card-title>
      <v-card-text>
        {{ t('platform.easytier.devices.confirmDelete', { name: pendingDelete?.name || '' }) }}
      </v-card-text>
      <v-card-actions>
        <v-spacer />
        <v-btn
          variant="text"
          @click="deleteDialog = false"
        >
          {{ t('common.cancel') }}
        </v-btn>
        <v-btn
          color="error"
          variant="tonal"
          :loading="deviceDeleting"
          @click="confirmDelete"
        >
          {{ t('platform.easytier.devices.delete') }}
        </v-btn>
      </v-card-actions>
    </v-card>
  </v-dialog>
</template>

<script setup>
import easytierApi from "@/api/easytier.js"
import { showSnackbar } from "@/utils/snackbar.js"
import { useI18n } from "vue-i18n"


const { t } = useI18n()

const settings = ref(null)
const status = ref({})
const devices = ref([])
const unregisteredPeers = ref([])
const newDevice = reactive({ name: '', virtualIP: '', remark: '', group: 'default' })

const groupItems = [
  { title: t('platform.easytier.devices.groupDefault'), value: 'default' },
  { title: t('platform.easytier.devices.groupAdmin'), value: 'admin' },
]

const newSecret = ref('')

const statusLoading = ref(false)
const settingsLoading = ref(false)
const settingsSaving = ref(false)
const devicesLoading = ref(false)
const deviceCreating = ref(false)
const deviceDeleting = ref(false)
const actionLoading = ref(false)

const form = reactive({
  enabled: true,
  listenPort: 11010,
  virtualIP: '',
  networkName: 'easylan',
  tcpPorts: '',
  udpPorts: '',
  adminTcpPorts: '',
  adminUdpPorts: '',
  corePath: '',
  rpcPortal: '127.0.0.1:15888',
})

const clientConfigDialog = ref(false)
const clientConfigText = ref('')
const aclStatsDialog = ref(false)
const aclStatsText = ref('')
const deleteDialog = ref(false)
const pendingDelete = ref(null)

const loadSettings = async () => {
  settingsLoading.value = true

  try {
    const response = await easytierApi.settings.get()

    settings.value = response.data
    form.enabled = response.data.enabled
    form.listenPort = response.data.listenPort
    form.virtualIP = response.data.virtualIP
    form.networkName = response.data.networkName
    form.tcpPorts = response.data.tcpPorts
    form.udpPorts = response.data.udpPorts
    form.adminTcpPorts = response.data.adminTcpPorts || response.data.tcpPorts
    form.adminUdpPorts = response.data.adminUdpPorts || response.data.udpPorts
    form.corePath = response.data.corePath || ''
    form.rpcPortal = response.data.rpcPortal
    newSecret.value = ''
  } finally {
    settingsLoading.value = false
  }
}

const loadStatus = async () => {
  statusLoading.value = true

  try {
    const response = await easytierApi.status.get()

    status.value = response.data
  } finally {
    statusLoading.value = false
  }
}

const loadDevices = async () => {
  devicesLoading.value = true

  try {
    const response = await easytierApi.devices.get()

    devices.value = response.data.devices || []
    unregisteredPeers.value = response.data.unregisteredPeers || []
  } finally {
    devicesLoading.value = false
  }
}

const refreshAll = async () => {
  await Promise.all([loadSettings(), loadStatus(), loadDevices()])
}

const handleAction = async action => {
  actionLoading.value = true

  try {
    const response = await easytierApi[action].post()

    showSnackbar(response.message)
    status.value = response.data
    await loadDevices()
  } finally {
    actionLoading.value = false
  }
}

const saveSettings = async () => {
  settingsSaving.value = true

  try {
    const payload = {
      enabled: form.enabled,
      listenPort: form.listenPort,
      virtualIP: form.virtualIP,
      networkName: form.networkName,
      tcpPorts: form.tcpPorts,
      udpPorts: form.udpPorts,
      adminTcpPorts: form.adminTcpPorts,
      adminUdpPorts: form.adminUdpPorts,
      corePath: form.corePath,
      rpcPortal: form.rpcPortal,
    }

    if (newSecret.value.trim()) {
      payload.networkSecret = newSecret.value.trim()
    }

    const response = await easytierApi.settings.post(payload)

    showSnackbar(response.message)
    await refreshAll()
  } finally {
    settingsSaving.value = false
  }
}

const createDevice = async () => {
  deviceCreating.value = true

  try {
    const response = await easytierApi.devices.post({
      name: newDevice.name.trim(),
      virtualIP: newDevice.virtualIP.trim(),
      remark: newDevice.remark.trim(),
      group: newDevice.group,
    })

    showSnackbar(response.message)
    newDevice.name = ''
    newDevice.virtualIP = ''
    newDevice.remark = ''
    newDevice.group = 'default'
    await Promise.all([loadDevices(), loadSettings()])
  } finally {
    deviceCreating.value = false
  }
}

const toggleDevice = async (device, enabled) => {
  try {
    await easytierApi.deviceUpdate.post({ id: device.id, enabled })
    device.enabled = enabled
  } catch {
    await loadDevices()
  }
}

const deviceGroup = device => device.group || (device.isAdmin ? 'admin' : 'default')

const changeGroup = async (device, group) => {
  try {
    const response = await easytierApi.deviceUpdate.post({ id: device.id, group })

    showSnackbar(response.message)
    device.group = group
  } catch {
    await loadDevices()
  }
}

const transferAdmin = async device => {
  const response = await easytierApi.deviceAdmin.post({ id: device.id })

  showSnackbar(response.message)
  await Promise.all([loadDevices(), loadSettings()])
}

const askDelete = device => {
  pendingDelete.value = device
  deleteDialog.value = true
}

const confirmDelete = async () => {
  if (!pendingDelete.value) {
    return
  }

  deviceDeleting.value = true

  try {
    const response = await easytierApi.deviceDelete.post({ id: pendingDelete.value.id })

    showSnackbar(response.message)
    deleteDialog.value = false
    pendingDelete.value = null
    await loadDevices()
  } finally {
    deviceDeleting.value = false
  }
}

const showClientConfig = async device => {
  const response = await easytierApi.clientConfig.get({ deviceId: device.id })

  clientConfigText.value = JSON.stringify(response.data, null, 2)
  clientConfigDialog.value = true
}

const copyClientConfig = async () => {
  try {
    await navigator.clipboard.writeText(clientConfigText.value)
    showSnackbar(t('platform.easytier.clientConfig.copied'))
  } catch {
    showSnackbar(t('platform.easytier.clientConfig.copyFailed'), 'error')
  }
}

const applyACL = async () => {
  const response = await easytierApi.aclApply.post()

  showSnackbar(response.message)
}

const showACLStats = async () => {
  const response = await easytierApi.aclStats.get()

  aclStatsText.value = JSON.stringify(response.data, null, 2)
  aclStatsDialog.value = true
}

onMounted(refreshAll)
</script>

<style scoped>
.acl-stats {
  white-space: pre-wrap;
  word-break: break-all;
}
</style>
