"""
机器学习服务API
提供入流入渗分析和预测的REST接口
"""

import os
import json
import logging
import numpy as np
import pandas as pd
from flask import Flask, request, jsonify
from flask_cors import CORS
from datetime import datetime

import sys
import os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from analysis_model import InfiltrationAnalyzer
from prediction_model import InfiltrationPredictor

# 配置日志
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)

app = Flask(__name__)
CORS(app, resources={r"/api/*": {"origins": "*"}})

# 模型实例
analyzer = InfiltrationAnalyzer()
predictor = InfiltrationPredictor()

# 模型路径
MODEL_DIR = os.path.join(os.path.dirname(__file__), 'models')
os.makedirs(MODEL_DIR, exist_ok=True)

ANALYSIS_MODEL_PATH = os.path.join(MODEL_DIR, 'analysis_model.pkl')
PREDICTION_MODEL_PATH = os.path.join(MODEL_DIR, 'prediction_model.h5')


def load_models():
    """加载预训练模型"""
    try:
        if os.path.exists(ANALYSIS_MODEL_PATH):
            analyzer.load_model(ANALYSIS_MODEL_PATH)
            logger.info("Analysis model loaded successfully")
        else:
            logger.warning("Analysis model not found, will train on first request")
        
        if os.path.exists(PREDICTION_MODEL_PATH):
            predictor.load_model(PREDICTION_MODEL_PATH)
            logger.info("Prediction model loaded successfully")
        else:
            logger.warning("Prediction model not found, will train on first request")
    except Exception as e:
        logger.error(f"Error loading models: {e}")


@app.route('/api/ml/health', methods=['GET'])
def health_check():
    """健康检查接口"""
    return jsonify({
        'status': 'healthy',
        'service': 'ML Service',
        'timestamp': datetime.now().isoformat(),
        'models_loaded': {
            'analyzer': analyzer.model is not None,
            'predictor': predictor.model is not None
        }
    })


@app.route('/api/ml/analyze', methods=['POST'])
def analyze_infiltration():
    """
    入流入渗分析接口
    
    请求体：
    {
        "sensor_id": "S001",
        "model_type": "random_forest",  # 或 "xgboost"
        "drainage_area": 10000,
        "pipeline_length": 5000,
        "dry_weather_flow": 10.5,
        "level_fluctuation": 0.8,
        "avg_flow": 15.2,
        "avg_level": 1.5
    }
    """
    try:
        data = request.get_json()
        logger.info(f"Analysis request for sensor: {data.get('sensor_id')}")
        
        # 提取特征
        features = {
            'drainage_area': data.get('drainage_area', 10000),
            'pipeline_length': data.get('pipeline_length', 5000),
            'dry_weather_flow': data.get('dry_weather_flow', 0),
            'level_fluctuation': data.get('level_fluctuation', 0),
            'avg_flow': data.get('avg_flow', 0),
            'avg_level': data.get('avg_level', 0)
        }
        
        # 训练或加载模型
        if analyzer.model is None:
            logger.info("Training new analysis model...")
            analyzer.train_model(model_type=data.get('model_type', 'random_forest'))
            analyzer.save_model(ANALYSIS_MODEL_PATH)
        
        # 进行分析
        result = analyzer.predict(features)
        
        return jsonify({
            'sensor_id': data.get('sensor_id'),
            'infiltration_volume': float(result['infiltration_volume']),
            'infiltration_index': float(result['infiltration_index']),
            'confidence': float(result['confidence']),
            'model_type': data.get('model_type', 'random_forest'),
            'features_used': features,
            'timestamp': datetime.now().isoformat()
        })
        
    except Exception as e:
        logger.error(f"Analysis error: {e}")
        return jsonify({'error': str(e)}), 500


@app.route('/api/ml/predict', methods=['POST'])
def predict_infiltration():
    """
    入流入渗预测接口（LSTM）
    
    请求体：
    {
        "sensor_id": "S001",
        "rainfall": 25.5,
        "duration": 3,
        "prediction_horizon": 24,
        "time_series": [
            {"level": 1.2, "flow": 10.0, "rainfall": 0},
            {"level": 1.3, "flow": 12.0, "rainfall": 5},
            ...
        ]
    }
    """
    try:
        data = request.get_json()
        logger.info(f"Prediction request for sensor: {data.get('sensor_id')}")
        
        rainfall = data.get('rainfall', 0)
        duration = data.get('duration', 1)
        horizon = data.get('prediction_horizon', 24)
        time_series = data.get('time_series', [])
        
        # 转换时序数据
        if time_series:
            df = pd.DataFrame(time_series)
        else:
            # 生成模拟数据
            df = generate_mock_timeseries()
        
        # 训练或加载模型
        if predictor.model is None:
            logger.info("Training new prediction model...")
            predictor.train_model(df)
            predictor.save_model(PREDICTION_MODEL_PATH)
        
        # 进行预测
        result = predictor.predict(df, rainfall, duration, horizon)
        
        return jsonify({
            'sensor_id': data.get('sensor_id'),
            'predicted_infiltration': float(result['prediction']),
            'confidence_lower': float(result['confidence_interval'][0]),
            'confidence_upper': float(result['confidence_interval'][1]),
            'rainfall_input': rainfall,
            'duration': duration,
            'prediction_horizon': horizon,
            'model_version': 'lstm_v1',
            'timestamp': datetime.now().isoformat()
        })
        
    except Exception as e:
        logger.error(f"Prediction error: {e}")
        return jsonify({'error': str(e)}), 500


@app.route('/api/ml/train/analysis', methods=['POST'])
def train_analysis_model():
    """训练分析模型"""
    try:
        data = request.get_json()
        model_type = data.get('model_type', 'random_forest')
        
        # 生成训练数据
        train_data = generate_mock_training_data()
        
        # 训练模型
        metrics = analyzer.train_model(train_data, model_type=model_type)
        analyzer.save_model(ANALYSIS_MODEL_PATH)
        
        return jsonify({
            'status': 'success',
            'model_type': model_type,
            'metrics': metrics,
            'model_path': ANALYSIS_MODEL_PATH
        })
        
    except Exception as e:
        logger.error(f"Training error: {e}")
        return jsonify({'error': str(e)}), 500


@app.route('/api/ml/train/prediction', methods=['POST'])
def train_prediction_model():
    """训练预测模型"""
    try:
        # 生成训练数据
        train_data = generate_mock_timeseries(days=30)
        
        # 训练模型
        history = predictor.train_model(train_data)
        predictor.save_model(PREDICTION_MODEL_PATH)
        
        return jsonify({
            'status': 'success',
            'final_loss': float(history['loss'][-1]),
            'val_loss': float(history['val_loss'][-1]),
            'model_path': PREDICTION_MODEL_PATH
        })
        
    except Exception as e:
        logger.error(f"Training error: {e}")
        return jsonify({'error': str(e)}), 500


def generate_mock_training_data():
    """生成模拟训练数据"""
    np.random.seed(42)
    n_samples = 1000
    
    data = {
        'drainage_area': np.random.uniform(5000, 50000, n_samples),
        'pipeline_length': np.random.uniform(1000, 20000, n_samples),
        'dry_weather_flow': np.random.uniform(5, 50, n_samples),
        'level_fluctuation': np.random.uniform(0.1, 2.0, n_samples),
        'avg_flow': np.random.uniform(10, 100, n_samples),
        'avg_level': np.random.uniform(0.5, 3.0, n_samples),
    }
    
    # 计算入流入渗量（带噪声的线性关系）
    base_infiltration = (
        0.001 * data['drainage_area'] +
        0.0001 * data['pipeline_length'] +
        0.5 * data['dry_weather_flow'] +
        2.0 * data['level_fluctuation']
    )
    data['infiltration_volume'] = base_infiltration + np.random.normal(0, 5, n_samples)
    data['infiltration_index'] = data['infiltration_volume'] / data['drainage_area'] * 1000
    
    return pd.DataFrame(data)


def generate_mock_timeseries(days=7):
    """生成模拟时序数据"""
    np.random.seed(42)
    
    # 生成分钟级数据
    timestamps = pd.date_range(
        start=datetime.now() - pd.Timedelta(days=days),
        end=datetime.now(),
        freq='1min'
    )
    
    n = len(timestamps)
    
    # 基础液位和流量（周期性变化）
    hour_of_day = timestamps.hour + timestamps.minute / 60
    base_level = 1.2 + 0.3 * np.sin(2 * np.pi * hour_of_day / 24)
    base_flow = 15 + 5 * np.sin(2 * np.pi * hour_of_day / 24)
    
    # 添加噪声和趋势
    data = pd.DataFrame({
        'timestamp': timestamps,
        'level': base_level + np.random.normal(0, 0.05, n) + np.linspace(0, 0.2, n),
        'flow': base_flow + np.random.normal(0, 1, n) + np.linspace(0, 3, n),
        'rainfall': np.random.exponential(0.5, n) * (np.random.random(n) < 0.1),
    })
    
    return data


if __name__ == '__main__':
    load_models()
    app.run(host='0.0.0.0', port=5001, debug=True)
