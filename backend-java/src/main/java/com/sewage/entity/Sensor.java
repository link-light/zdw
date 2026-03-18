package com.sewage.entity;

import jakarta.persistence.*;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;
import java.time.LocalDateTime;

/**
 * 传感器实体类
 * 存储传感器的基本属性信息
 */
@Entity
@Table(name = "sensors")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class Sensor {
    
    @Id
    @Column(name = "sensor_id", length = 20)
    private String sensorId;
    
    @Column(name = "sensor_name", length = 100, nullable = false)
    private String sensorName;
    
    @Column(name = "latitude", nullable = false)
    private Double latitude;
    
    @Column(name = "longitude", nullable = false)
    private Double longitude;
    
    @Column(name = "install_location", length = 200)
    private String installLocation;
    
    @Column(name = "monitoring_range", length = 100)
    private String monitoringRange;
    
    @Column(name = "drainage_area", nullable = false)
    private Double drainageArea;  // 排水分区面积 (m²)
    
    @Column(name = "pipeline_length", nullable = false)
    private Double pipelineLength;  // 管线长度 (m)
    
    @Column(name = "sensor_type", length = 20)
    private String sensorType;  // 传感器类型：level, flow, level_flow
    
    @Column(name = "status", length = 10)
    private String status;  // 状态：normal, warning, offline
    
    @Column(name = "created_at")
    private LocalDateTime createdAt;
    
    @Column(name = "updated_at")
    private LocalDateTime updatedAt;
    
    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
        updatedAt = LocalDateTime.now();
    }
    
    @PreUpdate
    protected void onUpdate() {
        updatedAt = LocalDateTime.now();
    }
}
