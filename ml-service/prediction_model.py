"""
入流入渗预测模型
基于LSTM的时间序列预测
"""

import numpy as np
import pandas as pd
import tensorflow as tf
from tensorflow.keras.models import Sequential, load_model
from tensorflow.keras.layers import LSTM, Dense, Dropout, Input, Attention, Concatenate
from tensorflow.keras.callbacks import EarlyStopping, ModelCheckpoint
from tensorflow.keras.optimizers import Adam
from typing import Dict, List, Tuple, Optional
from sklearn.preprocessing import MinMaxScaler


class InfiltrationPredictor:
    """
    入流入渗预测器
    
    使用LSTM模型预测未来入流入渗量
    输入特征：历史液位、流量、降雨量时序数据
    输出：未来12-24小时的入流入渗量预测
    """
    
    SEQUENCE_LENGTH = 72  # 使用过去72个时间步（假设1小时间隔，即3天）
    FEATURES = ['level', 'flow', 'rainfall']
    
    def __init__(self):
        self.model = None
        self.scalers = {col: MinMaxScaler() for col in self.FEATURES}
        self.target_scaler = MinMaxScaler()
    
    def _create_sequences(self, data: np.ndarray, target: np.ndarray, 
                         seq_length: int) -> Tuple[np.ndarray, np.ndarray]:
        """
        创建时间序列样本
        
        Args:
            data: 特征数据 (n_samples, n_features)
            target: 目标数据 (n_samples,)
            seq_length: 序列长度
            
        Returns:
            X, y: 训练样本
        """
        X, y = [], []
        for i in range(len(data) - seq_length):
            X.append(data[i:(i + seq_length)])
            y.append(target[i + seq_length])
        return np.array(X), np.array(y)
    
    def _prepare_data(self, df: pd.DataFrame, target_col: str = 'flow') -> Tuple[np.ndarray, np.ndarray]:
        """
        准备训练数据
        
        Args:
            df: 包含时序数据的DataFrame
            target_col: 目标列名
            
        Returns:
            处理后的特征和目标数据
        """
        # 数据标准化
        scaled_data = []
        for col in self.FEATURES:
            if col in df.columns:
                col_data = df[col].fillna(0).values.reshape(-1, 1)
                scaled_col = self.scalers[col].fit_transform(col_data)
                scaled_data.append(scaled_col)
        
        scaled_data = np.hstack(scaled_data)
        
        # 准备目标值（入流入渗量，这里用流量变化来近似）
        target = df[target_col].fillna(0).values.reshape(-1, 1)
        target_scaled = self.target_scaler.fit_transform(target).flatten()
        
        return scaled_data, target_scaled
    
    def build_model(self, input_shape: Tuple[int, int]) -> tf.keras.Model:
        """
        构建LSTM模型
        
        Args:
            input_shape: 输入形状 (sequence_length, n_features)
            
        Returns:
            Keras模型
        """
        model = Sequential([
            Input(shape=input_shape),
            
            # 第一层LSTM
            LSTM(64, return_sequences=True),
            Dropout(0.2),
            
            # 第二层LSTM
            LSTM(32, return_sequences=False),
            Dropout(0.2),
            
            # 全连接层
            Dense(16, activation='relu'),
            Dropout(0.2),
            
            # 输出层
            Dense(1)
        ])
        
        model.compile(
            optimizer=Adam(learning_rate=0.001),
            loss='mse',
            metrics=['mae']
        )
        
        return model
    
    def train_model(self, df: pd.DataFrame, 
                   epochs: int = 50,
                   batch_size: int = 32,
                   validation_split: float = 0.2) -> Dict:
        """
        训练预测模型
        
        Args:
            df: 训练数据DataFrame
            epochs: 训练轮数
            batch_size: 批次大小
            validation_split: 验证集比例
            
        Returns:
            训练历史
        """
        # 准备数据
        scaled_data, target_scaled = self._prepare_data(df)
        
        # 创建序列
        X, y = self._create_sequences(scaled_data, target_scaled, self.SEQUENCE_LENGTH)
        
        # 划分训练集和验证集
        split_idx = int(len(X) * (1 - validation_split))
        X_train, X_val = X[:split_idx], X[split_idx:]
        y_train, y_val = y[:split_idx], y[split_idx:]
        
        # 构建模型
        self.model = self.build_model((self.SEQUENCE_LENGTH, len(self.FEATURES)))
        
        # 回调函数
        early_stopping = EarlyStopping(
            monitor='val_loss',
            patience=10,
            restore_best_weights=True
        )
        
        # 训练
        history = self.model.fit(
            X_train, y_train,
            validation_data=(X_val, y_val),
            epochs=epochs,
            batch_size=batch_size,
            callbacks=[early_stopping],
            verbose=1
        )
        
        return {
            'loss': history.history['loss'],
            'val_loss': history.history['val_loss'],
            'mae': history.history['mae'],
            'val_mae': history.history['val_mae']
        }
    
    def predict(self, df: pd.DataFrame, rainfall: float, 
               duration: int, horizon: int = 24) -> Dict:
        """
        预测未来入流入渗量
        
        Args:
            df: 历史时序数据
            rainfall: 预测降雨量(mm)
            duration: 降雨持续时间(小时)
            horizon: 预测时间范围(小时)
            
        Returns:
            预测结果
        """
        if self.model is None:
            raise RuntimeError("Model not trained. Please train the model first.")
        
        # 准备输入数据
        scaled_data, _ = self._prepare_data(df)
        
        # 取最近SEQUENCE_LENGTH个时间步
        if len(scaled_data) < self.SEQUENCE_LENGTH:
            # 数据不足，填充
            padding = np.zeros((self.SEQUENCE_LENGTH - len(scaled_data), len(self.FEATURES)))
            input_data = np.vstack([padding, scaled_data])
        else:
            input_data = scaled_data[-self.SEQUENCE_LENGTH:]
        
        # 添加降雨特征到输入
        rainfall_feature = np.full((horizon, 1), rainfall / 100.0)  # 归一化降雨
        
        # 多步预测
        predictions = []
        current_sequence = input_data.copy()
        
        for i in range(horizon):
            # 预测下一步
            pred_input = current_sequence.reshape(1, self.SEQUENCE_LENGTH, len(self.FEATURES))
            pred_scaled = self.model.predict(pred_input, verbose=0)[0][0]
            predictions.append(pred_scaled)
            
            # 更新序列（滑动窗口）
            # 构建下一个时间步的特征
            next_step = current_sequence[-1].copy()
            next_step[2] = rainfall_feature[i][0] if i < duration else 0  # 降雨特征
            
            current_sequence = np.vstack([current_sequence[1:], next_step])
        
        # 反标准化预测值
        predictions = np.array(predictions).reshape(-1, 1)
        predictions_inv = self.target_scaler.inverse_transform(predictions).flatten()
        
        # 根据降雨量调整预测（简单的经验公式）
        rain_factor = 1 + (rainfall * duration / 100) * 0.3
        predictions_inv = predictions_inv * rain_factor
        
        # 计算置信区间
        std = np.std(predictions_inv)
        confidence_lower = predictions_inv - 1.96 * std
        confidence_upper = predictions_inv + 1.96 * std
        
        # 取平均作为最终预测值
        final_prediction = np.mean(predictions_inv)
        
        return {
            'prediction': float(final_prediction),
            'predictions': predictions_inv.tolist(),
            'confidence_interval': (
                float(np.mean(confidence_lower)),
                float(np.mean(confidence_upper))
            ),
            'rainfall_factor': float(rain_factor)
        }
    
    def save_model(self, path: str):
        """保存模型"""
        if self.model is None:
            raise RuntimeError("No model to save")
        
        self.model.save(path)
        
        # 保存标准化器
        import joblib
        scaler_path = path.replace('.h5', '_scalers.pkl')
        joblib.dump({
            'scal': self.scalers,
            'target_scaler': self.target_scaler
        }, scaler_path)
    
    def load_model(self, path: str):
        """加载模型"""
        self.model = load_model(path)
        
        # 加载标准化器
        import joblib
        scaler_path = path.replace('.h5', '_scalers.pkl')
        if os.path.exists(scaler_path):
            scaler_data = joblib.load(scaler_path)
            self.scalers = scaler_data['scal']
            self.target_scaler = scaler_data['target_scaler']


import os
