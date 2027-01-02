<template>
  <v-card class="mb-4">
    <v-card-title class="mt-2">
      <div class="card-header">
        <div>
          {{ t('platform.metrics.title') }}
        </div>
        <div
          :style="mobile?{width: '100%'}:{width: '46%'}"
          class="d-flex align-center ga-2 flex-wrap"
        >
          <v-btn-toggle
            v-model="scope"
            class="flex-shrink-0"
            mandatory
            density="compact"
            variant="outlined"
            color="primary"
            @update:model-value="onScopeChange"
          >
            <v-btn
              value="container"
              size="small"
              style="min-width: 84px"
              :disabled="!containerAvailable"
            >
              {{ t('platform.metrics.scopeContainer') }}
            </v-btn>
            <v-btn
              value="host"
              size="small"
              style="min-width: 68px"
            >
              {{ t('platform.metrics.scopeHost') }}
            </v-btn>
          </v-btn-toggle>
          <v-select
            v-model="timeRange"
            :items="selectOptions"
            :loading="loading"
            density="compact"
            item-title="label"
            :label="t('platform.metrics.timeRange')"
            hide-details
            style="min-width: 130px; max-width: 170px"
            @update:model-value="getMetrics(timeRange)"
          />
          <v-btn
            v-if="!mobile"
            :loading="loading"
            color="default"
            variant="outlined"
            size="small"
            @click="getMetrics(timeRange)"
          >
            {{ t('platform.metrics.refresh') }}
          </v-btn>
        </div>
      </div>
      <div
        class="text-caption text-medium-emphasis mt-1"
        style="white-space: normal"
      >
        {{ scopeTipText }}
      </div>
    </v-card-title>
    <v-card-text>
      <v-row dense>
        <v-col
          v-for="cell in chartCells"
          :key="cell.key"
          cols="12"
          md="6"
        >
          <div class="chart-cell">
            <div class="d-flex align-center justify-space-between px-1">
              <span class="text-body-2 font-weight-medium">{{ cell.label }}</span>
              <span class="text-caption text-medium-emphasis">{{ cell.current }}</span>
            </div>
            <sc-echarts
              :option="cell.option"
              height="180px"
            />
          </div>
        </v-col>
      </v-row>
    </v-card-text>
  </v-card>
</template>

<script setup>
import platformApi from "@/api/platform.js"
import { timestamp2timeWithoutDate } from "@/utils/tools.js"
import { useDisplay } from "vuetify/framework"
import { useI18n } from "vue-i18n"

const timeRange = ref(1)
const { mobile } = useDisplay()
const { t } = useI18n()

const selectOptions = [
  {
    label: '1 ' + t('platform.metrics.hour'),
    value: 1,
  },
  {
    label: '3 ' + t('platform.metrics.hour'),
    value: 3,
  },
  {
    label: '6 ' + t('platform.metrics.hour'),
    value: 6,
  },
  {
    label: '12 ' + t('platform.metrics.hour'),
    value: 12,
  },
  {
    label: '24 ' + t('platform.metrics.hour'),
    value: 24,
  },
]

// 视角：容器内默认走容器(cgroup)口径，裸机只有宿主机；用户切换后锁定
const scope = ref('host')
const scopeLocked = ref(false)
const containerAvailable = ref(false)
const rawSamples = ref([])

const onScopeChange = () => {
  scopeLocked.value = true
  renderCharts()
}

const fmtRate = v => {
  const n = Number(v) || 0
  return n >= 1024 ? `${(n / 1024).toFixed(1)} MB/s` : `${n.toFixed(1)} KB/s`
}

const fmtBytes = b => {
  const n = Number(b) || 0
  if (n >= 1024 ** 3) return `${(n / 1024 ** 3).toFixed(1)} GB`
  if (n >= 1024 ** 2) return `${(n / 1024 ** 2).toFixed(0)} MB`
  return `${(n / 1024).toFixed(0)} KB`
}

const scopeTipText = computed(() => {
  const tip = t('platform.metrics.scopeTip')
  if (!containerAvailable.value) return tip
  const last = rawSamples.value[rawSamples.value.length - 1]
  if (!last) return tip
  if (scope.value === 'container') {
    const cpu = last.cpuLimitCores > 0 ? Number(last.cpuLimitCores).toFixed(2).replace(/\.?0+$/, '') : t('platform.metrics.unlimited')
    const mem = last.containerMemLimit > 0 ? fmtBytes(last.containerMemLimit) : t('platform.metrics.unlimited')
    return `${tip} · ${t('platform.metrics.containerLimit', { cpu, mem })}`
  }
  const hostMem = last.hostMemTotal > 0 ? fmtBytes(last.hostMemTotal) : t('platform.metrics.unlimited')
  return `${tip} · ${t('platform.metrics.hostCapacity', { cpu: last.hostCpuCores || '-', mem: hostMem })}`
})

const makeOption = (unit, seriesDefs) => ({
  animation: false,
  tooltip: {
    trigger: 'axis',
    axisPointer: { type: 'line' },
    formatter: params => params
      .map(p => `${p.seriesName}: <b>${p.value} ${unit}</b>`)
      .join('<br/>'),
  },
  legend: seriesDefs.length > 1
    ? { top: 0, right: 0, textStyle: { color: '#aaa', fontSize: 11 }, itemWidth: 14, itemHeight: 8 }
    : undefined,
  grid: {
    left: 6,
    right: 10,
    top: seriesDefs.length > 1 ? 24 : 10,
    bottom: 2,
    containLabel: true,
  },
  xAxis: {
    type: 'category',
    boundaryGap: false,
    data: [],
    axisLabel: { fontSize: 10, color: '#999' },
    axisLine: { lineStyle: { color: '#444' } },
  },
  yAxis: {
    type: 'value',
    // 百分比图表固定 0-100% 比例，避免按数据最大值自动缩放导致看起来"满格"
    ...(unit === '%' ? { min: 0, max: 100 } : { min: 0 }),
    splitLine: { lineStyle: { color: '#ffffff14' } },
    axisLabel: {
      fontSize: 10,
      color: '#999',
      formatter: unit === '%' ? '{value}%' : '{value}',
    },
  },
  series: seriesDefs.map((def, idx) => ({
    name: def.name,
    data: [],
    type: 'line',
    smooth: true,
    showSymbol: false,
    symbolSize: 5,
    lineStyle: { width: 1.6, color: def.color },
    itemStyle: { color: def.color },
    areaStyle: idx === 0 ? {
      color: {
        type: 'linear',
        x: 0,
        y: 0,
        x2: 0,
        y2: 1,
        colorStops: [
          { offset: 0, color: def.color + '55' },
          { offset: 1, color: def.color + '00' },
        ],
      },
    } : undefined,
  })),
})

// 七个小图表的响应式 option（同一时刻只渲染当前视角对应字段）
const cpuOption = ref(makeOption('%', [{ name: 'CPU', color: '#409EFF' }]))
const memoryOption = ref(makeOption('%', [{ name: 'Memory', color: '#67C23A' }]))
const networkOption = ref(makeOption('KB/s', [
  { name: t('platform.metrics.download'), color: '#F56C6C' },
  { name: t('platform.metrics.upload'), color: '#E6A23C' },
]))
const loadOption = ref(makeOption('', [{ name: t('platform.metrics.load'), color: '#00BCD4' }]))
const diskOption = ref(makeOption('%', [{ name: 'Disk', color: '#8C57FF' }]))
const diskIOOption = ref(makeOption('KB/s', [
  { name: t('platform.metrics.read'), color: '#4FC3F7' },
  { name: t('platform.metrics.write'), color: '#F48FB1' },
]))
const swapOption = ref(makeOption('%', [{ name: 'Swap', color: '#FFB74D' }]))

const lastSample = computed(() => rawSamples.value[rawSamples.value.length - 1] || {})

const chartCells = computed(() => {
  const s = lastSample.value
  const cont = scope.value === 'container' && containerAvailable.value
  const cpuVal = cont ? s.containerCpu : s.cpu
  const memVal = cont ? s.containerMemory : s.memory
  const swapVal = cont ? s.containerSwap : s.swap
  const pct = v => `${(Number(v) || 0).toFixed(1)}%`
  const fmtCores = n => {
    const v = Number(n) || 0
    return Number.isInteger(v) ? String(v) : v.toFixed(2).replace(/\.?0+$/, '')
  }
  const hostCores = Number(s.hostCpuCores) || 0
  const cpuCap = cont
    ? (s.cpuLimitCores > 0 ? t('platform.metrics.cpuLimitCores', { n: fmtCores(s.cpuLimitCores) }) : hostCores > 0 ? t('platform.metrics.cpuCores', { n: hostCores }) : '')
    : (hostCores > 0 ? t('platform.metrics.cpuCores', { n: hostCores }) : '')
  const memCurrent = cont
    ? (s.containerMemLimit > 0 ? `${fmtBytes(s.containerMemUsed)} / ${fmtBytes(s.containerMemLimit)} · ${pct(memVal)}` : `${fmtBytes(s.containerMemUsed)} · ${pct(memVal)}`)
    : (s.hostMemTotal > 0 ? `${fmtBytes(s.hostMemUsed)} / ${fmtBytes(s.hostMemTotal)} · ${pct(memVal)}` : pct(memVal))
  const swapCurrent = cont
    ? `${fmtBytes(s.containerSwapUsed)} · ${pct(swapVal)}`
    : (s.hostSwapTotal > 0 ? `${fmtBytes(s.hostSwapUsed)} / ${fmtBytes(s.hostSwapTotal)} · ${pct(swapVal)}` : pct(swapVal))
  const diskCurrent = s.diskTotal > 0 ? `${fmtBytes(s.diskUsed)} / ${fmtBytes(s.diskTotal)} · ${pct(s.disk)}` : pct(s.disk)
  const useContIO = cont && s.containerIOAvailable
  const ioRead = useContIO ? s.containerDiskReadRate : s.diskReadRate
  const ioWrite = useContIO ? s.containerDiskWriteRate : s.diskWriteRate
  return [
    { key: 'cpu', label: t('platform.metrics.cpu'), current: cpuCap ? `${pct(cpuVal)} · ${cpuCap}` : pct(cpuVal), option: cpuOption.value },
    { key: 'memory', label: t('platform.metrics.memory'), current: memCurrent, option: memoryOption.value },
    { key: 'network', label: t('platform.metrics.network'), current: `↓ ${fmtRate(s.netDownlink)} · ↑ ${fmtRate(s.netUplink)}`, option: networkOption.value },
    { key: 'load', label: t('platform.metrics.load'), current: `${(Number(s.load1) || 0).toFixed(2)} / ${(Number(s.load5) || 0).toFixed(2)} / ${(Number(s.load15) || 0).toFixed(2)}`, option: loadOption.value },
    { key: 'disk', label: t('platform.metrics.disk'), current: diskCurrent, option: diskOption.value },
    { key: 'diskIO', label: t('platform.metrics.diskIO'), current: `${t('platform.metrics.read')} ${fmtRate(ioRead)} · ${t('platform.metrics.write')} ${fmtRate(ioWrite)}`, option: diskIOOption.value },
    { key: 'swap', label: t('platform.metrics.swap'), current: swapCurrent, option: swapOption.value },
  ]
})

const renderCharts = () => {
  const samples = rawSamples.value
  const times = samples.map(i => timestamp2timeWithoutDate(i.timestamp))
  const cont = scope.value === 'container' && containerAvailable.value

  const fill = (option, seriesIdx, values) => {
    option.xAxis.data = times
    option.series[seriesIdx].data = values
  }

  fill(cpuOption.value, 0, samples.map(i => Number(cont ? i.containerCpu : i.cpu).toFixed(2)))
  fill(memoryOption.value, 0, samples.map(i => Number(cont ? i.containerMemory : i.memory).toFixed(2)))
  fill(networkOption.value, 0, samples.map(i => Number(i.netDownlink || 0).toFixed(2)))
  fill(networkOption.value, 1, samples.map(i => Number(i.netUplink || 0).toFixed(2)))
  fill(loadOption.value, 0, samples.map(i => Number(i.load1 || 0).toFixed(2)))
  fill(diskOption.value, 0, samples.map(i => Number(i.disk).toFixed(2)))
  fill(diskIOOption.value, 0, samples.map(i => Number((cont && i.containerIOAvailable ? i.containerDiskReadRate : i.diskReadRate) || 0).toFixed(2)))
  fill(diskIOOption.value, 1, samples.map(i => Number((cont && i.containerIOAvailable ? i.containerDiskWriteRate : i.diskWriteRate) || 0).toFixed(2)))
  fill(swapOption.value, 0, samples.map(i => Number(cont ? (i.containerSwap || 0) : (i.swap || 0)).toFixed(2)))
}

const loading = ref(false)

const getMetrics = range => {
  loading.value = true
  platformApi.metrics.get({ timeRange: range }).then(response => {
    rawSamples.value = Array.isArray(response.data) ? response.data : []
    containerAvailable.value = rawSamples.value.some(i => i.containerAvailable)
    // 默认视角：容器内走容器口径（用户未手动切换时）
    if (!scopeLocked.value) {
      scope.value = containerAvailable.value ? 'container' : 'host'
    }
    renderCharts()
  }).finally(() => {
    loading.value = false
  })
}

onMounted(() => {
  getMetrics(timeRange.value)
})
</script>

<style scoped>
.chart-cell {
  border: 1px solid rgba(255, 255, 255, 0.08);
  border-radius: 8px;
  padding: 6px 4px 2px;
  background: rgba(255, 255, 255, 0.02);
}
</style>
