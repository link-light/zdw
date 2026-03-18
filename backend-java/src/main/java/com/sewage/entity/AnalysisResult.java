package com.sewage.entity;

import jakarta.persistence.*;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;
import java.time.LocalDateTime;

/**
 * 入流入渗分析结果实体类
 * 存储机器学习分析的结果
 */
@Entity
@Table(name = "analysis_results")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class AnalysisResult {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(name = "sensor_id", length = 20, nullable = false)
    private String sensorId;
    
    @Column(name = "analysis_time", nullable = false)
    private LocalDateTime analysisTime;
    
    @Column(name = "infiltration_volume", precision = 10, scale = 3)
    private Double infiltrationVolume;  // 入流入渗量 (m³)
    
    @Column(name = "infiltration_index", precision = 10, scale = 3)
    private Double infiltrationIndex;  // 入流入渗指数
    
    @Column(name = "dry_weather_flow", precision = 10, scale = 3)
    private Double dryWeatherFlow;  // 旱天基准流量 (L/s)
    
    @Column(name = "level_fluctuation", precision = 10, scale = 3)
    private Double levelFluctuation;  // 液位波动幅度 (m)
    
    @Column(name = "model_type", length = 20)
    private String modelType;  // 使用的模型：random_forest, xgboost
    
    @Column(name = "confidence", precision = 5, scale = 4)
    private Double confidence;  // 置信度
    
    @Column(name = "created_at")
    private LocalDateTime createdAt;
    
    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
    }
}
