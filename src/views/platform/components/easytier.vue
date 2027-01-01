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
            icon="ri-book-open-line"
            :title="t('platform.easytier.docs.open')"
            @click="docsDialog = true"
          />
          <v-btn
            class="mr-2"
            variant="tonal"
            icon="ri-settings-3-line"
            :title="t('platform.easytier.settings.open')"
            @click="settingsDialog = true"
          />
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
        v-if="settings"
        class="text-caption text-medium-emphasis mt-2"
      >
        {{ t('platform.easytier.settings.adminJoinFile') }}: {{ settings.adminJoinFile || '-' }}
      </div>
      <div
        v-if="status.exitError"
        class="text-error text-caption mt-2"
      >
        {{ status.exitError }}
      </div>
    </v-card-text>
  </v-card>

  <v-card
    class="mb-4"
    :loading="groupsLoading"
  >
    <v-card-title>
      <div class="card-header">
        <div>{{ t('platform.easytier.groups.title') }}</div>
        <div>
          <v-btn
            color="primary"
            prepend-icon="ri-add-line"
            @click="openNewGroup"
          >
            {{ t('platform.easytier.groups.new') }}
          </v-btn>
        </div>
      </div>
    </v-card-title>
    <v-card-text>
      <div class="text-caption text-medium-emphasis mb-3">
        {{ t('platform.easytier.groups.builtinTip') }}
      </div>
      <v-sheet
        rounded
        border
      >
        <v-table>
          <thead>
            <tr>
              <th class="text-left">
                {{ t('platform.easytier.groups.name') }}
              </th>
              <th class="text-left">
                {{ t('platform.easytier.groups.members') }}
              </th>
              <th class="text-left">
                {{ t('platform.easytier.groups.tcpPorts') }}
              </th>
              <th class="text-left">
                {{ t('platform.easytier.groups.udpPorts') }}
              </th>
              <th class="text-right">
                {{ t('platform.easytier.devices.actions') }}
              </th>
            </tr>
          </thead>
          <tbody>
            <tr v-if="groups.length === 0">
              <td
                colspan="5"
                class="text-center text-medium-emphasis py-6"
              >
                {{ t('platform.easytier.groups.empty') }}
              </td>
            </tr>
            <tr
              v-for="group in groups"
              :key="group.id"
            >
              <td>
                <span class="font-weight-medium">{{ group.remark || group.name }}</span>
                <v-chip
                  class="ml-2"
                  size="x-small"
                  label
                  variant="tonal"
                  :color="group.builtin ? 'primary' : group.roomID ? 'warning' : 'secondary'"
                >
                  {{ groupChipLabel(group) }}
                </v-chip>
                <div
                  v-if="group.remark && group.remark !== group.name"
                  class="text-caption text-medium-emphasis"
                >
                  {{ group.name }}
                </div>
                <div
                  v-if="group.roomIDs && group.roomIDs.length"
                  class="text-caption text-medium-emphasis"
                >
                  {{ t('platform.easytier.groups.linkedRooms') }}: {{ group.roomIDs.map(id => 'room-' + id).join(', ') }}
                </div>
              </td>
              <td>
                {{ group.memberCount }}
                <span
                  v-if="group.members && group.members.length"
                  class="text-caption text-medium-emphasis"
                >
                  ({{ group.members.join(', ') }})
                </span>
              </td>
              <td>
                <div>{{ group.tcpPorts || '-' }}</div>
                <div
                  v-if="group.effectiveTcpPorts && group.effectiveTcpPorts !== group.tcpPorts"
                  class="text-caption text-medium-emphasis"
                >
                  {{ t('platform.easytier.groups.effective') }}: {{ group.effectiveTcpPorts }}
                </div>
              </td>
              <td>
                <div>{{ group.udpPorts || '-' }}</div>
                <div
                  v-if="group.effectiveUdpPorts && group.effectiveUdpPorts !== group.udpPorts"
                  class="text-caption text-medium-emphasis"
                >
                  {{ t('platform.easytier.groups.effective') }}: {{ group.effectiveUdpPorts }}
                </div>
              </td>
              <td class="text-right">
                <v-btn
                  size="small"
                  variant="text"
                  color="primary"
                  @click="openGroupSubscribe(group)"
                >
                  {{ t('platform.easytier.groups.subscribe') }}
                </v-btn>
                <v-btn
                  size="small"
                  variant="text"
                  @click="openEditGroup(group)"
                >
                  {{ t('platform.easytier.groups.edit') }}
                </v-btn>
                <v-btn
                  v-if="!group.builtin && !group.roomID"
                  size="small"
                  variant="text"
                  color="error"
                  @click="askDeleteGroup(group)"
                >
                  {{ t('platform.easytier.groups.delete') }}
                </v-btn>
              </td>
            </tr>
          </tbody>
        </v-table>
      </v-sheet>
    </v-card-text>
  </v-card>

  <v-card
    class="mb-4"
    :loading="devicesLoading"
  >
    <v-card-title>
      <div class="card-header">
        <div>{{ t('platform.easytier.devices.title') }}</div>
        <div>
          <v-btn
            variant="tonal"
            @click="applyACL"
          >
            {{ t('platform.easytier.acl.apply') }}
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

      <v-row class="mt-1">
        <v-col
          cols="12"
          md="3"
        >
          <v-text-field
            v-model="batchDevice.prefix"
            :label="t('platform.easytier.devices.batchPrefix')"
            :hint="t('platform.easytier.devices.batchHint')"
            persistent-hint
            density="comfortable"
          />
        </v-col>
        <v-col
          cols="12"
          md="2"
        >
          <v-text-field
            v-model.number="batchDevice.count"
            :label="t('platform.easytier.devices.batchCount')"
            type="number"
            min="1"
            max="500"
            density="comfortable"
            hide-details
          />
        </v-col>
        <v-col
          cols="12"
          md="2"
        >
          <v-text-field
            v-model="batchDevice.startIP"
            :label="t('platform.easytier.devices.batchStartIP')"
            :placeholder="t('platform.easytier.devices.virtualIPAuto')"
            density="comfortable"
            hide-details
          />
        </v-col>
        <v-col
          cols="12"
          md="2"
        >
          <v-select
            v-model="batchDevice.group"
            :items="groupItems"
            :label="t('platform.easytier.devices.group')"
            density="comfortable"
            hide-details
          />
        </v-col>
        <v-col
          cols="12"
          md="5"
          class="d-flex align-center"
        >
          <v-btn
            color="primary"
            variant="tonal"
            prepend-icon="ri-stack-line"
            :loading="batchCreating"
            :disabled="!batchDevice.count || batchDevice.count < 1"
            @click="createDevicesBatch"
          >
            {{ t('platform.easytier.devices.batchAdd') }}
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
                {{ t('platform.easytier.devices.traffic') }}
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
                colspan="8"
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
                {{ trafficText(device) }}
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
                  @click="askRotateSecret(device)"
                >
                  {{ t('platform.easytier.devices.rotateSecret') }}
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

  <v-card :loading="statsLoading">
    <v-card-title>
      <div class="card-header">
        <div>{{ t('platform.easytier.stats.title') }}</div>
        <div>
          <v-btn
            variant="tonal"
            prepend-icon="ri-refresh-line"
            :loading="statsLoading"
            @click="loadStats"
          >
            {{ t('platform.easytier.stats.refresh') }}
          </v-btn>
        </div>
      </div>
    </v-card-title>
    <v-card-text>
      <div class="text-caption text-medium-emphasis mb-3">
        {{ t('platform.easytier.stats.hint') }}
      </div>
      <v-alert
        v-if="!stats.running"
        color="secondary"
        density="compact"
        variant="tonal"
        :text="t('platform.easytier.stats.notRunning')"
      />
      <v-sheet
        v-else
        rounded
        border
      >
        <v-table>
          <thead>
            <tr>
              <th class="text-left">
                {{ t('platform.easytier.stats.rule') }}
              </th>
              <th class="text-left">
                {{ t('platform.easytier.stats.protocol') }}
              </th>
              <th class="text-left">
                {{ t('platform.easytier.stats.ports') }}
              </th>
              <th class="text-left">
                {{ t('platform.easytier.stats.action') }}
              </th>
              <th class="text-right">
                {{ t('platform.easytier.stats.packets') }}
              </th>
              <th class="text-right">
                {{ t('platform.easytier.stats.bytes') }}
              </th>
            </tr>
          </thead>
          <tbody>
            <tr v-if="statsRules.length === 0">
              <td
                colspan="6"
                class="text-center text-medium-emphasis py-6"
              >
                {{ t('platform.easytier.stats.empty') }}
              </td>
            </tr>
            <tr
              v-for="rule in statsRules"
              :key="rule.name + rule.priority"
            >
              <td class="text-caption font-weight-medium">
                {{ rule.name }}
              </td>
              <td>{{ rule.protocol || '-' }}</td>
              <td class="text-caption">
                {{ rule.ports && rule.ports.length ? rule.ports.join(', ') : '-' }}
              </td>
              <td>
                <v-chip
                  size="small"
                  label
                  variant="tonal"
                  :color="rule.action === 'Drop' ? 'error' : 'success'"
                >
                  {{ rule.action === 'Drop' ? t('platform.easytier.stats.drop') : t('platform.easytier.stats.allow') }}
                </v-chip>
              </td>
              <td class="text-right">
                {{ rule.packets ?? 0 }}
              </td>
              <td class="text-right">
                {{ formatBytes(rule.bytes) }}
              </td>
            </tr>
          </tbody>
        </v-table>
      </v-sheet>
    </v-card-text>
  </v-card>

  <v-dialog
    v-model="settingsDialog"
    max-width="720"
  >
    <v-card>
      <v-card-title>{{ t('platform.easytier.settings.title') }}</v-card-title>
      <v-divider />
      <v-card-text>
        <v-alert
          color="primary"
          density="compact"
          variant="tonal"
          class="mb-4"
          :text="t('platform.easytier.settings.portsToGroups')"
        />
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
              :model-value="settings ? settings.mgmtPort : ''"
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
            <v-select
              v-model="form.listenPortMode"
              :items="listenPortModeItems"
              :label="t('platform.easytier.settings.listenPortMode')"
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
              :disabled="form.listenPortMode === 'env'"
              :hint="settings ? (form.listenPortMode === 'env' ? t('platform.easytier.settings.listenPortEnvHint', { port: settings.serverPortEnv || '-' }) : t('platform.easytier.settings.listenPortHint', { port: settings.listenPortEnvDefault })) : ''"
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
              :hint="settings ? `${t('platform.easytier.settings.virtualSubnet')}: ${settings.virtualSubnet}` : ''"
              persistent-hint
              density="comfortable"
            />
          </v-col>
          <v-col
            cols="12"
            sm="6"
            md="4"
          >
            <v-select
              v-model="form.virtualPrefixLen"
              :items="prefixLenItems"
              :label="t('platform.easytier.settings.virtualPrefixLen')"
              :hint="settings ? `${t('platform.easytier.settings.virtualCapacity')}: ${settings.virtualCapacity || '-'} · ${t('platform.easytier.settings.virtualPrefixHint')}` : ''"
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
              :hint="settings && settings.hasSecret ? t('platform.easytier.settings.networkSecretHint') : t('platform.easytier.settings.networkSecretUnset')"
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
              :hint="settings ? settings.corePathResolved : ''"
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
          <v-col
            cols="12"
            sm="6"
            md="4"
          >
            <v-switch
              v-model="form.wgEnabled"
              :label="t('platform.easytier.settings.wgEnabled')"
              :hint="t('platform.easytier.settings.wgTip')"
              persistent-hint
              density="comfortable"
              hide-details="auto"
              color="primary"
            />
          </v-col>
          <v-col
            cols="12"
            sm="6"
            md="4"
          >
            <v-number-input
              v-model="form.wgPort"
              :label="t('platform.easytier.settings.wgPort')"
              :hint="t('platform.easytier.settings.wgPortHint', { port: settings?.effectiveWgPort || form.listenPort + 1 })"
              persistent-hint
              :min="0"
              :max="65535"
              density="comfortable"
              :disabled="!form.wgEnabled"
            />
          </v-col>
        </v-row>
      </v-card-text>
      <v-divider />
      <v-card-actions>
        <v-spacer />
        <v-btn
          variant="text"
          @click="settingsDialog = false"
        >
          {{ t('common.cancel') }}
        </v-btn>
        <v-btn
          color="primary"
          :loading="settingsSaving"
          @click="saveSettings"
        >
          {{ t('platform.easytier.settings.save') }}
        </v-btn>
      </v-card-actions>
    </v-card>
  </v-dialog>

  <v-dialog
    v-model="groupDialog"
    max-width="640"
  >
    <v-card>
      <v-card-title>
        {{ groupForm.original ? t('platform.easytier.groups.edit') : t('platform.easytier.groups.new') }}
      </v-card-title>
      <v-divider />
      <v-card-text>
        <v-alert
          color="primary"
          density="compact"
          variant="tonal"
          class="mb-4"
          :text="t('platform.easytier.groups.reservedTip', { mgmt: settings?.mgmtPort ?? '-', rpc: rpcPort, listen: form.listenPort })"
        />
        <v-alert
          v-if="groupForm.roomID"
          color="warning"
          density="compact"
          variant="tonal"
          class="mb-4"
          :text="t('platform.easytier.groups.roomManagedTip')"
        />
        <v-alert
          v-if="groupForm.original === 'default'"
          color="info"
          density="compact"
          variant="tonal"
          class="mb-4"
          :text="t('platform.easytier.groups.defaultTip')"
        />
        <v-alert
          v-if="groupForm.original === 'proxy'"
          color="info"
          density="compact"
          variant="tonal"
          class="mb-4"
          :text="t('platform.easytier.groups.proxyTip')"
        />
        <v-row>
          <v-col cols="12">
            <v-text-field
              v-model="groupForm.name"
              :label="t('platform.easytier.groups.name')"
              :hint="t('platform.easytier.groups.nameHint')"
              :disabled="groupForm.builtin || !!groupForm.roomID"
              persistent-hint
              density="comfortable"
            />
          </v-col>
          <v-col
            v-if="!groupForm.builtin && !groupForm.roomID"
            cols="12"
          >
            <v-select
              v-model="groupForm.roomIDs"
              :items="roomGroupOptions"
              :label="t('platform.easytier.groups.roomsLabel')"
              :hint="t('platform.easytier.groups.roomsHint')"
              persistent-hint
              multiple
              chips
              density="comfortable"
            />
          </v-col>
          <v-col
            cols="12"
            md="6"
          >
            <v-text-field
              v-model="groupForm.tcpPorts"
              :label="t('platform.easytier.groups.tcpPorts')"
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
              v-model="groupForm.udpPorts"
              :label="t('platform.easytier.groups.udpPorts')"
              :hint="t('platform.easytier.settings.portsHint')"
              persistent-hint
              density="comfortable"
            />
          </v-col>
          <v-col
            v-if="groupForm.original"
            cols="12"
          >
            <div class="text-caption text-medium-emphasis mb-1">
              {{ t('platform.easytier.groups.members') }}
            </div>
            <div v-if="groupForm.members.length">
              <v-chip
                v-for="member in groupForm.members"
                :key="member"
                size="small"
                label
                variant="tonal"
                class="mr-1 mb-1"
              >
                {{ member }}
              </v-chip>
            </div>
            <div
              v-else
              class="text-caption text-medium-emphasis"
            >
              {{ t('platform.easytier.groups.noMembers') }}
            </div>
            <div
              v-if="groupForm.builtin"
              class="text-caption text-medium-emphasis mt-1"
            >
              {{ t('platform.easytier.groups.builtinTip') }}
            </div>
          </v-col>
        </v-row>
      </v-card-text>
      <v-divider />
      <v-card-actions>
        <v-spacer />
        <v-btn
          variant="text"
          @click="groupDialog = false"
        >
          {{ t('common.cancel') }}
        </v-btn>
        <v-btn
          color="primary"
          :loading="groupSaving"
          @click="saveGroup"
        >
          {{ t('platform.easytier.settings.save') }}
        </v-btn>
      </v-card-actions>
    </v-card>
  </v-dialog>

  <v-dialog
    v-model="deleteGroupDialog"
    max-width="420"
  >
    <v-card>
      <v-card-title>{{ t('platform.easytier.groups.delete') }}</v-card-title>
      <v-card-text>
        {{ t('platform.easytier.groups.confirmDelete', { name: pendingGroup?.name || '' }) }}
      </v-card-text>
      <v-card-actions>
        <v-spacer />
        <v-btn
          variant="text"
          @click="deleteGroupDialog = false"
        >
          {{ t('common.cancel') }}
        </v-btn>
        <v-btn
          color="error"
          variant="tonal"
          :loading="groupDeleting"
          @click="confirmDeleteGroup"
        >
          {{ t('platform.easytier.groups.delete') }}
        </v-btn>
      </v-card-actions>
    </v-card>
  </v-dialog>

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
        <v-text-field
          :model-value="subscribeUrl"
          :label="t('platform.easytier.clientConfig.subTitle')"
          readonly
          variant="outlined"
          density="compact"
          class="mt-4"
          hide-details
        />
        <div class="text-caption text-medium-emphasis mt-1">
          {{ t('platform.easytier.clientConfig.subTip') }}
        </div>
        <v-text-field
          :model-value="easytierSubscribeUrl"
          :label="t('platform.easytier.clientConfig.subEtTitle')"
          readonly
          variant="outlined"
          density="compact"
          class="mt-4"
          hide-details
        />
        <div class="text-caption text-medium-emphasis mt-1">
          {{ t('platform.easytier.clientConfig.subEtTip') }}
        </div>
        <template v-if="settings?.wgEnabled">
          <v-text-field
            :model-value="v2raySubscribeUrl"
            :label="t('platform.easytier.clientConfig.subV2rayTitle')"
            readonly
            variant="outlined"
            density="compact"
            class="mt-4"
            hide-details
          />
          <div class="text-caption text-medium-emphasis mt-1">
            {{ t('platform.easytier.clientConfig.subV2rayTip') }}
          </div>
          <v-text-field
            :model-value="wgSubscribeUrl"
            :label="t('platform.easytier.clientConfig.subWgTitle')"
            readonly
            variant="outlined"
            density="compact"
            class="mt-4"
            hide-details
          />
        </template>
      </v-card-text>
      <v-card-actions>
        <v-btn
          variant="text"
          color="warning"
          :loading="subscribeRotating"
          @click="rotateSubscribeLink"
        >
          {{ t('platform.easytier.clientConfig.subRotate') }}
        </v-btn>
        <v-spacer />
        <v-btn
          variant="text"
          @click="clientConfigDialog = false"
        >
          {{ t('common.close') }}
        </v-btn>
        <v-btn
          color="success"
          variant="tonal"
          @click="copySubscribeLink"
        >
          {{ t('platform.easytier.clientConfig.subCopy') }}
        </v-btn>
        <v-btn
          color="success"
          variant="tonal"
          @click="copyEasytierSubscribeLink"
        >
          {{ t('platform.easytier.clientConfig.subEtCopy') }}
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
    v-model="groupSubscribeDialog"
    max-width="640"
  >
    <v-card>
      <v-card-title>{{ t('platform.easytier.groups.subscribeTitle') }}：{{ groupSubscribeGroup }}</v-card-title>
      <v-card-text>
        <v-text-field
          :model-value="groupSubscribeUrl"
          :label="t('platform.easytier.clientConfig.subEtTitle')"
          readonly
          variant="outlined"
          density="compact"
          hide-details
        />
        <div class="text-caption text-medium-emphasis mt-1">
          {{ t('platform.easytier.groups.subscribeTip', { count: groupSubscribeCount }) }}
        </div>
        <v-text-field
          v-if="settings?.wgEnabled"
          :model-value="groupV2raySubscribeUrl"
          :label="t('platform.easytier.clientConfig.subV2rayTitle')"
          readonly
          variant="outlined"
          density="compact"
          class="mt-4"
          hide-details
        />
      </v-card-text>
      <v-card-actions>
        <v-btn
          variant="text"
          color="warning"
          :loading="groupSubscribeRotating"
          @click="rotateGroupSubscribeLink"
        >
          {{ t('platform.easytier.clientConfig.subRotate') }}
        </v-btn>
        <v-spacer />
        <v-btn
          variant="text"
          @click="groupSubscribeDialog = false"
        >
          {{ t('common.close') }}
        </v-btn>
        <v-btn
          color="success"
          variant="tonal"
          @click="copyGroupSubscribeLink"
        >
          {{ t('platform.easytier.clientConfig.subEtCopy') }}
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

  <v-dialog
    v-model="rotateSecretDialog"
    max-width="420"
  >
    <v-card>
      <v-card-title>{{ t('platform.easytier.devices.rotateSecret') }}</v-card-title>
      <v-card-text>
        {{ t('platform.easytier.devices.confirmRotateSecret', { name: pendingRotate?.name || '' }) }}
      </v-card-text>
      <v-card-actions>
        <v-spacer />
        <v-btn
          variant="text"
          @click="rotateSecretDialog = false"
        >
          {{ t('common.cancel') }}
        </v-btn>
        <v-btn
          color="primary"
          variant="tonal"
          :loading="secretRotating"
          @click="confirmRotateSecret"
        >
          {{ t('platform.easytier.devices.rotateSecret') }}
        </v-btn>
      </v-card-actions>
    </v-card>
  </v-dialog>
  <v-dialog
    v-model="docsDialog"
    max-width="760"
    scrollable
  >
    <v-card>
      <v-card-title>{{ t('platform.easytier.docs.title') }}</v-card-title>
      <v-divider />
      <v-card-text>
        <div
          v-for="section in docSections"
          :key="section.title"
          class="mb-5"
        >
          <div class="text-subtitle-2 mb-1">
            {{ section.title }}
          </div>
          <div
            class="text-body-2"
            style="white-space: pre-line"
          >
            {{ section.body }}
          </div>
        </div>
      </v-card-text>
      <v-divider />
      <v-card-actions>
        <v-spacer />
        <v-btn
          variant="text"
          @click="docsDialog = false"
        >
          {{ t('common.close') }}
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
const groups = ref([])
const unregisteredPeers = ref([])
const newDevice = reactive({ name: '', virtualIP: '', remark: '', group: 'default' })

const groupChipLabel = group => {
  if (group.roomID) {
    return t('platform.easytier.groups.roomGroup')
  }

  if (!group.builtin) {
    return t('platform.easytier.groups.custom')
  }

  if (group.name === 'admin') {
    return t('platform.easytier.groups.builtinAdmin')
  }
  if (group.name === 'proxy') {
    return t('platform.easytier.groups.builtinProxy')
  }
  return t('platform.easytier.groups.builtinDefault')
}

// 可关联的房间 = 已同步的房间托管组（建房间时自动出现）
const roomGroupOptions = computed(() =>
  groups.value
    .filter(group => group.roomID > 0)
    .map(group => ({
      title: `${group.remark || group.name}（${group.name}）`,
      value: group.roomID,
    })),
)

const groupItems = computed(() =>
  groups.value.map(group => ({
    title: group.remark || group.name,
    value: group.name,
  })),
)

const rpcPort = computed(() => {
  const portal = settings.value?.rpcPortal || ''

  return portal.split(':').pop() || '-'
})

const newSecret = ref('')

const statusLoading = ref(false)
const settingsLoading = ref(false)
const settingsSaving = ref(false)
const devicesLoading = ref(false)
const groupsLoading = ref(false)
const deviceCreating = ref(false)
const deviceDeleting = ref(false)
const actionLoading = ref(false)

const form = reactive({
  enabled: true,
  listenPort: 11010,
  listenPortMode: 'manual',
  virtualIP: '',
  virtualPrefixLen: 24,
  networkName: 'easylan',
  corePath: '',
  rpcPortal: '127.0.0.1:15888',
  wgEnabled: false,
  wgPort: 0,
})

// 接入端口模式：env=自动跟随环境变量 SERVER_PORT（端口框禁用、改了也拉回），manual=手动指定以面板值为准
const listenPortModeItems = computed(() => [
  { title: t('platform.easytier.settings.listenPortModeEnv'), value: 'env' },
  { title: t('platform.easytier.settings.listenPortModeManual'), value: 'manual' },
])

// 虚拟网段大小档位：前缀越小地址越多（/24 约 253 台、/20 约 4093 台、/16 约 6.5 万台）
const prefixLenItems = computed(() => [
  { title: t('platform.easytier.settings.prefix24'), value: 24 },
  { title: t('platform.easytier.settings.prefix20'), value: 20 },
  { title: t('platform.easytier.settings.prefix16'), value: 16 },
])

const docsDialog = ref(false)
const docSections = computed(() => [
  { title: t('platform.easytier.docs.connectTitle'), body: t('platform.easytier.docs.connect') },
  { title: t('platform.easytier.docs.groupsTitle'), body: t('platform.easytier.docs.groups') },
  { title: t('platform.easytier.docs.proxyTitle'), body: t('platform.easytier.docs.proxy') },
  { title: t('platform.easytier.docs.keysTitle'), body: t('platform.easytier.docs.keys') },
  { title: t('platform.easytier.docs.limitsTitle'), body: t('platform.easytier.docs.limits') },
  { title: t('platform.easytier.docs.troubleshootTitle'), body: t('platform.easytier.docs.troubleshoot') },
])

const settingsDialog = ref(false)
const clientConfigDialog = ref(false)
const clientConfigText = ref('')
const deleteDialog = ref(false)
const pendingDelete = ref(null)

const groupDialog = ref(false)
const groupSaving = ref(false)
const deleteGroupDialog = ref(false)
const groupDeleting = ref(false)
const pendingGroup = ref(null)

const groupForm = reactive({
  original: '',
  name: '',
  tcpPorts: '',
  udpPorts: '',
  builtin: false,
  roomID: 0,
  roomIDs: [],
  members: [],
})

const stats = ref({ running: false, rules: [] })
const statsLoading = ref(false)
const statsRules = computed(() => stats.value.rules || [])

const loadSettings = async () => {
  settingsLoading.value = true

  try {
    const response = await easytierApi.settings.get()

    settings.value = response.data
    form.enabled = response.data.enabled
    form.listenPort = response.data.listenPort
    form.listenPortMode = response.data.listenPortMode === 'env' ? 'env' : 'manual'
    form.virtualIP = response.data.virtualIP
    form.virtualPrefixLen = response.data.virtualPrefixLen || 24
    form.networkName = response.data.networkName
    form.corePath = response.data.corePath || ''
    form.rpcPortal = response.data.rpcPortal
    form.wgEnabled = !!response.data.wgEnabled
    form.wgPort = response.data.wgPort || 0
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

const loadGroups = async () => {
  groupsLoading.value = true

  try {
    const response = await easytierApi.groups.get()

    groups.value = response.data || []
  } finally {
    groupsLoading.value = false
  }
}

const loadStats = async () => {
  statsLoading.value = true

  try {
    const response = await easytierApi.aclStats.get()

    stats.value = response.data || { running: false, rules: [] }
  } catch {
    stats.value = { running: false, rules: [] }
  } finally {
    statsLoading.value = false
  }
}

const refreshAll = async () => {
  await Promise.all([loadSettings(), loadStatus(), loadDevices(), loadGroups(), loadStats()])
}

const handleAction = async action => {
  actionLoading.value = true

  try {
    const response = await easytierApi[action].post()

    showSnackbar(response.message)
    status.value = response.data
    await Promise.all([loadDevices(), loadStats()])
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
      listenPortMode: form.listenPortMode,
      virtualIP: form.virtualIP,
      virtualPrefixLen: form.virtualPrefixLen,
      networkName: form.networkName,
      corePath: form.corePath,
      rpcPortal: form.rpcPortal,
      wgEnabled: form.wgEnabled,
      wgPort: form.wgPort || 0,
    }

    if (newSecret.value.trim()) {
      payload.networkSecret = newSecret.value.trim()
    }

    const response = await easytierApi.settings.post(payload)

    showSnackbar(response.message)
    settingsDialog.value = false
    await refreshAll()
  } finally {
    settingsSaving.value = false
  }
}

const openNewGroup = () => {
  groupForm.original = ''
  groupForm.name = ''
  groupForm.tcpPorts = ''
  groupForm.udpPorts = ''
  groupForm.builtin = false
  groupForm.roomID = 0
  groupForm.roomIDs = []
  groupForm.members = []
  groupDialog.value = true
}

const openEditGroup = group => {
  groupForm.original = group.name
  groupForm.name = group.name
  groupForm.tcpPorts = group.tcpPorts || ''
  groupForm.udpPorts = group.udpPorts || ''
  groupForm.builtin = !!group.builtin
  groupForm.roomID = group.roomID || 0
  groupForm.roomIDs = [...(group.roomIDs || [])]
  groupForm.members = group.members || []
  groupDialog.value = true
}

const saveGroup = async () => {
  groupSaving.value = true

  try {
    let response

    if (groupForm.original) {
      response = await easytierApi.groupUpdate.post({
        name: groupForm.original,
        newName: groupForm.name.trim() !== groupForm.original ? groupForm.name.trim() : '',
        tcpPorts: groupForm.tcpPorts.trim(),
        udpPorts: groupForm.udpPorts.trim(),
        roomIDs: groupForm.roomIDs,
      })
    } else {
      response = await easytierApi.groups.post({
        name: groupForm.name.trim(),
        tcpPorts: groupForm.tcpPorts.trim(),
        udpPorts: groupForm.udpPorts.trim(),
        roomIDs: groupForm.roomIDs,
      })
    }

    showSnackbar(response.message)
    groupDialog.value = false
    await Promise.all([loadGroups(), loadDevices()])
  } finally {
    groupSaving.value = false
  }
}

const askDeleteGroup = group => {
  pendingGroup.value = group
  deleteGroupDialog.value = true
}

const confirmDeleteGroup = async () => {
  if (!pendingGroup.value) {
    return
  }

  groupDeleting.value = true

  try {
    const response = await easytierApi.groupDelete.post({ name: pendingGroup.value.name })

    showSnackbar(response.message)
    deleteGroupDialog.value = false
    pendingGroup.value = null
    await Promise.all([loadGroups(), loadDevices()])
  } finally {
    groupDeleting.value = false
  }
}

const batchDevice = reactive({ prefix: 'player', count: 10, group: 'default', startIP: '' })
const batchCreating = ref(false)

const createDevicesBatch = async () => {
  batchCreating.value = true

  try {
    const response = await easytierApi.devicesBatch.post({
      namePrefix: batchDevice.prefix.trim(),
      count: Number(batchDevice.count) || 0,
      group: batchDevice.group,
      startIP: batchDevice.startIP.trim() || undefined,
    })
    showSnackbar(response.message)
    await Promise.all([loadDevices(), loadSettings(), loadGroups()])
  } finally {
    batchCreating.value = false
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
    await Promise.all([loadDevices(), loadSettings(), loadGroups()])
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
    await loadGroups()
  } catch {
    await loadDevices()
  }
}

const trafficText = device => {
  if (!device.online || !device.rxBytes) {
    return '-'
  }

  const lat = device.latMs && device.latMs !== '-' ? ` · ${device.latMs} ms` : ''

  return `${device.rxBytes} ↓ · ${device.txBytes || '-'} ↑${lat}`
}

const formatBytes = bytes => {
  const n = Number(bytes) || 0

  if (n < 1024) {
    return `${n} B`
  }

  if (n < 1024 * 1024) {
    return `${(n / 1024).toFixed(1)} KB`
  }

  return `${(n / (1024 * 1024)).toFixed(2)} MB`
}

const transferAdmin = async device => {
  const response = await easytierApi.deviceAdmin.post({ id: device.id })

  showSnackbar(response.message)
  await Promise.all([loadDevices(), loadSettings(), loadGroups()])
}

const askDelete = device => {
  pendingDelete.value = device
  deleteDialog.value = true
}

const rotateSecretDialog = ref(false)
const pendingRotate = ref(null)
const secretRotating = ref(false)

const askRotateSecret = device => {
  pendingRotate.value = device
  rotateSecretDialog.value = true
}

const confirmRotateSecret = async () => {
  if (!pendingRotate.value) {
    return
  }

  secretRotating.value = true

  try {
    const response = await easytierApi.deviceUpdate.post({ id: pendingRotate.value.id, rotateSecret: true })

    showSnackbar(response.message)
    rotateSecretDialog.value = false
    pendingRotate.value = null
    await loadDevices()
  } finally {
    secretRotating.value = false
  }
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
    await Promise.all([loadDevices(), loadGroups()])
  } finally {
    deviceDeleting.value = false
  }
}

const subscribeUrl = ref('')
// 同一设备令牌的不同下发格式：默认 toml，?format=easytier 为 EasyTier 客户端订阅行，
// ?format=v2ray / ?format=wg 为 WG 门户开启时的 v2rayN 订阅行 / 标准 .conf
const easytierSubscribeUrl = computed(() => (subscribeUrl.value ? `${subscribeUrl.value}?format=easytier` : ''))
const v2raySubscribeUrl = computed(() => (subscribeUrl.value ? `${subscribeUrl.value}?format=v2ray` : ''))
const wgSubscribeUrl = computed(() => (subscribeUrl.value ? `${subscribeUrl.value}?format=wg` : ''))
const subscribeDeviceID = ref(0)
const subscribeRotating = ref(false)

const loadSubscribeLink = async (deviceId, reset) => {
  const response = await easytierApi.subscribe.post({ deviceId, reset: !!reset })
  if (response.code === 200 && response.data) {
    const { path, listenPort } = response.data
    if (listenPort) {
      // 同端口订阅服务在接入端口号的 TCP 上（与 UDP 隧道同号）：链接拼当前主机名 + 该端口
      const host = location.hostname.includes(':') ? `[${location.hostname}]` : location.hostname

      subscribeUrl.value = `http://${host}:${listenPort}${path}`
    } else {
      subscribeUrl.value = `${location.origin}${path}`
    }

    return true
  }
  showSnackbar(response.message, 'error')

  return false
}

const showClientConfig = async device => {
  const response = await easytierApi.clientConfig.get({ deviceId: device.id })

  clientConfigText.value = JSON.stringify(response.data, null, 2)
  subscribeDeviceID.value = device.id
  subscribeUrl.value = ''
  clientConfigDialog.value = true
  await loadSubscribeLink(device.id, false)
}

const copySubscribeLink = async () => {
  try {
    await navigator.clipboard.writeText(subscribeUrl.value)
    showSnackbar(t('platform.easytier.clientConfig.subCopied'))
  } catch {
    showSnackbar(t('platform.easytier.clientConfig.copyFailed'), 'error')
  }
}

const rotateSubscribeLink = async () => {
  subscribeRotating.value = true
  try {
    if (await loadSubscribeLink(subscribeDeviceID.value, true)) {
      showSnackbar(t('platform.easytier.clientConfig.subRotated'))
    }
  } finally {
    subscribeRotating.value = false
  }
}

const copyEasytierSubscribeLink = async () => {
  try {
    await navigator.clipboard.writeText(easytierSubscribeUrl.value)
    showSnackbar(t('platform.easytier.clientConfig.subCopied'))
  } catch {
    showSnackbar(t('platform.easytier.clientConfig.copyFailed'), 'error')
  }
}

// 组订阅：组级令牌，一次拉取组内全部启用设备的服务器行（默认 easytier:// 行）
const groupSubscribeDialog = ref(false)
const groupSubscribeGroup = ref('')
const groupSubscribeUrl = ref('')
const groupSubscribeCount = ref(0)
const groupSubscribeRotating = ref(false)
const groupV2raySubscribeUrl = computed(() => (groupSubscribeUrl.value ? `${groupSubscribeUrl.value}?format=v2ray` : ''))

const buildSubscribeFullUrl = (path, listenPort) => {
  if (listenPort) {
    const host = location.hostname.includes(':') ? `[${location.hostname}]` : location.hostname
    return `http://${host}:${listenPort}${path}`
  }
  return `${location.origin}${path}`
}

const loadGroupSubscribeLink = async (groupName, reset) => {
  const response = await easytierApi.groupSubscribe.post({ group: groupName, reset: !!reset })
  if (response.code === 200 && response.data) {
    groupSubscribeUrl.value = buildSubscribeFullUrl(response.data.path, response.data.listenPort)
    groupSubscribeCount.value = response.data.deviceCount || 0
    return true
  }
  return false
}

const openGroupSubscribe = async group => {
  groupSubscribeGroup.value = group.name
  groupSubscribeUrl.value = ''
  groupSubscribeCount.value = 0
  groupSubscribeDialog.value = true
  await loadGroupSubscribeLink(group.name, false)
}

const rotateGroupSubscribeLink = async () => {
  groupSubscribeRotating.value = true
  try {
    if (await loadGroupSubscribeLink(groupSubscribeGroup.value, true)) {
      showSnackbar(t('platform.easytier.clientConfig.subRotated'))
    }
  } finally {
    groupSubscribeRotating.value = false
  }
}

const copyGroupSubscribeLink = async () => {
  try {
    await navigator.clipboard.writeText(groupSubscribeUrl.value)
    showSnackbar(t('platform.easytier.groups.subscribeCopied'))
  } catch {
    showSnackbar(t('platform.easytier.clientConfig.copyFailed'), 'error')
  }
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
  await loadStats()
}

onMounted(refreshAll)
</script>
