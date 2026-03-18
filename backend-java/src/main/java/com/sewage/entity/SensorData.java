package com.sewage.entity;

import jakarta.persistence.*;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;
import java.time.LocalDateTime;

/**
 * 传感器数据实体类
 * 存储液位、流量等时序数据
 */
@Entity
@Table(name = "sensor_data", indexes = {
    @Index(name = "idx_sensor_time", columnList = "sensor_id, timestamp"),
    @Index(name = "idx_timestamp", columnList = "timestamp")
})
@Data
@NoArgsConstructor
@AllArgsConstructor
public class SensorData {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(name = "sensor_id", length = 20, nullable = false)
    private String sensorId;
    
    @Column(name = "timestamp", nullable = false)
    private LocalDateTime timestamp;
    
    @Column(name = "level", precision = 10, scale = 3)
    private Double level;  // 液位 (m)
    
    @Column(name = "flow", precision = 10, scale = 3)
    private Double flow;  // 流量 (L/s)
    
    @Column(name = "rainfall", precision = 10, scale = 2)
    private Double rainfall;  // 降雨量 (mm)
    
    @Column(name = "temperature", precision = 5, scale = 2)
    private Double temperature;  // 温度 (℃)
    
    @Column(name = "is_processed")
    private Boolean isProcessed = false;  // 是否已预处理
    
    @Column(name = "created_at")
    private LocalDateTime createdAt;
    
    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
    }
}
