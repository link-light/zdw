"""
入流入渗分析模型
基于随机森林或XGBoost的回归分析
"""

import numpy as np
import pandas as pd
import joblib
from typing import Dict, List, Optional
from sklearn.ensemble import RandomForestRegressor
from sklearn.model_selection import train_test_split, GridSearchCV
from sklearn.preprocessing import StandardScaler
from sklearn.metrics import mean_squared_error, r2_score, mean_absolute_error
import xgboost as xgb


class InfiltrationAnalyzer:
    """
    入流入渗分析器
    
    使用随机森林或XGBoost模型分析入流入渗量与各指标的关系
    输入特征：排水分区面积、管线长度、旱天基准流量、液位波动幅度等
    输出：入流入渗量、入流入渗指数
    """
    
    FEATURE_COLUMNS = [
        'drainage_area',
        'pipeline_length',
        'dry_weather_flow',
        'level_fluctuation',
        'avg_flow',
        'avg_level'
    ]
    
    TARGET_COLUMNS = ['infiltration_volume', 'infiltration_index']
    
    def __init__(self):
        self.model = None
        self.scaler = StandardScaler()
        self.model_type = 'random_forest'
        self.feature_importance = None
    
    def train_model(self, data: Optional[pd.DataFrame] = None, 
                   model_type: str = 'random_forest',
                   test_size: float = 0.2) -> Dict:
        """
        训练分析模型
        
        Args:
            data: 训练数据DataFrame，如果为None则生成模拟数据
            model_type: 模型类型，'random_forest' 或 'xgboost'
            test_size: 测试集比例
            
        Returns:
            训练指标字典
        """
        self.model_type = model_type
        
        # 如果没有提供数据，生成模拟数据
        if data is None:
            data = self._generate_mock_data()
        
        # 准备特征和标签
        X = data[self.FEATURE_COLUMNS]
        y_volume = data['infiltration_volume']
        y_index = data['infiltration_index']
        
        # 数据标准化
        X_scaled = self.scaler.fit_transform(X)
        
        # 分割训练集和测试集
        X_train, X_test, y_vol_train, y_vol_test = train_test_split(
            X_scaled, y_volume, test_size=test_size, random_state=42
        )
        
        # 创建模型
        if model_type == 'random_forest':
            self.model = RandomForestRegressor(
                n_estimators=100,
                max_depth=10,
                min_samples_split=5,
                min_samples_leaf=2,
                random_state=42,
                n_jobs=-1
            )
        elif model_type == 'xgboost':
            self.model = xgb.XGBRegressor(
                n_estimators=100,
                max_depth=6,
                learning_rate=0.1,
                subsample=0.8,
                colsample_bytree=0.8,
                random_state=42,
                n_jobs=-1
            )
        else:
            raise ValueError(f"Unsupported model type: {model_type}")
        
        # 网格搜索超参数优化
        if model_type == 'random_forest':
            param_grid = {
                'n_estimators': [50, 100, 200],
                'max_depth': [5, 10, 15],
                'min_samples_split': [2, 5, 10]
            }
        else:  # xgboost
            param_grid = {
                'n_estimators': [50, 100, 200],
                'max_depth': [3, 6, 9],
                'learning_rate': [0.05, 0.1, 0.2]
            }
        
        grid_search = GridSearchCV(
            self.model, param_grid, 
            cv=3, scoring='neg_mean_squared_error',
            n_jobs=-1, verbose=0
        )
        
        # 训练模型
        grid_search.fit(X_train, y_vol_train)
        self.model = grid_search.best_estimator_
        
        # 评估模型
        y_pred = self.model.predict(X_test)
        
        metrics = {
            'mse': float(mean_squared_error(y_vol_test, y_pred)),
            'rmse': float(np.sqrt(mean_squared_error(y_vol_test, y_pred))),
            'mae': float(mean_absolute_error(y_vol_test, y_pred)),
            'r2': float(r2_score(y_vol_test, y_pred)),
            'best_params': grid_search.best_params_
        }
        
        # 计算特征重要性
        if hasattr(self.model, 'feature_importances_'):
            self.feature_importance = dict(zip(
                self.FEATURE_COLUMNS,
                self.model.feature_importances_.tolist()
            ))
        
        return metrics
    
    def predict(self, features: Dict) -> Dict:
        """
        预测入流入渗量
        
        Args:
            features: 特征字典，包含以下键：
                - drainage_area: 排水分区面积
                - pipeline_length: 管线长度
                - dry_weather_flow: 旱天基准流量
                - level_fluctuation: 液位波动幅度
                - avg_flow: 平均流量
                - avg_level: 平均液位
                
        Returns:
            预测结果字典
        """
        if self.model is None:
            raise RuntimeError("Model not trained. Please train the model first.")
        
        # 构建特征向量
        X = np.array([[features.get(col, 0) for col in self.FEATURE_COLUMNS]])
        X_scaled = self.scaler.transform(X)
        
        # 预测
        prediction = self.model.predict(X_scaled)[0]
        
        # 计算置信度（使用预测方差作为不确定性估计）
        if hasattr(self.model, 'estimators_'):
            # 随机森林：计算各树的预测方差
            predictions = np.array([
                tree.predict(X_scaled)[0] 
                for tree in self.model.estimators_
            ])
            std = np.std(predictions)
            confidence = max(0, 1 - std / (abs(prediction) + 1e-6))
        else:
            # XGBoost：使用固定置信度
            confidence = 0.85
        
        # 计算入流入渗指数
        drainage_area = features.get('drainage_area', 10000)
        infiltration_index = prediction / drainage_area * 1000
        
        return {
            'infiltration_volume': float(prediction),
            'infiltration_index': float(infiltration_index),
            'confidence': float(confidence),
            'feature_importance': self.feature_importance
        }
    
    def save_model(self, path: str):
        """保存模型"""
        if self.model is None:
            raise RuntimeError("No model to save")
        
        model_data = {
            'model': self.model,
            'scaler': self.scaler,
            'model_type': self.model_type,
            'feature_importance': self.feature_importance
        }
        joblib.dump(model_data, path)
    
    def load_model(self, path: str):
        """加载模型"""
        model_data = joblib.load(path)
        self.model = model_data['model']
        self.scaler = model_data['scaler']
        self.model_type = model_data['model_type']
        self.feature_importance = model_data.get('feature_importance')
    
    def _generate_mock_data(self, n_samples: int = 1000) -> pd.DataFrame:
        """生成模拟训练数据"""
        np.random.seed(42)
        
        data = {
            'drainage_area': np.random.uniform(5000, 50000, n_samples),
            'pipeline_length': np.random.uniform(1000, 20000, n_samples),
            'dry_weather_flow': np.random.uniform(5, 50, n_samples),
            'level_fluctuation': np.random.uniform(0.1, 2.0, n_samples),
            'avg_flow': np.random.uniform(10, 100, n_samples),
            'avg_level': np.random.uniform(0.5, 3.0, n_samples),
        }
        
        # 构建入流入渗量（考虑多个因素的复杂关系）
        base_infiltration = (
            0.001 * data['drainage_area'] +
            0.0001 * data['pipeline_length'] +
            0.5 * data['dry_weather_flow'] +
            3.0 * data['level_fluctuation'] +
            0.2 * data['avg_flow'] +
            0.5 * data['avg_level']
        )
        
        # 添加非线性交互项
        interaction = (
            0.00001 * data['drainage_area'] * data['pipeline_length'] / 10000 +
            0.1 * data['dry_weather_flow'] * data['level_fluctuation']
        )
        
        # 添加噪声
        noise = np.random.normal(0, 3, n_samples)
        
        data['infiltration_volume'] = base_infiltration + interaction + noise
        data['infiltration_volume'] = np.maximum(data['infiltration_volume'], 0)
        data['infiltration_index'] = data['infiltration_volume'] / data['drainage_area'] * 1000
        
        return pd.DataFrame(data)
