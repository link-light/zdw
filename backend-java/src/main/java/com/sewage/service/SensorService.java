package com.sewage.service;

import com.sewage.entity.Sensor;
import com.sewage.repository.SensorRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;

/**
 * 传感器服务层
 */
@Service
@RequiredArgsConstructor
public class SensorService {
    
    private final SensorRepository sensorRepository;
    
    /**
     * 获取所有传感器
     */
    @Cacheable(value = "sensors", key = "'all'")
    public List<Sensor> getAllSensors() {
        return sensorRepository.findAll();
    }
    
    /**
     * 根据ID获取传感器
     */
    @Cacheable(value = "sensors", key = "#sensorId")
    public Optional<Sensor> getSensorById(String sensorId) {
        return sensorRepository.findById(sensorId);
    }
    
    /**
     * 获取所有在线传感器
     */
    public List<Sensor> getActiveSensors() {
        return sensorRepository.findAllActive();
    }
    
    /**
     * 保存传感器
     */
    @Transactional
    public Sensor saveSensor(Sensor sensor) {
        return sensorRepository.save(sensor);
    }
    
    /**
     * 批量保存传感器
     */
    @Transactional
    public List<Sensor> saveAllSensors(List<Sensor> sensors) {
        return sensorRepository.saveAll(sensors);
    }
    
    /**
     * 删除传感器
     */
    @Transactional
    public void deleteSensor(String sensorId) {
        sensorRepository.deleteById(sensorId);
    }
    
    /**
     * 搜索传感器
     */
    public List<Sensor> searchSensors(String keyword) {
        return sensorRepository.findBySensorNameContaining(keyword);
    }
}
