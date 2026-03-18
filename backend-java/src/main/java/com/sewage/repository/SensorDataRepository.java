package com.sewage.repository;

import com.sewage.entity.SensorData;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;

/**
 * 传感器数据访问层
 */
@Repository
public interface SensorDataRepository extends JpaRepository<SensorData, Long> {
    
    /**
     * 查询指定传感器在时间段内的数据
     */
    List<SensorData> findBySensorIdAndTimestampBetweenOrderByTimestampAsc(
            String sensorId, LocalDateTime start, LocalDateTime end);
    
    /**
     * 查询指定传感器的最新数据
     */
    @Query("SELECT sd FROM SensorData sd WHERE sd.sensorId = :sensorId ORDER BY sd.timestamp DESC LIMIT 1")
    SensorData findLatestBySensorId(@Param("sensorId") String sensorId);
    
    /**
     * 查询指定传感器的最新N条数据
     */
    @Query("SELECT sd FROM SensorData sd WHERE sd.sensorId = :sensorId ORDER BY sd.timestamp DESC LIMIT :limit")
    List<SensorData> findRecentBySensorId(@Param("sensorId") String sensorId, @Param("limit") int limit);
    
    /**
     * 查询所有传感器最新数据
     */
    @Query(value = "SELECT * FROM sensor_data sd1 " +
            "WHERE sd1.timestamp = (SELECT MAX(sd2.timestamp) FROM sensor_data sd2 WHERE sd2.sensor_id = sd1.sensor_id)",
            nativeQuery = true)
    List<SensorData> findAllLatestData();
    
    /**
     * 查询未处理的数据
     */
    List<SensorData> findByIsProcessedFalse();
}
