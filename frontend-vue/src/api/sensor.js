import { flaskService, mlService } from './request'

// 传感器相关API (Flask后端 5000端口)
export const sensorApi = {
  // 获取所有传感器
  getAllSensors() {
    return flaskService.get('/api/sensors')
  },

  // 获取传感器详情
  getSensorById(sensorId) {
    return flaskService.get(`/api/sensors/${sensorId}`)
  },

  // 获取在线传感器
  getActiveSensors() {
    return flaskService.get('/api/sensors/active')
  },

  // 创建传感器
  createSensor(data) {
    return flaskService.post('/api/sensors', data)
  },

  // 更新传感器
  updateSensor(sensorId, data) {
    return flaskService.put(`/api/sensors/${sensorId}`, data)
  },

  // 删除传感器
  deleteSensor(sensorId) {
    return flaskService.delete(`/api/sensors/${sensorId}`)
  },

  // 搜索传感器
  searchSensors(keyword) {
    return flaskService.get('/api/sensors/search', { params: { keyword } })
  }
}

// 传感器数据API (Flask后端 5000端口)
export const dataApi = {
  // 获取时序数据
  getTimeSeries(sensorId, start, end) {
    return flaskService.get(`/api/data/timeseries/${sensorId}`, {
      params: { start, end }
    })
  },

  // 获取最新数据
  getLatestData(sensorId) {
    return flaskService.get(`/api/data/latest/${sensorId}`)
  },

  // 获取最近数据
  getRecentData(sensorId, limit = 100) {
    return flaskService.get(`/api/data/recent/${sensorId}`, {
      params: { limit }
    })
  },

  // 获取数据特征
  getDataFeatures(sensorId, windowSize = 24) {
    return flaskService.get(`/api/data/features/${sensorId}`, {
      params: { windowSize }
    })
  },

  // 批量保存数据
  saveBatchData(dataList) {
    return flaskService.post('/api/data/batch', dataList)
  }
}

// 机器学习API (ML服务 5001端口)
export const mlApi = {
  // 入流入渗分析
  analyzeInfiltration(sensorId, modelType = 'random_forest') {
    return mlService.post(`/api/ml/analyze/${sensorId}`, null, {
      params: { modelType }
    })
  },

  // 入流入渗预测
  predictInfiltration(sensorId, rainfall, duration) {
    return mlService.post(`/api/ml/predict/${sensorId}`, {
      rainfall,
      duration
    })
  },

  // 获取最新分析结果
  getLatestAnalysis(sensorId) {
    return mlService.get(`/api/ml/analysis/${sensorId}/latest`)
  },

  // 获取最新预测结果
  getLatestPredictions(sensorId, limit = 10) {
    return mlService.get(`/api/ml/prediction/${sensorId}/latest`, {
      params: { limit }
    })
  },

  // 批量分析
  batchAnalyze(sensorIds, modelType = 'random_forest') {
    return mlService.post('/api/ml/analyze/batch', sensorIds, {
      params: { modelType }
    })
  },

  // 检查ML服务健康
  checkMLHealth() {
    return mlService.get('/api/ml/health')
  }
}
