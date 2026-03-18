# 污水管网入流入渗智能分析平台

[![Python](https://img.shields.io/badge/Python-3.11-blue)](https://python.org)
[![Node.js](https://img.shields.io/badge/Node.js-18-green)](https://nodejs.org)
[![Vue.js](https://img.shields.io/badge/Vue.js-3-brightgreen)](https://vuejs.org)
[![License](https://img.shields.io/badge/License-MIT-yellow)](LICENSE)

基于 Java + Python + Vue.js 的污水管网入流入渗智能分析平台，用于毕业设计。

## 🚀 快速开始

### 环境要求

- Windows 10/11
- 4GB+ 内存
- 网络连接（首次启动需要下载环境）

### 一键启动

```bash
# 克隆仓库
git clone https://github.com/link-light/zdw.git
cd zdw

# 首次启动（自动下载环境）
首次启动_自动下载环境.bat
```

启动后会自动：
1. 下载 Python 3.11（10MB）
2. 下载 Node.js 18（30MB）
3. 安装项目依赖
4. 启动所有服务
5. 打开浏览器访问 http://localhost:8081

---

## 📁 项目结构

```
zdw/
├── backend/              # Flask 后端 (Python)
│   └── app.py           # 主程序
├── ml-service/          # 机器学习服务 (Python)
│   ├── ml_api.py        # API接口
│   ├── analysis_model.py    # 随机森林/XGBoost
│   └── prediction_model.py  # LSTM预测
├── frontend-vue/        # Vue 3 前端
│   ├── src/
│   │   ├── views/       # 页面组件
│   │   ├── api/         # API封装
│   │   └── router/      # 路由配置
│   └── package.json
├── database/            # 数据库脚本
│   └── schema.sql       # MySQL初始化
├── 首次启动_自动下载环境.bat  # 一键启动脚本 ⭐
└── README.md
```

---

## 🛠️ 核心功能

### 1. 传感器地图监控
- 基于 Leaflet 的地图展示
- 传感器位置标记
- 点击查看详细信息

### 2. 数据查询与分析
- 液位、流量时序数据
- 数据预处理（缺失值填补、异常值剔除）
- 滑动窗口特征提取

### 3. 入流入渗分析
- 随机森林 / XGBoost 模型
- 特征重要性分析
- 网格搜索超参数优化

### 4. 降雨预测
- LSTM 时序预测模型
- 融合降雨数据
- 12-24小时入渗量预测

---

## 📊 技术栈

| 层级 | 技术 | 说明 |
|------|------|------|
| 前端 | Vue 3 + Element Plus | 现代化UI框架 |
| 前端 | ECharts | 数据可视化 |
| 前端 | Leaflet | 地图组件 |
| 后端 | Flask (Python) | RESTful API |
| ML | Scikit-learn | 机器学习 |
| ML | XGBoost | 梯度提升 |
| ML | TensorFlow | LSTM模型 |
| 数据库 | MySQL | 数据存储 |
| 缓存 | Redis | 性能优化 |

---

## 🔧 手动部署

如果自动脚本失败，可以手动部署：

### 1. 安装 Python 3.11
下载：https://www.python.org/downloads/release/python-3118/

```bash
pip install flask flask-cors numpy pandas scikit-learn xgboost tensorflow
```

### 2. 安装 Node.js 18
下载：https://nodejs.org/en/download/

```bash
cd frontend-vue
npm install
npm run serve
```

### 3. 启动服务

```bash
# 终端1：启动ML服务
cd ml-service
python ml_api.py

# 终端2：启动Flask后端
cd backend
python app.py

# 终端3：启动Vue前端
cd frontend-vue
npm run serve
```

---

## 🌐 API 接口

| 接口 | 方法 | 说明 |
|------|------|------|
| `/api/health` | GET | 健康检查 |
| `/api/sensors` | GET | 传感器列表 |
| `/api/data/timeseries/{id}` | GET | 时序数据 |
| `/api/ml/analyze/{id}` | POST | 入流分析 |
| `/api/ml/predict/{id}` | POST | 降雨预测 |

---

## ⚠️ 常见问题

### 1. 端口被占用
修改以下文件中的端口：
- `backend/app.py` - Flask端口
- `ml-service/ml_api.py` - ML服务端口
- `frontend-vue/vue.config.js` - Vue端口

### 2. 防火墙拦截
首次运行时Windows可能会拦截，请点击"允许访问"。

### 3. 内存不足
如果启动失败，尝试关闭其他程序释放内存。

---

## 📄 许可证

本项目仅供学习研究使用。

---

**毕业设计项目 - 污水管网入流入渗智能分析平台**
