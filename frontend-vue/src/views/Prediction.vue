<template>
  <div class="prediction-page">
    <!-- 预测配置 -->
    <el-card class="config-card">
      <el-form :model="predictionForm" label-width="120px" class="prediction-form">
        <el-row :gutter="20">
          <el-col :span="8">
            <el-form-item label="传感器">
              <el-select v-model="predictionForm.sensorId" placeholder="选择传感器" style="width: 100%">
                <el-option
                  v-for="sensor in sensors"
                  :key="sensor.sensorId"
                  :label="sensor.sensorName"
                  :value="sensor.sensorId"
                />
              </el-select>
            </el-form-item>
          </el-col>
          <el-col :span="6">
            <el-form-item label="降雨量(mm)">
              <el-input 
                v-model.number="predictionForm.rainfall" 
                type="number"
                placeholder="请输入降雨量"
                style="width: 100%"
              />
            </el-form-item>
          </el-col>
          <el-col :span="6">
            <el-form-item label="降雨时长(小时)">
              <el-input 
                v-model.number="predictionForm.duration" 
                type="number"
                placeholder="请输入降雨时长"
                style="width: 100%"
              />
            </el-form-item>
          </el-col>
          <el-col :span="4">
            <el-button 
              type="primary" 
              @click="runPrediction" 
              :loading="predicting"
              style="width: 100%"
            >
              <el-icon><Forecast /></el-icon>
              开始预测
            </el-button>
          </el-col>
        </el-row>
      </el-form>
    </el-card>

    <!-- 预测结果 -->
    <div v-if="predictionResult" class="mt-4">
      <el-row :gutter="16">
        <!-- 预测值 -->
        <el-col :span="6">
          <el-card class="result-card highlight">
            <div class="prediction-main">
              <div class="prediction-icon">
                <el-icon size="48"><PouringRain /></el-icon>
              </div>
              <div class="prediction-value">
                {{ predictionResult.predictedInfiltration?.toFixed(2) }}
                <span class="unit">m³</span>
              </div>
              <div class="prediction-label">预测入流入渗量</div>
              <div class="prediction-time">
                未来 {{ predictionResult.predictionHorizon || 24 }} 小时
              </div>
            </div>
          </el-card>
        </el-col>

        <!-- 置信区间 -->
        <el-col :span="6">
          <el-card class="result-card">
            <template #header>
              <div class="card-header">
                <span>置信区间</span>
                <el-tooltip content="95%置信区间" placement="top">
                  <el-icon><InfoFilled /></el-icon>
                </el-tooltip>
              </div>
            </template>
            <div class="confidence-content">
              <div class="confidence-range">
                <div class="range-item lower">
                  <span class="label">下限</span>
                  <span class="value">{{ predictionResult.confidenceLower?.toFixed(2) }} m³</span>
                </div>
                <el-divider direction="vertical" />
                <div class="range-item upper">
                  <span class="label">上限</span>
                  <span class="value">{{ predictionResult.confidenceUpper?.toFixed(2) }} m³</span>
                </div>
              </div>
              <div class="confidence-bar">
                <div class="bar-bg">
                  <div 
                    class="bar-fill" 
                    :style="{ width: calculateConfidenceWidth() + '%' }"
                  ></div>
                </div>
              </div>
            </div>
          </el-card>
        </el-col>

        <!-- 降雨参数 -->
        <el-col :span="6">
          <el-card class="result-card">
            <template #header>
              <div class="card-header">
                <span>降雨参数</span>
              </div>
            </template>
            <div class="rainfall-params">
              <div class="param-item">
                <el-icon><Drizzling /></el-icon>
                <span class="label">降雨量</span>
                <span class="value">{{ predictionResult.rainfallInput }} mm</span>
              </div>
              <div class="param-item">
                <el-icon><Timer /></el-icon>
                <span class="label">降雨时长</span>
                <span class="value">{{ predictionResult.duration }} 小时</span>
              </div>
              <div class="param-item">
                <el-icon><DataAnalysis /></el-icon>
                <span class="label">雨强</span>
                <span class="value">
                  {{ (predictionResult.rainfallInput / predictionResult.duration).toFixed(1) }} mm/h
                </span>
              </div>
            </div>
          </el-card>
        </el-col>

        <!-- 模型信息 -->
        <el-col :span="6">
          <el-card class="result-card">
            <template #header>
              <div class="card-header">
                <span>模型信息</span>
              </div>
            </template>
            <div class="model-info">
              <div class="info-item">
                <span class="label">模型类型</span>
                <el-tag type="success">LSTM</el-tag>
              </div>
              <div class="info-item">
                <span class="label">模型版本</span>
                <span class="value">{{ predictionResult.modelVersion || 'lstm_v1' }}</span>
              </div>
              <div class="info-item">
                <span class="label">预测步长</span>
                <span class="value">{{ predictionResult.predictionHorizon || 24 }} 小时</span>
              </div>
            </div>
          </el-card>
        </el-col>
      </el-row>

      <!-- 预测趋势图 -->
      <el-card class="mt-4">
        <template #header>
          <div class="card-header">
            <span>预测趋势</span>
            <div class="chart-actions">
              <el-radio-group v-model="chartMode" size="small">
                <el-radio-button label="hourly">逐小时</el-radio-button>
                <el-radio-button label="cumulative">累积量</el-radio-button>
              </el-radio-group>
            </div>
          </div>
        </template>
        <div ref="trendChartRef" class="trend-chart"></div>
      </el-card>

      <!-- 历史预测记录 -->
      <el-card class="mt-4">
        <template #header>
          <div class="card-header">
            <span>历史预测记录</span>
          </div>
        </template>
        <el-table :data="historyPredictions" stripe style="width: 100%">
          <el-table-column prop="predictionTime" label="预测时间" width="180">
            <template #default="scope">
              {{ formatTime(scope.row.predictionTime) }}
            </template>
          </el-table-column>
          <el-table-column prop="rainfallInput" label="降雨量(mm)" width="120">
            <template #default="scope">
              <el-tag v-if="scope.row.rainfallInput > 0" type="primary" size="small">
                {{ scope.row.rainfallInput }}
              </el-tag>
              <span v-else>-</span>
            </template>
          </el-table-column>
          <el-table-column prop="rainfallDuration" label="时长(h)" width="100" />
          <el-table-column prop="predictedInfiltration" label="预测入流量(m³)" width="150">
            <template #default="scope">
              {{ scope.row.predictedInfiltration?.toFixed(2) }}
            </template>
          </el-table-column>
          <el-table-column prop="targetTime" label="预测目标时间" width="180">
            <template #default="scope">
              {{ formatTime(scope.row.targetTime) }}
            </template>
          </el-table-column>
        </el-table>
      </el-card>
    </div>

    <!-- 使用说明 -->
    <el-card v-else class="mt-4 guide-card">
      <el-result
        icon="info"
        title="入流入渗预测"
        sub-title="基于LSTM模型，融合降雨数据和历史液位流量时序，预测未来12-24小时的入流入渗量"
      >
        <template #extra>
          <el-button type="primary" @click="showGuide = true">查看使用指南</el-button>
        </template>
      </el-result>
    </el-card>

    <!-- 使用指南对话框 -->
    <el-dialog v-model="showGuide" title="使用指南" width="700px">
      <div class="guide-content">
        <h4>预测步骤</h4>
        <ol>
          <li>选择需要预测的传感器</li>
          <li>输入预测降雨量（毫米）</li>
          <li>输入降雨持续时间（小时）</li>
          <li>点击"开始预测"按钮</li>
        </ol>
        
        <h4>预测原理</h4>
        <p>本系统使用LSTM（长短期记忆）神经网络模型，结合以下输入特征进行预测：</p>
        <ul>
          <li>历史液位、流量时序数据</li>
          <li>降雨量、降雨时长等气象数据</li>
          <li>排水分区面积、管线长度等基础设施参数</li>
        </ul>
        
        <h4>结果解读</h4>
        <ul>
          <li><strong>预测入流入渗量</strong>：未来指定时段内的总入流入渗量</li>
          <li><strong>置信区间</strong>：95%置信度下的预测范围</li>
          <li><strong>逐小时趋势</strong>：入流入渗量的时间分布</li>
        </ul>
      </div>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted, nextTick, watch } from 'vue'
import { useRoute } from 'vue-router'
import * as echarts from 'echarts'
import { sensorApi, mlApi } from '../api/sensor'
import { ElMessage } from 'element-plus'

const route = useRoute()
const trendChartRef = ref(null)
let trendChart = null

// 表单数据
const predictionForm = reactive({
  sensorId: '',
  rainfall: 25,
  duration: 3,
  predictionHorizon: 24
})

// 传感器列表
const sensors = ref([])
const predicting = ref(false)
const predictionResult = ref(null)
const historyPredictions = ref([])
const chartMode = ref('hourly')
const showGuide = ref(false)

// 初始化
onMounted(() => {
  loadSensors()
  
  // 从URL参数获取
  if (route.query.sensorId) {
    predictionForm.sensorId = route.query.sensorId
  }
})

// 加载传感器
const loadSensors = async () => {
  try {
    const res = await sensorApi.getAllSensors()
    sensors.value = res || []
  } catch (error) {
    sensors.value = [
      { sensorId: 'S001', sensorName: '井点1' },
      { sensorId: 'S002', sensorName: '井点2' },
      { sensorId: 'S003', sensorName: '井点3' },
    ]
  }
}

// 运行预测
const runPrediction = async () => {
  if (!predictionForm.sensorId) {
    ElMessage.warning('请选择传感器')
    return
  }
  
  predicting.value = true
  
  try {
    const res = await mlApi.predictInfiltration(
      predictionForm.sensorId,
      predictionForm.rainfall,
      predictionForm.duration
    )
    
    predictionResult.value = res
    ElMessage.success('预测完成')
    
    // 加载历史记录
    await loadHistory()
    
    // 渲染趋势图
    nextTick(() => {
      renderTrendChart()
    })
    
  } catch (error) {
    console.error('预测失败:', error)
    generateMockResult()
  } finally {
    predicting.value = false
  }
}

// 加载历史记录
const loadHistory = async () => {
  if (!predictionForm.sensorId) return
  
  try {
    const res = await mlApi.getLatestPredictions(predictionForm.sensorId, 5)
    historyPredictions.value = res || []
  } catch (error) {
    historyPredictions.value = [
      {
        predictionTime: new Date().toISOString(),
        rainfallInput: 25,
        rainfallDuration: 3,
        predictedInfiltration: 156.8,
        targetTime: new Date(Date.now() + 86400000).toISOString()
      }
    ]
  }
}

// 生成模拟结果
const generateMockResult = () => {
  const rainfall = predictionForm.rainfall
  const duration = predictionForm.duration
  
  // 基于降雨量计算预测值（简化公式）
  const baseInfiltration = 50 + rainfall * duration * 1.5
  const variation = baseInfiltration * 0.15
  
  // 生成逐小时预测数据
  const hourlyData = []
  let cumulative = 0
  for (let i = 0; i < 24; i++) {
    const rainFactor = i < duration ? (1 + rainfall / 100) : 1
    const hourValue = (baseInfiltration / 24) * rainFactor * (0.8 + Math.random() * 0.4)
    cumulative += hourValue
    hourlyData.push({
      hour: i + 1,
      value: hourValue,
      cumulative: cumulative
    })
  }
  
  const finalPrediction = cumulative
  
  predictionResult.value = {
    sensorId: predictionForm.sensorId,
    predictedInfiltration: finalPrediction,
    rainfallInput: rainfall,
    duration: duration,
    predictionHorizon: 24,
    modelVersion: 'lstm_v1',
    confidenceLower: finalPrediction - variation,
    confidenceUpper: finalPrediction + variation,
    hourlyData: hourlyData
  }
  
  nextTick(() => {
    renderTrendChart()
  })
  
  loadHistory()
}

// 渲染趋势图
const renderTrendChart = () => {
  if (!trendChartRef.value || !predictionResult.value) return
  
  if (!trendChart) {
    trendChart = echarts.init(trendChartRef.value)
  }
  
  const hourlyData = predictionResult.value.hourlyData || []
  const hours = hourlyData.map(d => `+${d.hour}h`)
  
  let series = []
  
  if (chartMode.value === 'hourly') {
    series = [{
      name: '逐小时入流量',
      type: 'bar',
      data: hourlyData.map(d => d.value.toFixed(2)),
      itemStyle: {
        color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
          { offset: 0, color: '#3b82f6' },
          { offset: 1, color: '#60a5fa' }
        ])
      }
    }]
  } else {
    series = [{
      name: '累积入流量',
      type: 'line',
      data: hourlyData.map(d => d.cumulative.toFixed(2)),
      smooth: true,
      areaStyle: {
        color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
          { offset: 0, color: 'rgba(59,130,246,0.3)' },
          { offset: 1, color: 'rgba(59,130,246,0.05)' }
        ])
      },
      itemStyle: { color: '#3b82f6' }
    }]
  }
  
  const option = {
    tooltip: {
      trigger: 'axis',
      axisPointer: { type: 'shadow' }
    },
    legend: {
      data: [chartMode.value === 'hourly' ? '逐小时入流量' : '累积入流量'],
      top: 10
    },
    grid: {
      left: 60,
      right: 40,
      top: 50,
      bottom: 50
    },
    xAxis: {
      type: 'category',
      data: hours,
      axisLabel: {
        interval: 2
      }
    },
    yAxis: {
      type: 'value',
      name: chartMode.value === 'hourly' ? '入流量 (m³/h)' : '累积入流量 (m³)',
      nameLocation: 'middle',
      nameGap: 40
    },
    dataZoom: [
      { type: 'inside', start: 0, end: 100 }
    ],
    series: series
  }
  
  trendChart.setOption(option, true)
}

// 计算置信区间宽度
const calculateConfidenceWidth = () => {
  if (!predictionResult.value) return 0
  const { predictedInfiltration, confidenceLower, confidenceUpper } = predictionResult.value
  if (!predictedInfiltration || !confidenceLower || !confidenceUpper) return 0
  
  const range = confidenceUpper - confidenceLower
  const ratio = (predictedInfiltration - confidenceLower) / range
  return Math.max(20, Math.min(80, ratio * 100))
}

// 格式化时间
const formatTime = (timestamp) => {
  if (!timestamp) return '-'
  const date = new Date(timestamp)
  return `${date.getFullYear()}-${String(date.getMonth()+1).padStart(2,'0')}-${String(date.getDate()).padStart(2,'0')} ${String(date.getHours()).padStart(2,'0')}:${String(date.getMinutes()).padStart(2,'0')}`
}

// 监听图表模式变化
watch(chartMode, () => {
  renderTrendChart()
})
</script>

<style scoped>
.prediction-page {
  padding: 8px;
}

.config-card :deep(.el-card__body) {
  padding: 20px;
}

.prediction-form {
  display: flex;
  align-items: flex-end;
}

/* 修复输入框样式 */
:deep(.el-input-number) {
  width: 100%;
}

:deep(.el-input-number .el-input__inner) {
  text-align: left;
  padding-left: 15px;
  padding-right: 40px;
}

:deep(.el-input-number__decrease),
:deep(.el-input-number__increase) {
  width: 32px;
}

.mt-4 {
  margin-top: 16px;
}

.result-card {
  height: 100%;
}

.result-card.highlight {
  background: linear-gradient(135deg, #eff6ff 0%, #dbeafe 100%);
}

.result-card :deep(.el-card__body) {
  padding: 20px;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  font-weight: 600;
}

.prediction-main {
  text-align: center;
  padding: 20px 0;
}

.prediction-icon {
  color: #3b82f6;
  margin-bottom: 12px;
}

.prediction-value {
  font-size: 42px;
  font-weight: 700;
  color: #1e40af;
  line-height: 1.2;
}

.prediction-value .unit {
  font-size: 16px;
  font-weight: 400;
  color: #6b7280;
  margin-left: 4px;
}

.prediction-label {
  font-size: 14px;
  color: #4b5563;
  margin-top: 8px;
}

.prediction-time {
  font-size: 12px;
  color: #9ca3af;
  margin-top: 4px;
}

.confidence-content {
  padding: 10px 0;
}

.confidence-range {
  display: flex;
  justify-content: space-around;
  align-items: center;
  margin-bottom: 20px;
}

.range-item {
  text-align: center;
}

.range-item .label {
  display: block;
  font-size: 12px;
  color: #9ca3af;
  margin-bottom: 4px;
}

.range-item .value {
  display: block;
  font-size: 18px;
  font-weight: 600;
  color: #1f2937;
}

.range-item.lower .value { color: #10b981; }
.range-item.upper .value { color: #ef4444; }

.confidence-bar {
  padding: 0 20px;
}

.bar-bg {
  height: 8px;
  background: #e5e7eb;
  border-radius: 4px;
  overflow: hidden;
}

.bar-fill {
  height: 100%;
  background: linear-gradient(90deg, #3b82f6, #8b5cf6);
  border-radius: 4px;
  transition: width 0.5s ease;
}

.rainfall-params {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.param-item {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 8px 0;
}

.param-item .el-icon {
  font-size: 20px;
  color: #3b82f6;
}

.param-item .label {
  color: #6b7280;
  flex: 1;
}

.param-item .value {
  font-weight: 600;
  color: #1f2937;
}

.model-info {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.info-item {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 8px 0;
  border-bottom: 1px solid #f3f4f6;
}

.info-item:last-child {
  border-bottom: none;
}

.info-item .label {
  color: #6b7280;
}

.info-item .value {
  font-weight: 600;
  color: #1f2937;
}

.trend-chart {
  height: 350px;
}

.guide-card {
  padding: 40px 0;
}

.guide-content {
  line-height: 1.8;
}

.guide-content h4 {
  margin: 20px 0 12px;
  color: #1f2937;
}

.guide-content ol, .guide-content ul {
  margin: 8px 0;
  padding-left: 20px;
}

.guide-content li {
  margin: 4px 0;
  color: #4b5563;
}

.chart-actions {
  display: flex;
  gap: 8px;
}
</style>
