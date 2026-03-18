-- 污水管网入流入渗智能分析平台 - 数据库脚本
-- MySQL 8.0+

-- 创建数据库
CREATE DATABASE IF NOT EXISTS sewage_analysis 
    DEFAULT CHARACTER SET utf8mb4 
    DEFAULT COLLATE utf8mb4_unicode_ci;

USE sewage_analysis;

-- ============================================
-- 传感器表
-- ============================================
CREATE TABLE IF NOT EXISTS sensors (
    sensor_id VARCHAR(20) PRIMARY KEY COMMENT '传感器编号',
    sensor_name VARCHAR(100) NOT NULL COMMENT '传感器名称',
    latitude DECIMAL(10, 6) NOT NULL COMMENT '纬度',
    longitude DECIMAL(10, 6) NOT NULL COMMENT '经度',
    install_location VARCHAR(200) COMMENT '安装位置',
    monitoring_range VARCHAR(100) COMMENT '监测范围',
    drainage_area DECIMAL(12, 2) NOT NULL COMMENT '排水分区面积(m²)',
    pipeline_length DECIMAL(10, 2) NOT NULL COMMENT '管线长度(m)',
    sensor_type VARCHAR(20) COMMENT '传感器类型：level/flow/level_flow',
    status VARCHAR(10) DEFAULT 'normal' COMMENT '状态：normal/warning/offline',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    INDEX idx_status (status),
    INDEX idx_type (sensor_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='传感器信息表';

-- ============================================
-- 传感器数据表（时序数据）
-- ============================================
CREATE TABLE IF NOT EXISTS sensor_data (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '主键ID',
    sensor_id VARCHAR(20) NOT NULL COMMENT '传感器编号',
    timestamp DATETIME NOT NULL COMMENT '数据时间戳',
    level DECIMAL(10, 3) COMMENT '液位(m)',
    flow DECIMAL(10, 3) COMMENT '流量(L/s)',
    rainfall DECIMAL(10, 2) DEFAULT 0 COMMENT '降雨量(mm)',
    temperature DECIMAL(5, 2) COMMENT '温度(℃)',
    is_processed BOOLEAN DEFAULT FALSE COMMENT '是否已预处理',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    INDEX idx_sensor_time (sensor_id, timestamp),
    INDEX idx_timestamp (timestamp),
    INDEX idx_processed (is_processed)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='传感器时序数据表';

-- ============================================
-- 分析结果表
-- ============================================
CREATE TABLE IF NOT EXISTS analysis_results (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '主键ID',
    sensor_id VARCHAR(20) NOT NULL COMMENT '传感器编号',
    analysis_time DATETIME NOT NULL COMMENT '分析时间',
    infiltration_volume DECIMAL(10, 3) COMMENT '入流入渗量(m³)',
    infiltration_index DECIMAL(10, 3) COMMENT '入流入渗指数',
    dry_weather_flow DECIMAL(10, 3) COMMENT '旱天基准流量(L/s)',
    level_fluctuation DECIMAL(10, 3) COMMENT '液位波动幅度(m)',
    model_type VARCHAR(20) COMMENT '模型类型：random_forest/xgboost',
    confidence DECIMAL(5, 4) COMMENT '置信度(0-1)',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    INDEX idx_sensor_analysis (sensor_id, analysis_time),
    INDEX idx_analysis_time (analysis_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='入流入渗分析结果表';

-- ============================================
-- 预测结果表
-- ============================================
CREATE TABLE IF NOT EXISTS prediction_results (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '主键ID',
    sensor_id VARCHAR(20) NOT NULL COMMENT '传感器编号',
    prediction_time DATETIME NOT NULL COMMENT '预测时间',
    target_time DATETIME NOT NULL COMMENT '预测目标时间点',
    predicted_infiltration DECIMAL(10, 3) COMMENT '预测入流入渗量(m³)',
    rainfall_input DECIMAL(10, 2) COMMENT '输入降雨量(mm)',
    rainfall_duration INT COMMENT '降雨时长(小时)',
    prediction_horizon INT DEFAULT 24 COMMENT '预测步长(小时)',
    model_version VARCHAR(20) COMMENT '模型版本',
    confidence_lower DECIMAL(10, 3) COMMENT '置信区间下限',
    confidence_upper DECIMAL(10, 3) COMMENT '置信区间上限',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    INDEX idx_sensor_prediction (sensor_id, target_time),
    INDEX idx_prediction_time (prediction_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='入流入渗预测结果表';

-- ============================================
-- 插入示例数据
-- ============================================

-- 示例传感器数据
INSERT INTO sensors (sensor_id, sensor_name, latitude, longitude, install_location, monitoring_range, drainage_area, pipeline_length, sensor_type, status) VALUES
('S001', '井点1', 31.230400, 121.473700, '黄浦区南京东路', '500m半径', 15000.00, 6000.00, 'level_flow', 'normal'),
('S002', '井点2', 31.235000, 121.480000, '静安区静安寺', '400m半径', 12000.00, 4800.00, 'level', 'warning'),
('S003', '井点3', 31.225000, 121.465000, '徐汇区徐家汇', '600m半径', 20000.00, 8000.00, 'flow', 'normal'),
('S004', '井点4', 31.240000, 121.490000, '浦东新区陆家嘴', '800m半径', 25000.00, 10000.00, 'level_flow', 'normal'),
('S005', '井点5', 31.215000, 121.455000, '长宁区中山公园', '450m半径', 11000.00, 4500.00, 'level', 'offline');

-- 示例时序数据（过去24小时，每10分钟一条）
SET @start_time = DATE_SUB(NOW(), INTERVAL 1 DAY);

INSERT INTO sensor_data (sensor_id, timestamp, level, flow, rainfall, is_processed)
SELECT 
    'S001' as sensor_id,
    DATE_ADD(@start_time, INTERVAL (t * 10) MINUTE) as timestamp,
    1.2 + 0.3 * SIN((HOUR(DATE_ADD(@start_time, INTERVAL (t * 10) MINUTE)) - 6) * PI() / 12) + RAND() * 0.1 as level,
    15 + 5 * SIN((HOUR(DATE_ADD(@start_time, INTERVAL (t * 10) MINUTE)) - 6) * PI() / 12) + RAND() * 2 as flow,
    IF(RAND() > 0.9, RAND() * 10, 0) as rainfall,
    TRUE as is_processed
FROM (
    SELECT @row := @row + 1 as t
    FROM (SELECT 0 UNION SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4) t1,
         (SELECT 0 UNION SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4) t2,
         (SELECT @row := -1) init
    LIMIT 144
) numbers;

-- 示例分析结果
INSERT INTO analysis_results (sensor_id, analysis_time, infiltration_volume, infiltration_index, dry_weather_flow, level_fluctuation, model_type, confidence) VALUES
('S001', NOW(), 125.80, 8.39, 10.50, 0.85, 'random_forest', 0.92),
('S002', NOW(), 98.50, 8.21, 8.30, 0.72, 'xgboost', 0.88),
('S003', NOW(), 156.30, 7.82, 12.10, 0.95, 'random_forest', 0.90),
('S004', NOW(), 189.60, 7.58, 14.20, 1.05, 'random_forest', 0.94);

-- 示例预测结果
INSERT INTO prediction_results (sensor_id, prediction_time, target_time, predicted_infiltration, rainfall_input, rainfall_duration, prediction_horizon, model_version, confidence_lower, confidence_upper) VALUES
('S001', NOW(), DATE_ADD(NOW(), INTERVAL 24 HOUR), 156.80, 25.0, 3, 24, 'lstm_v1', 132.80, 180.80),
('S002', NOW(), DATE_ADD(NOW(), INTERVAL 24 HOUR), 128.50, 20.0, 2, 24, 'lstm_v1', 108.50, 148.50),
('S003', NOW(), DATE_ADD(NOW(), INTERVAL 24 HOUR), 195.30, 30.0, 4, 24, 'lstm_v1', 165.30, 225.30);

-- ============================================
-- 创建视图（方便查询）
-- ============================================

-- 传感器最新数据视图
CREATE OR REPLACE VIEW v_sensor_latest AS
SELECT s.*, d.level, d.flow, d.rainfall, d.timestamp as last_data_time
FROM sensors s
LEFT JOIN (
    SELECT sensor_id, level, flow, rainfall, timestamp
    FROM sensor_data sd1
    WHERE timestamp = (
        SELECT MAX(timestamp) 
        FROM sensor_data sd2 
        WHERE sd2.sensor_id = sd1.sensor_id
    )
) d ON s.sensor_id = d.sensor_id;

-- 传感器统计视图
CREATE OR REPLACE VIEW v_sensor_stats AS
SELECT 
    sensor_id,
    COUNT(*) as data_count,
    MIN(timestamp) as first_record,
    MAX(timestamp) as last_record,
    AVG(level) as avg_level,
    AVG(flow) as avg_flow,
    MAX(level) as max_level,
    MAX(flow) as max_flow
FROM sensor_data
GROUP BY sensor_id;
