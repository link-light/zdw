<template>
  <div class="dashboard">
    <!-- 统计卡片 -->
    <el-row :gutter="16">
      <el-col :span="6">
        <el-card class="stat-card">
          <div class="stat-icon blue">
            <el-icon><Location /></el-icon>
          </div>
          <div class="stat-info">
            <div class="stat-value">{{ stats.sensorCount }}</div>
            <div class="stat-label">传感器总数</div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card class="stat-card">
          <div class="stat-icon green">
            <el-icon><CircleCheck /></el-icon>
          </div>
          <div class="stat-info">
            <div class="stat-value">{{ stats.onlineCount }}</div>
            <div class="stat-label">在线传感器</div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card class="stat-card">
          <div class="stat-icon orange">
            <el-icon><Warning /></el-icon>
          </div>
          <div class="stat-info">
            <div class="stat-value">{{ stats.warningCount }}</div>
            <div class="stat-label">异常预警</div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card class="stat-card">
          <div class="stat-icon purple">
            <el-icon><TrendCharts /></el-icon>
          </div>
          <div class="stat-info">
            <div class="stat-value">{{ stats.analysisCount }}</div>
            <div class="stat-label">分析次数</div>
          </div>
        </el-card>
      </el-col>
    </el-row>

    <!-- 地图和数据预览 -->
    <el-row :gutter="16" class="mt-4">
      <el-col :span="14">
        <el-card>
          <template #header>
            <div class="card-header">
              <span>传感器分布地图</span>
              <el-button type="primary" size="small" @click="$router.push('/map')">
                查看详情
              </el-button>
            </div>
          </template>
          <div id="dashboard-map" class="dashboard-map"></div>
        </el-card>
      </el-col>
      <el-col :span="10">
        <el-card>
          <template #header>
            <div class="card-header">
              <span>最新数据概览</span>
            </div>
          </template>
          <el-table :data="latestData" style="width: 100%" size="small">
            <el-table-column prop="sensorId" label="传感器" width="90" />
            <el-table-column prop="level" label="液位(m)" width="90">
              <template #default="scope">
                <span :class="getLevelClass(scope.row.level)">
                  {{ scope.row.level?.toFixed(2) || '-' }}
                </span>
              </template>
            </el-table-column>
            <el-table-column prop="flow" label="流量(L/s)" width="100">
              <template #default="scope">
                {{ scope.row.flow?.toFixed(1) || '-' }}
              </template>
            </el-table-column>
            <el-table-column prop="status" label="状态" width="80">
              <template #default="scope">
                <el-tag :type="getStatusType(scope.row.status)" size="small">
                  {{ scope.row.status }}
                </el-tag>
              </template>
            </el-table-column>
          </el-table>
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>

<script setup>
import { ref, onMounted, onUnmounted } from 'vue'
import { sensorApi, dataApi } from '../api/sensor'
import L from 'leaflet'

const stats = ref({
  sensorCount: 0,
  onlineCount: 0,
  warningCount: 0,
  analysisCount: 0
})

const latestData = ref([])
const sensors = ref([])
let map = null
let markers = []

// 初始化地图
const initMap = () => {
  map = L.map('dashboard-map').setView([31.2304, 121.4737], 11)
  
  L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
    maxZoom: 19,
    attribution: '© OpenStreetMap'
  }).addTo(map)
}

// 添加传感器标记
const addSensorMarkers = () => {
  // 清除旧标记
  markers.forEach(m => map.removeLayer(m))
  markers = []
  
  sensors.value.forEach(sensor => {
    const color = sensor.status === 'normal' ? '#10b981' : 
                  sensor.status === 'warning' ? '#f59e0b' : '#ef4444'
    
    const icon = L.divIcon({
      className: 'custom-marker',
      html: `<div style="
        width: 16px; 
        height: 16px; 
        background-color: ${color}; 
        border-radius: 50%; 
        border: 2px solid white;
        box-shadow: 0 2px 4px rgba(0,0,0,0.3);
      "></div>`,
      iconSize: [16, 16],
      iconAnchor: [8, 8]
    })
    
    const marker = L.marker([sensor.latitude, sensor.longitude], { icon })
      .addTo(map)
      .bindPopup(`
        <b>${sensor.sensorName}</b><br/>
        编号: ${sensor.sensorId}<br/>
        状态: ${sensor.status}<br/>
        类型: ${sensor.sensorType}
      `)
    
    markers.push(marker)
  })
  
  // 调整视野
  if (markers.length > 0) {
    const group = new L.featureGroup(markers)
    map.fitBounds(group.getBounds().pad(0.1))
  }
}

// 加载数据
const loadData = async () => {
  try {
    // 加载传感器
    const sensorRes = await sensorApi.getAllSensors()
    sensors.value = sensorRes || []
    
    stats.value.sensorCount = sensors.value.length
    stats.value.onlineCount = sensors.value.filter(s => s.status !== 'offline').length
    stats.value.warningCount = sensors.value.filter(s => s.status === 'warning').length
    
    // 添加标记
    addSensorMarkers()
    
    // 加载最新数据
    const dataPromises = sensors.value.slice(0, 5).map(s => 
      dataApi.getLatestData(s.sensorId).catch(() => null)
    )
    const dataResults = await Promise.all(dataPromises)
    
    latestData.value = dataResults
      .filter(d => d)
      .map((d, i) => ({
        sensorId: sensors.value[i]?.sensorId,
        level: d.level,
        flow: d.flow,
        status: sensors.value[i]?.status
      }))
    
  } catch (error) {
    console.error('加载数据失败:', error)
    // 使用模拟数据
    loadMockData()
  }
}

// 模拟数据
const loadMockData = () => {
  sensors.value = [
    { sensorId: 'S001', sensorName: '井点1', latitude: 31.2304, longitude: 121.4737, status: 'normal', sensorType: 'level_flow' },
    { sensorId: 'S002', sensorName: '井点2', latitude: 31.235, longitude: 121.48, status: 'warning', sensorType: 'level' },
    { sensorId: 'S003', sensorName: '井点3', latitude: 31.225, longitude: 121.465, status: 'normal', sensorType: 'flow' },
    { sensorId: 'S004', sensorName: '井点4', latitude: 31.24, longitude: 121.49, status: 'normal', sensorType: 'level_flow' },
  ]
  
  stats.value = {
    sensorCount: 4,
    onlineCount: 4,
    warningCount: 1,
    analysisCount: 128
  }
  
  latestData.value = [
    { sensorId: 'S001', level: 1.25, flow: 12.5, status: 'normal' },
    { sensorId: 'S002', level: 1.85, flow: 28.3, status: 'warning' },
    { sensorId: 'S003', level: null, flow: 15.2, status: 'normal' },
    { sensorId: 'S004', level: 1.15, flow: 10.8, status: 'normal' },
  ]
  
  addSensorMarkers()
}

// 获取液位样式
const getLevelClass = (level) => {
  if (!level) return ''
  if (level > 1.8) return 'text-danger'
  if (level > 1.5) return 'text-warning'
  return 'text-success'
}

// 获取状态标签类型
const getStatusType = (status) => {
  const types = { normal: 'success', warning: 'warning', offline: 'info' }
  return types[status] || 'info'
}

onMounted(() => {
  initMap()
  loadData()
})

onUnmounted(() => {
  if (map) {
    map.remove()
  }
})
</script>

<style scoped>
.dashboard {
  padding: 8px;
}

.stat-card {
  display: flex;
  align-items: center;
  padding: 20px;
}

.stat-icon {
  width: 56px;
  height: 56px;
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 28px;
  color: white;
  margin-right: 16px;
}

.stat-icon.blue { background: linear-gradient(135deg, #3b82f6, #2563eb); }
.stat-icon.green { background: linear-gradient(135deg, #10b981, #059669); }
.stat-icon.orange { background: linear-gradient(135deg, #f59e0b, #d97706); }
.stat-icon.purple { background: linear-gradient(135deg, #8b5cf6, #7c3aed); }

.stat-info {
  flex: 1;
}

.stat-value {
  font-size: 28px;
  font-weight: 700;
  color: #1f2937;
  line-height: 1.2;
}

.stat-label {
  font-size: 14px;
  color: #6b7280;
  margin-top: 4px;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  font-weight: 600;
}

.dashboard-map {
  height: 400px;
  border-radius: 8px;
}

.mt-4 {
  margin-top: 16px;
}

.text-success { color: #10b981; }
.text-warning { color: #f59e0b; }
.text-danger { color: #ef4444; }
</style>
