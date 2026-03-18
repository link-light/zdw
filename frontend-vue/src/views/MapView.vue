<template>
  <div class="map-view">
    <el-row :gutter="16" class="full-height">
      <!-- 左侧地图 -->
      <el-col :span="18" class="full-height">
        <el-card class="map-card">
          <div id="main-map" class="main-map"></div>
          
          <!-- 地图图例 -->
          <div class="map-legend">
            <div class="legend-item">
              <span class="legend-dot normal"></span>
              <span>正常运行</span>
            </div>
            <div class="legend-item">
              <span class="legend-dot warning"></span>
              <span>异常预警</span>
            </div>
            <div class="legend-item">
              <span class="legend-dot offline"></span>
              <span>离线</span>
            </div>
          </div>
        </el-card>
      </el-col>
      
      <!-- 右侧传感器列表 -->
      <el-col :span="6" class="full-height">
        <el-card class="sensor-list-card">
          <template #header>
            <div class="card-header">
              <span>传感器列表</span>
              <el-input
                v-model="searchKeyword"
                placeholder="搜索传感器"
                size="small"
                clearable
                style="width: 120px"
              >
                <template #prefix>
                  <el-icon><Search /></el-icon>
                </template>
              </el-input>
            </div>
          </template>
          
          <div class="sensor-list">
            <div
              v-for="sensor in filteredSensors"
              :key="sensor.sensorId"
              class="sensor-item"
              :class="{ active: selectedSensor?.sensorId === sensor.sensorId }"
              @click="selectSensor(sensor)"
            >
              <div class="sensor-header">
                <span class="sensor-name">{{ sensor.sensorName }}</span>
                <el-tag :type="getStatusType(sensor.status)" size="small">
                  {{ getStatusText(sensor.status) }}
                </el-tag>
              </div>
              <div class="sensor-info">
                <p>编号: {{ sensor.sensorId }}</p>
                <p>位置: {{ sensor.installLocation || '未知' }}</p>
                <p>类型: {{ getTypeText(sensor.sensorType) }}</p>
              </div>
            </div>
          </div>
        </el-card>
        
        <!-- 选中传感器详情 -->
        <el-card v-if="selectedSensor" class="sensor-detail-card mt-4">
          <template #header>
            <div class="card-header">
              <span>传感器详情</span>
            </div>
          </template>
          <div class="detail-content">
            <p><label>编号:</label> {{ selectedSensor.sensorId }}</p>
            <p><label>名称:</label> {{ selectedSensor.sensorName }}</p>
            <p><label>安装位置:</label> {{ selectedSensor.installLocation || '未知' }}</p>
            <p><label>监测范围:</label> {{ selectedSensor.monitoringRange || '未知' }}</p>
            <p><label>排水分区面积:</label> {{ selectedSensor.drainageArea }} m²</p>
            <p><label>管线长度:</label> {{ selectedSensor.pipelineLength }} m</p>
            <p><label>坐标:</label> {{ selectedSensor.latitude.toFixed(4) }}, {{ selectedSensor.longitude.toFixed(4) }}</p>
            <p><label>状态:</label> <el-tag :type="getStatusType(selectedSensor.status)">{{ getStatusText(selectedSensor.status) }}</el-tag></p>
          </div>
          <div class="detail-actions">
            <el-button type="primary" size="small" @click="viewData(selectedSensor)">
              查看数据
            </el-button>
            <el-button type="success" size="small" @click="analyzeSensor(selectedSensor)">
              分析
            </el-button>
          </div>
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>

<script setup>
import { ref, computed, onMounted, onUnmounted } from 'vue'
import { useRouter } from 'vue-router'
import { sensorApi } from '../api/sensor'
import L from 'leaflet'

const router = useRouter()
const sensors = ref([])
const selectedSensor = ref(null)
const searchKeyword = ref('')
let map = null
let markers = []

// 过滤后的传感器列表
const filteredSensors = computed(() => {
  if (!searchKeyword.value) return sensors.value
  return sensors.value.filter(s => 
    s.sensorName.toLowerCase().includes(searchKeyword.value.toLowerCase()) ||
    s.sensorId.toLowerCase().includes(searchKeyword.value.toLowerCase())
  )
})

// 初始化地图
const initMap = () => {
  map = L.map('main-map').setView([31.2304, 121.4737], 11)
  
  L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
    maxZoom: 19,
    attribution: '© OpenStreetMap'
  }).addTo(map)
}

// 添加标记
const addMarkers = () => {
  markers.forEach(m => map.removeLayer(m))
  markers = []
  
  sensors.value.forEach(sensor => {
    const color = sensor.status === 'normal' ? '#10b981' : 
                  sensor.status === 'warning' ? '#f59e0b' : '#6b7280'
    
    const icon = L.divIcon({
      className: 'custom-marker',
      html: `<div style="
        width: 24px; 
        height: 24px; 
        background-color: ${color}; 
        border-radius: 50%; 
        border: 3px solid white;
        box-shadow: 0 2px 6px rgba(0,0,0,0.4);
        display: flex;
        align-items: center;
        justify-content: center;
        color: white;
        font-weight: bold;
        font-size: 12px;
      ">${sensor.sensorId.slice(-2)}</div>`,
      iconSize: [24, 24],
      iconAnchor: [12, 12]
    })
    
    const marker = L.marker([sensor.latitude, sensor.longitude], { icon })
      .addTo(map)
      .bindPopup(`
        <div style="min-width: 200px;">
          <h4 style="margin: 0 0 8px 0;">${sensor.sensorName}</h4>
          <p style="margin: 4px 0;">编号: ${sensor.sensorId}</p>
          <p style="margin: 4px 0;">状态: ${getStatusText(sensor.status)}</p>
          <p style="margin: 4px 0;">面积: ${sensor.drainageArea} m²</p>
          <p style="margin: 4px 0;">管长: ${sensor.pipelineLength} m</p>
        </div>
      `)
    
    marker.on('click', () => {
      selectedSensor.value = sensor
    })
    
    markers.push(marker)
  })
}

// 选择传感器
const selectSensor = (sensor) => {
  selectedSensor.value = sensor
  map.setView([sensor.latitude, sensor.longitude], 15)
}

// 查看数据
const viewData = (sensor) => {
  router.push(`/data?sensorId=${sensor.sensorId}`)
}

// 分析传感器
const analyzeSensor = (sensor) => {
  router.push(`/analysis?sensorId=${sensor.sensorId}`)
}

// 加载数据
const loadData = async () => {
  try {
    const res = await sensorApi.getAllSensors()
    sensors.value = res || []
    addMarkers()
  } catch (error) {
    console.error('加载传感器失败:', error)
    loadMockData()
  }
}

// 模拟数据
const loadMockData = () => {
  sensors.value = [
    { 
      sensorId: 'S001', sensorName: '井点1', 
      latitude: 31.2304, longitude: 121.4737, 
      status: 'normal', sensorType: 'level_flow',
      installLocation: '黄浦区南京东路',
      monitoringRange: '500m半径',
      drainageArea: 15000, pipelineLength: 6000
    },
    { 
      sensorId: 'S002', sensorName: '井点2', 
      latitude: 31.235, longitude: 121.48, 
      status: 'warning', sensorType: 'level',
      installLocation: '静安区静安寺',
      monitoringRange: '400m半径',
      drainageArea: 12000, pipelineLength: 4800
    },
    { 
      sensorId: 'S003', sensorName: '井点3', 
      latitude: 31.225, longitude: 121.465, 
      status: 'normal', sensorType: 'flow',
      installLocation: '徐汇区徐家汇',
      monitoringRange: '600m半径',
      drainageArea: 20000, pipelineLength: 8000
    },
    { 
      sensorId: 'S004', sensorName: '井点4', 
      latitude: 31.24, longitude: 121.49, 
      status: 'normal', sensorType: 'level_flow',
      installLocation: '浦东新区陆家嘴',
      monitoringRange: '800m半径',
      drainageArea: 25000, pipelineLength: 10000
    },
    { 
      sensorId: 'S005', sensorName: '井点5', 
      latitude: 31.215, longitude: 121.455, 
      status: 'offline', sensorType: 'level',
      installLocation: '长宁区中山公园',
      monitoringRange: '450m半径',
      drainageArea: 11000, pipelineLength: 4500
    },
  ]
  addMarkers()
}

// 获取状态类型
const getStatusType = (status) => {
  const types = { normal: 'success', warning: 'warning', offline: 'info' }
  return types[status] || 'info'
}

// 获取状态文本
const getStatusText = (status) => {
  const texts = { normal: '正常', warning: '预警', offline: '离线' }
  return texts[status] || status
}

// 获取类型文本
const getTypeText = (type) => {
  const texts = { level: '液位', flow: '流量', level_flow: '液位+流量' }
  return texts[type] || type
}

onMounted(() => {
  initMap()
  loadData()
})

onUnmounted(() => {
  if (map) map.remove()
})
</script>

<style scoped>
.map-view {
  height: calc(100vh - 140px);
}

.full-height {
  height: 100%;
}

.full-height :deep(.el-card) {
  height: 100%;
  display: flex;
  flex-direction: column;
}

.full-height :deep(.el-card__body) {
  flex: 1;
  overflow: hidden;
  padding: 0;
}

.map-card {
  position: relative;
}

.main-map {
  height: 100%;
  width: 100%;
  border-radius: 4px;
}

.map-legend {
  position: absolute;
  bottom: 20px;
  left: 20px;
  background: white;
  padding: 12px 16px;
  border-radius: 8px;
  box-shadow: 0 2px 8px rgba(0,0,0,0.15);
  display: flex;
  gap: 16px;
  z-index: 1000;
}

.legend-item {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 12px;
  color: #4b5563;
}

.legend-dot {
  width: 12px;
  height: 12px;
  border-radius: 50%;
}

.legend-dot.normal { background-color: #10b981; }
.legend-dot.warning { background-color: #f59e0b; }
.legend-dot.offline { background-color: #6b7280; }

.sensor-list-card :deep(.el-card__body) {
  padding: 16px;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  font-weight: 600;
}

.sensor-list {
  overflow-y: auto;
  max-height: calc(100% - 60px);
}

.sensor-item {
  padding: 12px;
  border: 1px solid #e5e7eb;
  border-radius: 8px;
  margin-bottom: 8px;
  cursor: pointer;
  transition: all 0.3s;
}

.sensor-item:hover,
.sensor-item.active {
  border-color: #3b82f6;
  background-color: #eff6ff;
}

.sensor-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 8px;
}

.sensor-name {
  font-weight: 600;
  color: #1f2937;
}

.sensor-info {
  font-size: 12px;
  color: #6b7280;
}

.sensor-info p {
  margin: 2px 0;
}

.sensor-detail-card {
  max-height: 350px;
}

.sensor-detail-card :deep(.el-card__body) {
  padding: 16px;
}

.detail-content {
  font-size: 13px;
}

.detail-content p {
  margin: 8px 0;
  display: flex;
  justify-content: space-between;
}

.detail-content label {
  color: #6b7280;
}

.detail-actions {
  margin-top: 16px;
  display: flex;
  gap: 8px;
}

.mt-4 {
  margin-top: 16px;
}
</style>
