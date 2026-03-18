<template>
  <div class="analysis-page">
    <!-- 分析配置 -->
    <el-card class="config-card">
      <el-form :inline="true" :model="analysisForm" class="analysis-form">
        <el-form-item label="传感器">
          <el-select v-model="analysisForm.sensorId" placeholder="选择传感器" clearable style="width: 180px">
            <el-option
              v-for="sensor in sensors"
              :key="sensor.sensorId"
              :label="sensor.sensorName"
              :value="sensor.sensorId"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="分析模型">
          <el-radio-group v-model="analysisForm.modelType">
            <el-radio-button label="random_forest">随机森林</el-radio-button>
            <el-radio-button label="xgboost">XGBoost</el-radio-button>
          </el-radio-group>
        </el-form-item>
        <el-form-item>
          <el-button type="primary" @click="runAnalysis" :loading="analyzing">
            <el-icon><Cpu /></el-icon>
            开始分析
          </el-button>
        </el-form-item>
      </el-form>
    </el-card>

    <!-- 分析结果 -->
    <div v-if="analysisResult" class="mt-4">
      <el-row :gutter="16">
        <!-- 核心指标 -->
        <el-col :span="8">
          <el-card class="result-card">
            <template #header>
              <div class="card-header">
                <span>入流入渗分析结果</span>
                <el-tag :type="getConfidenceType(analysisResult.confidence)">
                  置信度: {{ (analysisResult.confidence * 100).toFixed(1) }}%
                </el-tag>
              </div>
            </template>
            <div class="result-metrics">
              <div class="metric-item">
                <div class="metric-label">入流入渗量</div>
                <div class="metric-value">
                  {{ analysisResult.infiltrationVolume?.toFixed(2) }}
                  <span class="unit">m³</span>
                </div>
              </div>
              <el-divider />
              <div class="metric-item">
                <div class="metric-label">入流入渗指数</div>
                <div class="metric-value">
                  {{ analysisResult.infiltrationIndex?.toFixed(3) }}
                  <span class="unit">m³/千m²</span>
                </div>
              </div>
              <el-divider />
              <div class="metric-item">
                <div class="metric-label">使用模型</div>
                <div class="model-tag">
                  <el-tag size="large" type="info">
                    {{ analysisResult.modelType === 'random_forest' ? '随机森林' : 'XGBoost' }}
                  </el-tag>
                </div>
              </div>
            </div>
          </el-card>
        </el-col>

        <!-- 特征重要性 -->
        <el-col :span="8">
          <el-card class="result-card">
            <template #header>
              <div class="card-header">
                <span>特征重要性</span>
              </div>
            </template>
            <div ref="featureChartRef" class="feature-chart"></div>
          </el-card>
        </el-col>

        <!-- 传感器特征 -->
        <el-col :span="8">
          <el-card class="result-card">
            <template #header>
              <div class="card-header">
                <span>传感器特征数据</span>
              </div>
            </template>
            <div class="features-list">
              <div class="feature-row">
                <span class="feature-name">排水分区面积</span>
                <span class="feature-value">{{ analysisResult.featuresUsed?.drainage_area?.toLocaleString() }} m²</span>
              </div>
              <div class="feature-row">
                <span class="feature-name">管线长度</span>
                <span class="feature-value">{{ analysisResult.featuresUsed?.pipeline_length?.toLocaleString() }} m</span>
              </div>
              <div class="feature-row">
                <span class="feature-name">旱天基准流量</span>
                <span class="feature-value">{{ analysisResult.featuresUsed?.dry_weather_flow?.toFixed(2) }} L/s</span>
              </div>
              <div class="feature-row">
                <span class="feature-name">液位波动幅度</span>
                <span class="feature-value">{{ analysisResult.featuresUsed?.level_fluctuation?.toFixed(3) }} m</span>
              </div>
              <div class="feature-row">
                <span class="feature-name">平均流量</span>
                <span class="feature-value">{{ analysisResult.featuresUsed?.avg_flow?.toFixed(2) }} L/s</span>
              </div>
              <div class="feature-row">
                <span class="feature-name">平均液位</span>
                <span class="feature-value">{{ analysisResult.featuresUsed?.avg_level?.toFixed(3) }} m</span>
              </div>
            </div>
          </el-card>
        </el-col>
      </el-row>

      <!-- 历史分析结果对比 -->
      <el-card class="mt-4">
        <template #header>
          <div class="card-header">
            <span>历史分析记录</span>
            <el-button type="primary" size="small" text @click="loadHistory">
              <el-icon><Refresh /></el-icon>
              刷新
            </el-button>
          </div>
        </template>
        <el-table :data="historyResults" stripe style="width: 100%">
          <el-table-column prop="analysisTime" label="分析时间" width="180">
            <template #default="scope">
              {{ formatTime(scope.row.analysisTime) }}
            </template>
          </el-table-column>
          <el-table-column prop="infiltrationVolume" label="入流入渗量(m³)" width="150">
            <template #default="scope">
              {{ scope.row.infiltrationVolume?.toFixed(2) }}
            </template>
          </el-table-column>
          <el-table-column prop="infiltrationIndex" label="入流指数" width="130">
            <template #default="scope">
              {{ scope.row.infiltrationIndex?.toFixed(3) }}
            </template>
          </el-table-column>
          <el-table-column prop="modelType" label="模型" width="120">
            <template #default="scope">
              <el-tag size="small">
                {{ scope.row.modelType === 'random_forest' ? '随机森林' : 'XGBoost' }}
              </el-tag>
            </template>
          </el-table-column>
          <el-table-column prop="confidence" label="置信度">
            <template #default="scope">
              <el-progress 
                :percentage="Math.round(scope.row.confidence * 100)" 
                :status="getProgressStatus(scope.row.confidence)"
              />
            </template>
          </el-table-column>
        </el-table>
      </el-card>
    </div>

    <!-- 空状态 -->
    <el-empty v-else description="请选择传感器并开始分析" class="mt-8">
      <el-button type="primary" @click="showQuickSelect = true">选择传感器</el-button>
    </el-empty>

    <!-- 快速选择对话框 -->
    <el-dialog v-model="showQuickSelect" title="选择传感器" width="600px">
      <el-table :data="sensors" @row-click="selectSensorFromDialog" highlight-current-row style="cursor: pointer">
        <el-table-column prop="sensorId" label="编号" width="100" />
        <el-table-column prop="sensorName" label="名称" />
        <el-table-column prop="installLocation" label="位置" />
        <el-table-column prop="status" label="状态" width="100">
          <template #default="scope">
            <el-tag :type="getStatusType(scope.row.status)" size="small">
              {{ getStatusText(scope.row.status) }}
            </el-tag>
          </template>
        </el-table-column>
      </el-table>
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
const featureChartRef = ref(null)
let featureChart = null

// 表单数据
const analysisForm = reactive({
  sensorId: '',
  modelType: 'random_forest'
})

// 传感器列表
const sensors = ref([])
const showQuickSelect = ref(false)
const analyzing = ref(false)

// 分析结果
const analysisResult = ref(null)
const historyResults = ref([])

// 初始化
onMounted(() => {
  loadSensors()
  
  // 从URL参数获取传感器（不自动分析，等待用户点击）
  if (route.query.sensorId) {
    analysisForm.sensorId = route.query.sensorId
  }
})

// 加载传感器
const loadSensors = async () => {
  try {
    const res = await sensorApi.getAllSensors()
    sensors.value = res || []
  } catch (error) {
    sensors.value = [
      { sensorId: 'S001', sensorName: '井点1', installLocation: '黄浦区', status: 'normal', drainageArea: 15000, pipelineLength: 6000 },
      { sensorId: 'S002', sensorName: '井点2', installLocation: '静安区', status: 'warning', drainageArea: 12000, pipelineLength: 4800 },
      { sensorId: 'S003', sensorName: '井点3', installLocation: '徐汇区', status: 'normal', drainageArea: 20000, pipelineLength: 8000 },
    ]
  }
}

// 运行分析
const runAnalysis = async () => {
  if (!analysisForm.sensorId) {
    ElMessage.warning('请选择传感器')
    return
  }
  
  analyzing.value = true
  
  try {
    const res = await mlApi.analyzeInfiltration(
      analysisForm.sensorId,
      analysisForm.modelType
    )
    
    analysisResult.value = res
    ElMessage.success('分析完成')
    
    // 加载历史记录
    await loadHistory()
    
    // 渲染特征重要性图表
    nextTick(() => {
      renderFeatureChart(res.featureImportance)
    })
    
  } catch (error) {
    console.error('分析失败:', error)
    // 使用模拟数据
    generateMockResult()
  } finally {
    analyzing.value = false
  }
}

// 加载历史记录
const loadHistory = async () => {
  if (!analysisForm.sensorId) return
  
  try {
    const res = await mlApi.getLatestAnalysis(analysisForm.sensorId)
    historyResults.value = res ? [res] : []
  } catch (error) {
    // 模拟历史数据
    historyResults.value = [
      {
        analysisTime: new Date().toISOString(),
        infiltrationVolume: 125.8,
        infiltrationIndex: 8.39,
        modelType: 'random_forest',
        confidence: 0.92
      },
      {
        analysisTime: new Date(Date.now() - 86400000).toISOString(),
        infiltrationVolume: 118.5,
        infiltrationIndex: 7.90,
        modelType: 'xgboost',
        confidence: 0.88
      }
    ]
  }
}

// 生成模拟结果
const generateMockResult = () => {
  const features = {
    drainage_area: 15000,
    pipeline_length: 6000,
    dry_weather_flow: 10.5,
    level_fluctuation: 0.85,
    avg_flow: 15.2,
    avg_level: 1.45
  }
  
  // 基于特征计算入流入渗量（模拟）
  const infiltrationVolume = 
    0.001 * features.drainage_area +
    0.0001 * features.pipeline_length +
    0.5 * features.dry_weather_flow +
    3.0 * features.level_fluctuation +
    Math.random() * 10
  
  analysisResult.value = {
    sensorId: analysisForm.sensorId,
    infiltrationVolume: infiltrationVolume,
    infiltrationIndex: infiltrationVolume / features.drainage_area * 1000,
    confidence: 0.85 + Math.random() * 0.1,
    modelType: analysisForm.modelType,
    featuresUsed: features,
    featureImportance: {
      drainage_area: 0.25,
      pipeline_length: 0.20,
      dry_weather_flow: 0.30,
      level_fluctuation: 0.15,
      avg_flow: 0.07,
      avg_level: 0.03
    }
  }
  
  nextTick(() => {
    renderFeatureChart(analysisResult.value.featureImportance)
  })
  
  loadHistory()
}

// 渲染特征重要性图表
const renderFeatureChart = (featureImportance) => {
  if (!featureChartRef.value || !featureImportance) return
  
  if (!featureChart) {
    featureChart = echarts.init(featureChartRef.value)
  }
  
  const data = Object.entries(featureImportance)
    .map(([name, value]) => ({
      name: getFeatureName(name),
      value: value
    }))
    .sort((a, b) => a.value - b.value)
  
  const option = {
    tooltip: {
      trigger: 'axis',
      axisPointer: { type: 'shadow' }
    },
    grid: {
      left: '3%',
      right: '4%',
      bottom: '3%',
      containLabel: true
    },
    xAxis: {
      type: 'value',
      max: 1,
      axisLabel: {
        formatter: '{value}'
      }
    },
    yAxis: {
      type: 'category',
      data: data.map(d => d.name)
    },
    series: [{
      type: 'bar',
      data: data.map(d => ({
        value: d.value,
        itemStyle: {
          color: new echarts.graphic.LinearGradient(0, 0, 1, 0, [
            { offset: 0, color: '#3b82f6' },
            { offset: 1, color: '#8b5cf6' }
          ])
        }
      })),
      label: {
        show: true,
        position: 'right',
        formatter: '{c}'
      }
    }]
  }
  
  featureChart.setOption(option)
}

// 从对话框选择传感器
const selectSensorFromDialog = (row) => {
  analysisForm.sensorId = row.sensorId
  showQuickSelect.value = false
}

// 获取特征中文名
const getFeatureName = (name) => {
  const names = {
    drainage_area: '排水分区面积',
    pipeline_length: '管线长度',
    dry_weather_flow: '旱天基准流量',
    level_fluctuation: '液位波动幅度',
    avg_flow: '平均流量',
    avg_level: '平均液位'
  }
  return names[name] || name
}

// 获取置信度类型
const getConfidenceType = (confidence) => {
  if (confidence >= 0.9) return 'success'
  if (confidence >= 0.7) return 'warning'
  return 'danger'
}

// 获取进度条状态
const getProgressStatus = (confidence) => {
  if (confidence >= 0.9) return 'success'
  if (confidence >= 0.7) return ''
  return 'exception'
}

// 获取状态类型
const getStatusType = (status) => {
  const types = { normal: 'success', warning: 'warning', offline: 'info' }
  return types[status] || 'info'
}

const getStatusText = (status) => {
  const texts = { normal: '正常', warning: '预警', offline: '离线' }
  return texts[status] || status
}

// 格式化时间
const formatTime = (timestamp) => {
  if (!timestamp) return '-'
  const date = new Date(timestamp)
  return `${date.getFullYear()}-${String(date.getMonth()+1).padStart(2,'0')}-${String(date.getDate()).padStart(2,'0')} ${String(date.getHours()).padStart(2,'0')}:${String(date.getMinutes()).padStart(2,'0')}`
}
</script>

<style scoped>
.analysis-page {
  padding: 8px;
}

.config-card :deep(.el-card__body) {
  padding: 16px;
}

.analysis-form {
  display: flex;
  align-items: center;
  gap: 16px;
}

.mt-4 {
  margin-top: 16px;
}

.mt-8 {
  margin-top: 32px;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  font-weight: 600;
}

.result-card {
  height: 100%;
}

.result-card :deep(.el-card__body) {
  padding: 20px;
}

.result-metrics {
  text-align: center;
}

.metric-item {
  padding: 12px 0;
}

.metric-label {
  font-size: 14px;
  color: #6b7280;
  margin-bottom: 8px;
}

.metric-value {
  font-size: 36px;
  font-weight: 700;
  color: #2563eb;
}

.metric-value .unit {
  font-size: 14px;
  font-weight: 400;
  color: #9ca3af;
  margin-left: 4px;
}

.model-tag {
  margin-top: 8px;
}

.feature-chart {
  height: 300px;
}

.features-list {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.feature-row {
  display: flex;
  justify-content: space-between;
  padding: 8px 0;
  border-bottom: 1px solid #f3f4f6;
}

.feature-row:last-child {
  border-bottom: none;
}

.feature-name {
  color: #6b7280;
  font-size: 14px;
}

.feature-value {
  font-weight: 600;
  color: #1f2937;
  font-size: 14px;
}
</style>
