package com.sewage.entity;

import jakarta.persistence.*;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;
import java.time.LocalDateTime;

/**
 * 预测结果实体类
 * 存储LSTM模型的预测结果
 */
@Entity
@Table(name = "prediction_results")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class PredictionResult {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(name = "sensor_id", length = 20, nullable = false)
    private String sensorId;
    
    @Column(name = "prediction_time", nullable = false)
    private LocalDateTime predictionTime;  // 预测时间
    
    @Column(name = "target_time", nullable = false)
    private LocalDateTime targetTime;  // 预测目标时间点
    
    @Column(name = "predicted_infiltration", precision = 10, scale = 3)
    private Double predictedInfiltration;  // 预测入流入渗量 (m³)
    
    @Column(name = "rainfall_input", precision = 10, scale = 2)
    private Double rainfallInput;  // 输入降雨量 (mm)
    
    @Column(name = "rainfall_duration")
    private Integer rainfallDuration;  // 降雨时长 (小时)
    
    @Column(name = "prediction_horizon")
    private Integer predictionHorizon;  // 预测步长 (小时)
    
    @Column(name = "model_version", length = 20)
    private String modelVersion;  // 模型版本
    
    @Column(name = "confidence_lower", precision = 10, scale = 3)
    private Double confidenceLower;  // 置信区间下限
    
    @Column(name = "confidence_upper", precision = 10, scale = 3)
    private Double confidenceUpper;  // 置信区间上限
    
    @Column(name = "created_at")
    private LocalDateTime createdAt;
    
    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
    }
}
