import { createRouter, createWebHistory } from 'vue-router'
import Dashboard from '../views/Dashboard.vue'
import MapView from '../views/MapView.vue'
import DataQuery from '../views/DataQuery.vue'
import Analysis from '../views/Analysis.vue'
import Prediction from '../views/Prediction.vue'
import SystemManage from '../views/SystemManage.vue'

const routes = [
  {
    path: '/',
    name: 'Dashboard',
    component: Dashboard,
    meta: { title: '首页' }
  },
  {
    path: '/map',
    name: 'MapView',
    component: MapView,
    meta: { title: '地图监控' }
  },
  {
    path: '/data',
    name: 'DataQuery',
    component: DataQuery,
    meta: { title: '数据查询' }
  },
  {
    path: '/analysis',
    name: 'Analysis',
    component: Analysis,
    meta: { title: '入流入渗分析' }
  },
  {
    path: '/prediction',
    name: 'Prediction',
    component: Prediction,
    meta: { title: '降雨预测' }
  },
  {
    path: '/system',
    name: 'SystemManage',
    component: SystemManage,
    meta: { title: '系统管理' }
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

router.beforeEach((to, from, next) => {
  if (to.meta.title) {
    document.title = to.meta.title + ' - 污水管网入流入渗智能分析平台'
  }
  next()
})

export default router
