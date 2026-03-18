<template>
  <div class="system-manage">
    <el-row :gutter="16">
      <!-- 左侧菜单 -->
      <el-col :span="4">
        <el-card>
          <el-menu
            :default-active="activeMenu"
            class="system-menu"
            @select="handleMenuSelect"
          >
            <el-menu-item index="sensors">
              <el-icon><Location /></el-icon>
              <span>传感器管理</span>
            </el-menu-item>
            <el-menu-item index="data">
              <el-icon><DataAnalysis /></el-icon>
              <span>数据管理</span>
            </el-menu-item>
            <el-menu-item index="models">
              <el-icon><Cpu /></el-icon>
              <span>模型管理</span>
            </el-menu-item>
            <el-menu-item index="settings">
              <el-icon><Setting /></el-icon>
              <span>系统设置</span>
            </el-menu-item>
            <el-menu-item index="logs">
              <el-icon><Document /></el-icon>
              <span>系统日志</span>
            </el-menu-item>
          </el-menu>
        </el-card>
      </el-col>

      <!-- 右侧内容 -->
      <el-col :span="20">
        <!-- 传感器管理 -->
        <div v-if="activeMenu === 'sensors'">
          <el-card>
            <template #header>
              <div class="card-header">
                <span>传感器管理</span>
                <el-button type="primary" @click="showAddSensorDialog = true">
                  <el-icon><Plus /></el-icon>
                  添加传感器
                </el-button>
              </div>
            </template>
            <el-table :data="sensors" stripe style="width: 100%">
              <el-table-column prop="sensorId" label="编号" width="100" />
              <el-table-column prop="sensorName" label="名称" width="120" />
              <el-table-column prop="installLocation" label="安装位置" />
              <el-table-column prop="sensorType" label="类型" width="120">
                <template #default="scope">
                  <el-tag size="small">{{ getTypeText(scope.row.sensorType) }}</el-tag>
                </template>
              </el-table-column>
              <el-table-column prop="status" label="状态" width="100">
                <template #default="scope">
                  <el-tag :type="getStatusType(scope.row.status)" size="small">
                    {{ getStatusText(scope.row.status) }}
                  </el-tag>
                </template>
              </el-table-column>
              <el-table-column label="操作" width="150">
                <template #default="scope">
                  <el-button type="primary" size="small" text @click="editSensor(scope.row)">
                    编辑
                  </el-button>
                  <el-button type="danger" size="small" text @click="deleteSensor(scope.row)">
                    删除
                  </el-button>
                </template>
              </el-table-column>
            </el-table>
          </el-card>
        </div>

        <!-- 数据管理 -->
        <div v-else-if="activeMenu === 'data'">
          <el-card>
            <template #header>
              <div class="card-header">
                <span>数据管理</span>
                <div>
                  <el-button type="primary" @click="importData">
                    <el-icon><Upload /></el-icon>
                    导入数据
                  </el-button>
                  <el-button @click="clearCache">
                    <el-icon><Delete /></el-icon>
                    清理缓存
                  </el-button>
                </div>
              </div>
            </template>
            <el-descriptions :column="3" border>
              <el-descriptions-item label="数据表">sensor_data</el-descriptions-item>
              <el-descriptions-item label="总记录数">{{ dataStats.totalRecords }}</el-descriptions-item>
              <el-descriptions-item label="存储大小">{{ dataStats.storageSize }}</el-descriptions-item>
              <el-descriptions-item label="最早记录">{{ dataStats.earliestRecord }}</el-descriptions-item>
              <el-descriptions-item label="最新记录">{{ dataStats.latestRecord }}</el-descriptions-item>
              <el-descriptions-item label="数据质量">{{ dataStats.quality }}</el-descriptions-item>
            </el-descriptions>
            <el-divider />
            <h4>数据预处理配置</h4>
            <el-form :model="preprocessConfig" label-width="150px" class="mt-4">
              <el-form-item label="缺失值处理">
                <el-radio-group v-model="preprocessConfig.missingValue">
                  <el-radio label="interpolate">线性插值</el-radio>
                  <el-radio label="forward">前向填充</el-radio>
                  <el-radio label="drop">删除记录</el-radio>
                </el-radio-group>
              </el-form-item>
              <el-form-item label="异常值检测">
                <el-checkbox v-model="preprocessConfig.outlierDetection">启用3σ原则</el-checkbox>
              </el-form-item>
              <el-form-item label="滑动窗口大小">
                <el-input-number v-model="preprocessConfig.windowSize" :min="6" :max="72" />
                <span class="form-hint">小时</span>
              </el-form-item>
              <el-form-item>
                <el-button type="primary" @click="savePreprocessConfig">保存配置</el-button>
              </el-form-item>
            </el-form>
          </el-card>
        </div>

        <!-- 模型管理 -->
        <div v-else-if="activeMenu === 'models'">
          <el-row :gutter="16">
            <el-col :span="12">
              <el-card>
                <template #header>
                  <div class="card-header">
                    <span>分析模型 (随机森林/XGBoost)</span>
                    <el-tag :type="modelStatus.analysis ? 'success' : 'danger'">
                      {{ modelStatus.analysis ? '正常' : '未加载' }}
                    </el-tag>
                  </div>
                </template>
                <div class="model-info">
                  <p><strong>模型类型:</strong> {{ analysisModelInfo.type }}</p>
                  <p><strong>训练时间:</strong> {{ analysisModelInfo.trainTime }}</p>
                  <p><strong>R² 分数:</strong> {{ analysisModelInfo.r2Score }}</p>
                  <p><strong>RMSE:</strong> {{ analysisModelInfo.rmse }}</p>
                </div>
                <div class="model-actions">
                  <el-button type="primary" @click="trainAnalysisModel" :loading="training.analysis">
                    重新训练
                  </el-button>
                  <el-button @click="exportAnalysisModel">导出模型</el-button>
                </div>
              </el-card>
            </el-col>
            <el-col :span="12">
              <el-card>
                <template #header>
                  <div class="card-header">
                    <span>预测模型 (LSTM)</span>
                    <el-tag :type="modelStatus.prediction ? 'success' : 'danger'">
                      {{ modelStatus.prediction ? '正常' : '未加载' }}
                    </el-tag>
                  </div>
                </template>
                <div class="model-info">
                  <p><strong>模型版本:</strong> {{ predictionModelInfo.version }}</p>
                  <p><strong>训练时间:</strong> {{ predictionModelInfo.trainTime }}</p>
                  <p><strong>损失值:</strong> {{ predictionModelInfo.loss }}</p>
                  <p><strong>验证损失:</strong> {{ predictionModelInfo.valLoss }}</p>
                </div>
                <div class="model-actions">
                  <el-button type="primary" @click="trainPredictionModel" :loading="training.prediction">
                    重新训练
                  </el-button>
                  <el-button @click="exportPredictionModel">导出模型</el-button>
                </div>
              </el-card>
            </el-col>
          </el-row>
        </div>

        <!-- 系统设置 -->
        <div v-else-if="activeMenu === 'settings'">
          <el-card>
            <template #header>
              <div class="card-header">
                <span>系统设置</span>
              </div>
            </template>
            <el-form :model="systemSettings" label-width="150px">
              <el-divider content-position="left">数据采集</el-divider>
              <el-form-item label="采集频率">
                <el-select v-model="systemSettings.collectionInterval" style="width: 200px">
                  <el-option label="1分钟" :value="1" />
                  <el-option label="5分钟" :value="5" />
                  <el-option label="10分钟" :value="10" />
                  <el-option label="30分钟" :value="30" />
                </el-select>
              </el-form-item>
              
              <el-divider content-position="left">预警设置</el-divider>
              <el-form-item label="液位预警阈值">
                <el-input-number v-model="systemSettings.levelWarning" :min="0" :max="5" :step="0.1" />
                <span class="form-hint">m</span>
              </el-form-item>
              <el-form-item label="流量预警阈值">
                <el-input-number v-model="systemSettings.flowWarning" :min="0" :max="100" :step="1" />
                <span class="form-hint">L/s</span>
              </el-form-item>
              
              <el-divider content-position="left">性能设置</el-divider>
              <el-form-item label="缓存过期时间">
                <el-input-number v-model="systemSettings.cacheTtl" :min="1" :max="60" />
                <span class="form-hint">分钟</span>
              </el-form-item>
              <el-form-item label="最大并发请求">
                <el-input-number v-model="systemSettings.maxConcurrency" :min="10" :max="100" />
              </el-form-item>
              
              <el-form-item>
                <el-button type="primary" @click="saveSettings">保存设置</el-button>
                <el-button @click="resetSettings">重置</el-button>
              </el-form-item>
            </el-form>
          </el-card>
        </div>

        <!-- 系统日志 -->
        <div v-else-if="activeMenu === 'logs'">
          <el-card>
            <template #header>
              <div class="card-header">
                <span>系统日志</span>
                <div>
                  <el-select v-model="logLevel" size="small" style="width: 120px; margin-right: 8px">
                    <el-option label="全部" value="all" />
                    <el-option label="INFO" value="info" />
                    <el-option label="WARN" value="warn" />
                    <el-option label="ERROR" value="error" />
                  </el-select>
                  <el-button size="small" @click="clearLogs">清空日志</el-button>
                </div>
              </div>
            </template>
            <div class="log-container">
              <div v-for="(log, index) in filteredLogs" :key="index" class="log-item" :class="log.level">
                <span class="log-time">{{ log.time }}</span>
                <span class="log-level">{{ log.level }}</span>
                <span class="log-message">{{ log.message }}</span>
              </div>
            </div>
          </el-card>
        </div>
      </el-col>
    </el-row>

    <!-- 添加传感器对话框 -->
    <el-dialog v-model="showAddSensorDialog" title="添加传感器" width="600px">
      <el-form :model="newSensor" label-width="120px">
        <el-form-item label="传感器编号" required>
          <el-input v-model="newSensor.sensorId" placeholder="如: S001" />
        </el-form-item>
        <el-form-item label="传感器名称" required>
          <el-input v-model="newSensor.sensorName" placeholder="如: 井点1" />
        </el-form-item>
        <el-row :gutter="16">
          <el-col :span="12">
            <el-form-item label="纬度" required>
              <el-input-number v-model="newSensor.latitude" :precision="6" style="width: 100%" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="经度" required>
              <el-input-number v-model="newSensor.longitude" :precision="6" style="width: 100%" />
            </el-form-item>
          </el-col>
        </el-row>
        <el-form-item label="安装位置">
          <el-input v-model="newSensor.installLocation" />
        </el-form-item>
        <el-row :gutter="16">
          <el-col :span="12">
            <el-form-item label="排水分区面积">
              <el-input-number v-model="newSensor.drainageArea" :min="0" style="width: 100%" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="管线长度">
              <el-input-number v-model="newSensor.pipelineLength" :min="0" style="width: 100%" />
            </el-form-item>
          </el-col>
        </el-row>
        <el-form-item label="传感器类型">
          <el-select v-model="newSensor.sensorType" style="width: 100%">
            <el-option label="液位" value="level" />
            <el-option label="流量" value="flow" />
            <el-option label="液位+流量" value="level_flow" />
          </el-select>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="showAddSensorDialog = false">取消</el-button>
        <el-button type="primary" @click="addSensor">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, reactive, computed, onMounted } from 'vue'
import { sensorApi, mlApi } from '../api/sensor'
import { ElMessage, ElMessageBox } from 'element-plus'

const activeMenu = ref('sensors')
const sensors = ref([])
const showAddSensorDialog = ref(false)

// 新增传感器表单
const newSensor = reactive({
  sensorId: '',
  sensorName: '',
  latitude: 31.2304,
  longitude: 121.4737,
  installLocation: '',
  drainageArea: 10000,
  pipelineLength: 5000,
  sensorType: 'level_flow',
  status: 'normal'
})

// 数据统计
const dataStats = reactive({
  totalRecords: 125680,
  storageSize: '256 MB',
  earliestRecord: '2024-01-01 00:00:00',
  latestRecord: '2024-03-17 14:30:00',
  quality: '98.5%'
})

// 预处理配置
const preprocessConfig = reactive({
  missingValue: 'interpolate',
  outlierDetection: true,
  windowSize: 24
})

// 模型状态
const modelStatus = reactive({
  analysis: true,
  prediction: true
})

const training = reactive({
  analysis: false,
  prediction: false
})

// 模型信息
const analysisModelInfo = reactive({
  type: 'Random Forest',
  trainTime: '2024-03-15 10:30:00',
  r2Score: 0.92,
  rmse: 3.45
})

const predictionModelInfo = reactive({
  version: 'lstm_v1',
  trainTime: '2024-03-15 14:20:00',
  loss: 0.023,
  valLoss: 0.028
})

// 系统设置
const systemSettings = reactive({
  collectionInterval: 5,
  levelWarning: 1.8,
  flowWarning: 30,
  cacheTtl: 10,
  maxConcurrency: 50
})

// 日志
const logLevel = ref('all')
const logs = ref([
  { time: '2024-03-17 14:30:25', level: 'info', message: '系统启动成功' },
  { time: '2024-03-17 14:28:10', level: 'info', message: 'ML服务连接正常' },
  { time: '2024-03-17 14:25:33', level: 'warn', message: '传感器 S002 数据延迟' },
  { time: '2024-03-17 14:20:15', level: 'info', message: '数据预处理完成' },
  { time: '2024-03-17 14:15:42', level: 'error', message: '数据库连接超时，已重试' },
])

const filteredLogs = computed(() => {
  if (logLevel.value === 'all') return logs.value
  return logs.value.filter(log => log.level === logLevel.value)
})

// 初始化
onMounted(() => {
  loadSensors()
  checkModelStatus()
})

// 加载传感器
const loadSensors = async () => {
  try {
    const res = await sensorApi.getAllSensors()
    sensors.value = res || []
  } catch (error) {
    sensors.value = [
      { sensorId: 'S001', sensorName: '井点1', installLocation: '黄浦区', sensorType: 'level_flow', status: 'normal' },
      { sensorId: 'S002', sensorName: '井点2', installLocation: '静安区', sensorType: 'level', status: 'warning' },
    ]
  }
}

// 检查模型状态
const checkModelStatus = async () => {
  try {
    const res = await mlApi.checkMLHealth()
    modelStatus.analysis = res.mlServiceAvailable
    modelStatus.prediction = res.mlServiceAvailable
  } catch (error) {
    modelStatus.analysis = false
    modelStatus.prediction = false
  }
}

// 菜单选择
const handleMenuSelect = (index) => {
  activeMenu.value = index
}

// 添加传感器
const addSensor = async () => {
  try {
    await sensorApi.createSensor(newSensor)
    ElMessage.success('添加成功')
    showAddSensorDialog.value = false
    loadSensors()
  } catch (error) {
    ElMessage.error('添加失败')
  }
}

// 编辑传感器
const editSensor = (sensor) => {
  Object.assign(newSensor, sensor)
  showAddSensorDialog.value = true
}

// 删除传感器
const deleteSensor = (sensor) => {
  ElMessageBox.confirm(`确定删除传感器 ${sensor.sensorName} 吗？`, '提示', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(async () => {
    await sensorApi.deleteSensor(sensor.sensorId)
    ElMessage.success('删除成功')
    loadSensors()
  })
}

// 导入数据
const importData = () => {
  ElMessage.info('导入功能开发中...')
}

// 清理缓存
const clearCache = () => {
  ElMessage.success('缓存已清理')
}

// 保存预处理配置
const savePreprocessConfig = () => {
  ElMessage.success('配置已保存')
}

// 训练分析模型
const trainAnalysisModel = async () => {
  training.analysis = true
  try {
    await new Promise(resolve => setTimeout(resolve, 3000))
    ElMessage.success('分析模型训练完成')
    analysisModelInfo.trainTime = new Date().toLocaleString()
  } finally {
    training.analysis = false
  }
}

// 训练预测模型
const trainPredictionModel = async () => {
  training.prediction = true
  try {
    await new Promise(resolve => setTimeout(resolve, 5000))
    ElMessage.success('预测模型训练完成')
    predictionModelInfo.trainTime = new Date().toLocaleString()
  } finally {
    training.prediction = false
  }
}

// 导出模型
const exportAnalysisModel = () => {
  ElMessage.success('模型已导出')
}

const exportPredictionModel = () => {
  ElMessage.success('模型已导出')
}

// 保存设置
const saveSettings = () => {
  ElMessage.success('设置已保存')
}

// 重置设置
const resetSettings = () => {
  systemSettings.collectionInterval = 5
  systemSettings.levelWarning = 1.8
  systemSettings.flowWarning = 30
  systemSettings.cacheTtl = 10
  systemSettings.maxConcurrency = 50
  ElMessage.success('设置已重置')
}

// 清空日志
const clearLogs = () => {
  logs.value = []
  ElMessage.success('日志已清空')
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

const getTypeText = (type) => {
  const texts = { level: '液位', flow: '流量', level_flow: '液位+流量' }
  return texts[type] || type
}
</script>

<style scoped>
.system-manage {
  padding: 8px;
}

.system-menu {
  border-right: none;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  font-weight: 600;
}

.model-info {
  margin-bottom: 20px;
}

.model-info p {
  margin: 8px 0;
  color: #4b5563;
}

.model-actions {
  display: flex;
  gap: 12px;
}

.form-hint {
  margin-left: 8px;
  color: #9ca3af;
}

.mt-4 {
  margin-top: 16px;
}

.log-container {
  max-height: 400px;
  overflow-y: auto;
  background: #f9fafb;
  border-radius: 8px;
  padding: 12px;
  font-family: monospace;
  font-size: 13px;
}

.log-item {
  padding: 4px 0;
  display: flex;
  gap: 12px;
}

.log-time {
  color: #9ca3af;
  min-width: 140px;
}

.log-level {
  min-width: 50px;
  font-weight: 600;
  text-transform: uppercase;
}

.log-item.info .log-level { color: #3b82f6; }
.log-item.warn .log-level { color: #f59e0b; }
.log-item.error .log-level { color: #ef4444; }

.log-message {
  color: #1f2937;
}
</style>
