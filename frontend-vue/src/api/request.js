import axios from 'axios'
import { ElMessage } from 'element-plus'

// Flask后端 (端口5000)
const flaskService = axios.create({
  baseURL: 'http://localhost:5000',
  timeout: 10000,
  headers: {
    'Content-Type': 'application/json'
  }
})

// ML服务 (端口5001)
const mlService = axios.create({
  baseURL: 'http://localhost:5001',
  timeout: 30000,
  headers: {
    'Content-Type': 'application/json'
  }
})

// 响应拦截器
const setupInterceptor = (service) => {
  service.interceptors.response.use(
    response => {
      return response.data
    },
    error => {
      console.error('API Error:', error)
      const message = error.response?.data?.error || error.message || '请求失败'
      ElMessage.error(message)
      return Promise.reject(error)
    }
  )
}

setupInterceptor(flaskService)
setupInterceptor(mlService)

export { flaskService, mlService }
export default flaskService
