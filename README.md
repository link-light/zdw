# 污水管网入流入渗智能分析平台

基于 **Java Spring Boot + Vue.js + Python ML** 的毕业设计项目，实现传感器监控、数据分析、入流入渗分析与预测功能。

## 📋 项目架构

```
zdw_project/
├── backend-java/          # Java Spring Boot 后端
│   ├── src/main/java/com/sewage/
│   │   ├── entity/        # 实体类 (Sensor, SensorData, AnalysisResult, PredictionResult)
│   │   ├── repository/    # 数据访问层 (JPA)
│   │   ├── service/       # 业务逻辑层
│   │   ├── controller/    # REST API 控制器
│   │   └── config/        # 配置类 (CORS, Redis, Cache)
│   └── src/main/resources/
│       └── application.yml # 应用配置
├── frontend-vue/          # Vue.js 3 前端
│   ├── src/views/         # 页面视图
│   │   ├── Dashboard.vue  # 首页仪表盘
│   │   ├── MapView.vue    # 地图监控
│   │   ├── DataQuery.vue  # 数据查询
│   │   ├── Analysis.vue   # 入流入渗分析
│   │   ├── Prediction.vue # 降雨预测
│   │   └── SystemManage.vue # 系统管理
│   ├── src/api/           # API 封装
│   └── package.json
├── ml-service/            # Python 机器学习服务
│   ├── ml_api.py          # Flask API 服务
│   ├── analysis_model.py  # 随机森林/XGBoost 分析模型
│   └── prediction_model.py # LSTM 预测模型
└── database/
    └── schema.sql         # 数据库初始化脚本
```

## 🛠️ 技术栈

| 层级 | 技术 | 版本 |
|------|------|------|
| **后端** | Java | 17 |
| | Spring Boot | 3.2.0 |
| | Spring Data JPA | 3.2.0 |
| | MySQL | 8.0+ |
| | Redis | 7.0+ |
| **前端** | Vue.js | 3.3.4 |
| | Element Plus | 2.3.14 |
| | Leaflet | 1.9.4 |
| | ECharts | 5.4.3 |
| **机器学习** | Python | 3.9+ |
| | Flask | 3.0.0 |
| | Scikit-learn | 1.3.0 |
| | XGBoost | 2.0.0 |
| | TensorFlow | 2.13.0 |

## 🚀 快速启动

### 1. 启动数据库

```bash
# 安装 MySQL 和 Redis
# 然后执行数据库脚本
mysql -u root -p < database/schema.sql
```

### 2. 启动机器学习服务

```bash
cd ml-service

# 创建虚拟环境（推荐）
python -m venv venv
venv\Scripts\activate  # Windows

# 安装依赖
pip install -r requirements.txt

# 启动服务
python ml_api.py
# 服务运行在 http://localhost:5001
```

### 3. 启动 Java 后端

```bash
cd backend-java

# 使用 Maven 编译运行
mvn clean install
mvn spring-boot:run

# 或使用 IDE 直接运行 SewageAnalysisApplication.java
# 服务运行在 http://localhost:8080
```

### 4. 启动 Vue 前端

```bash
cd frontend-vue

# 安装依赖
npm install

# 启动开发服务器
npm run serve
# 访问 http://localhost:8081
```

## 📊 核心功能

### 1. 传感器位置地图标记与属性展示
- 使用 Leaflet 地图组件
- 传感器精准定位（经纬度）
- 点击标记查看属性信息（编号、位置、排水分区面积、管线长度等）
- 支持历史数据查询与导出

### 2. 传感器数据获取与预处理
- Java 后端接口对接数据库
- 实时采集液位、流量时序数据（分钟级）
- 数据预处理：
  - 线性插值法填补缺失值
  - 3σ 原则剔除异常值
  - 滑动窗口统计提取特征（旱天基准流量、液位波动幅度等）

### 3. 入流入渗分析（机器学习）
- 模型：随机森林 / XGBoost
- 输入特征：排水分区面积、管线长度、旱天基准流量、液位波动幅度
- 输出：入流入渗量、入流入渗指数
- 网格搜索超参数优化

### 4. 降雨场景入流入渗预测
- 模型：LSTM（长短期记忆网络）
- 融入降雨数据（降雨量、降雨时长）作为输入特征
- 预测未来 12-24 小时的入流入渗量
- 提供置信区间

## 🔌 API 接口

### 传感器接口
```
GET    /api/sensors              # 获取所有传感器
GET    /api/sensors/{id}         # 获取传感器详情
POST   /api/sensors              # 创建传感器
PUT    /api/sensors/{id}         # 更新传感器
DELETE /api/sensors/{id}         # 删除传感器
```

### 数据接口
```
GET    /api/data/timeseries/{id} # 获取时序数据
GET    /api/data/latest/{id}     # 获取最新数据
GET    /api/data/features/{id}   # 获取数据特征
```

### 机器学习接口
```
POST   /api/ml/analyze/{id}      # 入流入渗分析
POST   /api/ml/predict/{id}      # 入流入渗预测
GET    /api/ml/health            # 检查服务状态
```

## 📈 性能指标

- 平均响应时间：< 3s（通过缓存和异步处理实现）
- 支持并发：50+ 请求/秒
- 数据采集频率：1-10 分钟可配置
- 数据预处理延迟：< 5s

## 🔧 配置说明

### 后端配置 (application.yml)
```yaml
# 数据库
spring.datasource.url: jdbc:mysql://localhost:3306/sewage_analysis
spring.datasource.username: root
spring.datasource.password: root

# Redis
spring.data.redis.host: localhost
spring.data.redis.port: 6379

# ML服务
ml.service.url: http://localhost:5001
```

### 前端配置 (vue.config.js)
```javascript
devServer: {
  port: 8081,
  proxy: {
    '/api': {
      target: 'http://localhost:8080',  // 后端地址
      changeOrigin: true
    }
  }
}
```

## 📝 开发计划

- [x] 项目架构设计
- [x] 数据库设计与初始化
- [x] Spring Boot 后端开发
- [x] Vue.js 前端开发
- [x] Python ML 模型开发
- [ ] 传感器硬件对接（可选）
- [ ] 系统测试与优化
- [ ] 论文撰写

## 👨‍💻 作者

毕业设计项目 - 污水管网入流入渗智能分析平台

## 📄 许可证

本项目仅供学习研究使用。
