package com.sewage.repository;

import com.sewage.entity.Sensor;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

/**
 * 传感器数据访问层
 */
@Repository
public interface SensorRepository extends JpaRepository<Sensor, String> {
    
    /**
     * 根据状态查询传感器
     */
    List<Sensor> findByStatus(String status);
    
    /**
     * 根据传感器类型查询
     */
    List<Sensor> findBySensorType(String sensorType);
    
    /**
     * 查询所有在线的传感器
     */
    @Query("SELECT s FROM Sensor s WHERE s.status != 'offline'")
    List<Sensor> findAllActive();
    
    /**
     * 根据名称模糊查询
     */
    List<Sensor> findBySensorNameContaining(String keyword);
}
