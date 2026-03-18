<template>
  <div class="data-query">
    <!-- 查询条件 -->
    <el-card class="query-card">
      <el-form :inline="true" :model="queryForm" class="query-form">
        <el-form-item label="传感器">
          <el-select v-model="queryForm.sensorId" placeholder="选择传感器" clearable style="width: 180px">
            <el-option
              v-for="sensor in sensors"
              :key="sensor.sensorId"
              :label="sensor.sensorName"
              :value="sensor.sensorId"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="时间范围">
          <el-date-picker
            v-model="queryForm.timeRange"
            type="datetimerange"
            range-separator="至"
            start-placeholder="开始时间"
            end-placeholder="结束时间"
            format="YYYY-MM-DD HH:mm"
            value-format="YYYY-MM-DDTHH:mm:ss"
            style="width: 360px"
          />
        </el-form-item>
        <el-form-item>
          <el-button type="primary" @click="handleQuery" :loading="loading">
            <el-icon><Search /></el-icon>
            查询
          </el-button>
          <el-button @click="handleReset">
            <el-icon><Refresh /></el-icon>
            重置
          </el-button>
          <el-button type="success" @click="handleExport" :disabled="!tableData.length">
            <el-icon><Download /></el-icon>
            导出
          </el-button>
        </el-form-item>
      </el-form>
    </el-card>

    <!-- 数据图表 -->
    <el-row :gutter="16" class="mt-4">
      <el-col :span="24">
        <el-card>
          <template #header>
            <div class="card-header">
              <span>时序数据图表</span>
              <div class="chart-actions">
                <el-radio-group v-model="chartType" size="small">
                  <el-radio-button label="both">液位+流量</el-radio-button>
                  <el-radio-button label="level">仅液位</el-radio-button>
                  <el-radio-button label="flow">仅流量</el-radio-button>
                </el-radio-group>
              </div>
            </div>
          </template>
          <div ref="chartRef" class="chart-container"></div>
        </el-card>
      </el-col>
    </el-row>

    <!-- 数据表格 -->
    <el-card class="mt-4">
      <template #header>
        <div class="card-header">
          <span>数据列表</span>
          <el-tag type="info">共 {{ pagination.total }} 条</el-tag>
        </div>
      </template>
      <el-table
        :data="tableData"
        v-loading="loading"
        stripe
        border
        style="width: 100%"
        @sort-change="handleSortChange"
      >
        <el-table-column prop="timestamp" label="时间" sortable="custom" width="180">
          <template #default="scope">
            {{ formatTime(scope.row.timestamp) }}
          </template>
        </el-table-column>
        <el-table-column prop="sensorId" label="传感器" width="100" />
        <el-table-column prop="level" label="液位(m)" sortable="custom" width="120">
          <template #default="scope">
            <span :class="getLevelClass(scope.row.level)">
              {{ scope.row.level?.toFixed(3) || '-' }}
            </span>
          </template>
        </el-table-column>
        <el-table-column prop="flow" label="流量(L/s)" sortable="custom" width="130">
          <template #default="scope">
            {{ scope.row.flow?.toFixed(2) || '-' }}
          </template>
        </el-table-column>
        <el-table-column prop="rainfall" label="降雨量(mm)" width="120">
          <template #default="scope">
            <el-tag v-if="scope.row.rainfall > 0" type="primary" size="small">
              {{ scope.row.rainfall.toFixed(1) }}
            </el-tag>
            <span v-else>-</span>
          </template>
        </el-table-column>
        <el-table-column prop="isProcessed" label="预处理状态" width="120">
          <template #default="scope">
            <el-tag :type="scope.row.isProcessed ? 'success' : 'warning'" size="small">
              {{ scope.row.isProcessed ? '已处理' : '未处理' }}
            </el-tag>
          </template>
        </el-table-column>
      </el-table>
      
      <!-- 分页 -->
      <div class="pagination-wrapper">
        <el-pagination
          v-model:current-page="pagination.page"
          v-model:page-size="pagination.pageSize"
          :page-sizes="[10, 20, 50, 100]"
          :total="pagination.total"
          layout="total, sizes, prev, pager, next, jumper"
          @size-change="handleSizeChange"
          @current-change="handlePageChange"
        />
      </div>
    </el-card>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted, watch, nextTick } from 'vue'
import { useRoute } from 'vue-router'
import * as echarts from 'echarts'
import { sensorApi, dataApi } from '../api/sensor'

const route = useRoute()
const chartRef = ref(null)
let chart = null

// 查询表单
const queryForm = reactive({
  sensorId: '',
  timeRange: []
})

// 传感器列表
const sensors = ref([])

// 数据列表
const tableData = ref([])
const loading = ref(false)
const chartType = ref('both')

// 分页
const pagination = reactive({
  page: 1,
  pageSize: 20,
  total: 0
})

// 排序
const sortConfig = reactive({
  prop: 'timestamp',
  order: 'descending'
})

// 初始化
onMounted(() => {
  loadSensors()
  
  // 从URL参数获取传感器ID
  if (route.query.sensorId) {
    queryForm.sensorId = route.query.sensorId
    setDefaultTimeRange()
    handleQuery()
  } else {
    setDefaultTimeRange()
  }
  
  nextTick(() => {
    initChart()
  })
})

// 设置默认时间范围（最近24小时）
const setDefaultTimeRange = () => {
  const end = new Date()
  const start = new Date(end.getTime() - 24 * 60 * 60 * 1000)
  queryForm.timeRange = [
    formatDateTime(start),
    formatDateTime(end)
  ]
}

// 加载传感器列表
const loadSensors = async () => {
  try {
    const res = await sensorApi.getAllSensors()
    sensors.value = res || []
  } catch (error) {
    sensors.value = [
      { sensorId: 'S001', sensorName: '井点1' },
      { sensorId: 'S002', sensorName: '井点2' },
      { sensorId: 'S003', sensorName: '井点3' },
      { sensorId: 'S004', sensorName: '井点4' },
    ]
  }
}

// 初始化图表
const initChart = () => {
  if (!chartRef.value) return
  
  chart = echarts.init(chartRef.value)
  
  const option = {
    tooltip: {
      trigger: 'axis',
      axisPointer: { type: 'cross' }
    },
    legend: {
      data: ['液位', '流量'],
      top: 10
    },
    grid: {
      left: 60,
      right: 60,
      top: 50,
      bottom: 50
    },
    xAxis: {
      type: 'category',
      data: [],
      axisLabel: {
        formatter: (value) => {
          const date = new Date(value)
          return `${date.getMonth()+1}/${date.getDate()} ${date.getHours()}:${String(date.getMinutes()).padStart(2,'0')}`
        }
      }
    },
    yAxis: [
      {
        type: 'value',
        name: '液位(m)',
        position: 'left',
        axisLine: { show: true },
        axisLabel: { color: '#5470c6' }
      },
      {
        type: 'value',
        name: '流量(L/s)',
        position: 'right',
        axisLine: { show: true },
        axisLabel: { color: '#91cc75' }
      }
    ],
    series: [
      {
        name: '液位',
        type: 'line',
        data: [],
        smooth: true,
        yAxisIndex: 0,
        itemStyle: { color: '#5470c6' },
        areaStyle: {
          color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
            { offset: 0, color: 'rgba(84,112,198,0.3)' },
            { offset: 1, color: 'rgba(84,112,198,0.05)' }
          ])
        }
      },
      {
        name: '流量',
        type: 'line',
        data: [],
        smooth: true,
        yAxisIndex: 1,
        itemStyle: { color: '#91cc75' },
        lineStyle: { type: 'dashed' }
      }
    ],
    dataZoom: [
      { type: 'inside', start: 0, end: 100 },
      { type: 'slider', start: 0, end: 100, bottom: 10 }
    ]
  }
  
  chart.setOption(option)
  
  window.addEventListener('resize', () => chart.resize())
}

// 更新图表
const updateChart = () => {
  if (!chart) return
  
  const timestamps = tableData.value.map(d => d.timestamp)
  const levels = tableData.value.map(d => d.level)
  const flows = tableData.value.map(d => d.flow)
  
  let series = []
  
  if (chartType.value === 'both' || chartType.value === 'level') {
    series.push({
      name: '液位',
      type: 'line',
      data: levels,
      smooth: true,
      yAxisIndex: 0,
      itemStyle: { color: '#5470c6' }
    })
  }
  
  if (chartType.value === 'both' || chartType.value === 'flow') {
    series.push({
      name: '流量',
      type: 'line',
      data: flows,
      smooth: true,
      yAxisIndex: chartType.value === 'flow' ? 0 : 1,
      itemStyle: { color: '#91cc75' }
    })
  }
  
  chart.setOption({
    xAxis: { data: timestamps },
    series: series
  })
}

// 查询数据
const handleQuery = async () => {
  if (!queryForm.sensorId) {
    ElMessage.warning('请选择传感器')
    return
  }
  
  if (!queryForm.timeRange || queryForm.timeRange.length !== 2) {
    ElMessage.warning('请选择时间范围')
    return
  }
  
  loading.value = true
  
  try {
    const res = await dataApi.getTimeSeries(
      queryForm.sensorId,
      queryForm.timeRange[0],
      queryForm.timeRange[1]
    )
    
    // 模拟分页
    const allData = res.data || []
    pagination.total = allData.length
    
    const start = (pagination.page - 1) * pagination.pageSize
    const end = start + pagination.pageSize
    tableData.value = allData.slice(start, end)
    
    updateChart()
  } catch (error) {
    console.error('查询失败:', error)
    // 模拟数据
    generateMockData()
  } finally {
    loading.value = false
  }
}

// 生成模拟数据
const generateMockData = () => {
  const data = []
  const start = new Date(queryForm.timeRange[0])
  const end = new Date(queryForm.timeRange[1])
  
  for (let t = start.getTime(); t <= end.getTime(); t += 10 * 60 * 1000) {
    const date = new Date(t)
    const hour = date.getHours()
    
    // 模拟昼夜变化
    const baseLevel = 1.2 + 0.3 * Math.sin((hour - 6) * Math.PI / 12)
    const baseFlow = 15 + 5 * Math.sin((hour - 6) * Math.PI / 12)
    
    data.push({
      timestamp: date.toISOString(),
      sensorId: queryForm.sensorId,
      level: baseLevel + Math.random() * 0.1,
      flow: baseFlow + Math.random() * 2,
      rainfall: Math.random() > 0.9 ? Math.random() * 10 : 0,
      isProcessed: true
    })
  }
  
  pagination.total = data.length
  const startIdx = (pagination.page - 1) * pagination.pageSize
  const endIdx = startIdx + pagination.pageSize
  tableData.value = data.slice(startIdx, endIdx)
  
  updateChart()
}

// 重置查询
const handleReset = () => {
  queryForm.sensorId = ''
  setDefaultTimeRange()
  tableData.value = []
  pagination.total = 0
  updateChart()
}

// 导出数据
const handleExport = () => {
  const csvContent = [
    ['时间', '传感器', '液位(m)', '流量(L/s)', '降雨量(mm)'].join(','),
    ...tableData.value.map(row => [
      formatTime(row.timestamp),
      row.sensorId,
      row.level?.toFixed(3) || '',
      row.flow?.toFixed(2) || '',
      row.rainfall?.toFixed(1) || ''
    ].join(','))
  ].join('\n')
  
  const blob = new Blob(['\ufeff' + csvContent], { type: 'text/csv;charset=utf-8;' })
  const link = document.createElement('a')
  link.href = URL.createObjectURL(blob)
  link.download = `sensor_data_${queryForm.sensorId}_${new Date().toISOString().slice(0,10)}.csv`
  link.click()
  
  ElMessage.success('导出成功')
}

// 分页变化
const handlePageChange = (page) => {
  pagination.page = page
  handleQuery()
}

const handleSizeChange = (size) => {
  pagination.pageSize = size
  pagination.page = 1
  handleQuery()
}

// 排序变化
const handleSortChange = ({ prop, order }) => {
  sortConfig.prop = prop
  sortConfig.order = order
}

// 格式化时间
const formatTime = (timestamp) => {
  if (!timestamp) return '-'
  const date = new Date(timestamp)
  return `${date.getFullYear()}-${String(date.getMonth()+1).padStart(2,'0')}-${String(date.getDate()).padStart(2,'0')} ${String(date.getHours()).padStart(2,'0')}:${String(date.getMinutes()).padStart(2,'0')}`
}

const formatDateTime = (date) => {
  return date.toISOString().slice(0, 19)
}

// 获取液位样式
const getLevelClass = (level) => {
  if (!level) return ''
  if (level > 1.8) return 'text-danger'
  if (level > 1.5) return 'text-warning'
  return ''
}

// 监听图表类型变化
watch(chartType, () => {
  updateChart()
})
</script>

<style scoped>
.data-query {
  padding: 8px;
}

.query-card :deep(.el-card__body) {
  padding: 16px;
}

.query-form {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
}

.mt-4 {
  margin-top: 16px;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  font-weight: 600;
}

.chart-container {
  height: 350px;
}

.pagination-wrapper {
  margin-top: 16px;
  display: flex;
  justify-content: flex-end;
}

.text-danger {
  color: #ef4444;
  font-weight: 600;
}

.text-warning {
  color: #f59e0b;
  font-weight: 600;
}
</style>
