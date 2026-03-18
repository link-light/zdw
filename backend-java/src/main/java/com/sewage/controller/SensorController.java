package com.sewage.controller;

import com.sewage.entity.Sensor;
import com.sewage.service.SensorService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * 传感器控制器
 * 提供传感器相关的REST API
 */
@RestController
@RequestMapping("/api/sensors")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class SensorController {
    
    private final SensorService sensorService;
    
    /**
     * 获取所有传感器
     */
    @GetMapping
    public ResponseEntity<List<Sensor>> getAllSensors() {
        return ResponseEntity.ok(sensorService.getAllSensors());
    }
    
    /**
     * 根据ID获取传感器
     */
    @GetMapping("/{sensorId}")
    public ResponseEntity<?> getSensorById(@PathVariable String sensorId) {
        return sensorService.getSensorById(sensorId)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }
    
    /**
     * 获取所有在线传感器
     */
    @GetMapping("/active")
    public ResponseEntity<List<Sensor>> getActiveSensors() {
        return ResponseEntity.ok(sensorService.getActiveSensors());
    }
    
    /**
     * 创建传感器
     */
    @PostMapping
    public ResponseEntity<Sensor> createSensor(@RequestBody Sensor sensor) {
        return ResponseEntity.ok(sensorService.saveSensor(sensor));
    }
    
    /**
     * 批量创建传感器
     */
    @PostMapping("/batch")
    public ResponseEntity<List<Sensor>> createSensors(@RequestBody List<Sensor> sensors) {
        return ResponseEntity.ok(sensorService.saveAllSensors(sensors));
    }
    
    /**
     * 更新传感器
     */
    @PutMapping("/{sensorId}")
    public ResponseEntity<Sensor> updateSensor(@PathVariable String sensorId, @RequestBody Sensor sensor) {
        sensor.setSensorId(sensorId);
        return ResponseEntity.ok(sensorService.saveSensor(sensor));
    }
    
    /**
     * 删除传感器
     */
    @DeleteMapping("/{sensorId}")
    public ResponseEntity<?> deleteSensor(@PathVariable String sensorId) {
        sensorService.deleteSensor(sensorId);
        Map<String, String> response = new HashMap<>();
        response.put("message", "Sensor deleted successfully");
        return ResponseEntity.ok(response);
    }
    
    /**
     * 搜索传感器
     */
    @GetMapping("/search")
    public ResponseEntity<List<Sensor>> searchSensors(@RequestParam String keyword) {
        return ResponseEntity.ok(sensorService.searchSensors(keyword));
    }
}
