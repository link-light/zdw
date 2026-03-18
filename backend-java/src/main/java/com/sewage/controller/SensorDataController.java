package com.sewage.controller;

import com.sewage.entity.SensorData;
import com.sewage.service.SensorDataService;
import com.sewage.service.SensorDataService.DataFeatures;
import lombok.RequiredArgsConstructor;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * 传感器数据控制器
 * 提供数据查询和预处理API
 */
@RestController
@RequestMapping("/api/data")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class SensorDataController {
    
    private final SensorDataService dataService;
    
    /**
     * 获取时序数据
     */
    @GetMapping("/timeseries/{sensorId}")
    public ResponseEntity<?> getTimeSeriesData(
            @PathVariable String sensorId,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME) LocalDateTime start,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME) LocalDateTime end) {
        
        List<SensorData> data = dataService.getTimeSeriesData(sensorId, start, end);
        
        Map<String, Object> response = new HashMap<>();
        response.put("sensorId", sensorId);
        response.put("start", start);
        response.put("end", end);
        response.put("count", data.size());
        response.put("data", data);
        
        return ResponseEntity.ok(response);
    }
    
    /**
     * 获取最新数据
     */
    @GetMapping("/latest/{sensorId}")
    public ResponseEntity<?> getLatestData(@PathVariable String sensorId) {
        SensorData data = dataService.getLatestData(sensorId);
        if (data == null) {
            return ResponseEntity.notFound().build();
        }
        return ResponseEntity.ok(data);
    }
    
    /**
     * 获取最近N条数据
     */
    @GetMapping("/recent/{sensorId}")
    public ResponseEntity<?> getRecentData(
            @PathVariable String sensorId,
            @RequestParam(defaultValue = "100") int limit) {
        
        List<SensorData> data = dataService.getRecentData(sensorId, limit);
        
        Map<String, Object> response = new HashMap<>();
        response.put("sensorId", sensorId);
        response.put("limit", limit);
        response.put("data", data);
        
        return ResponseEntity.ok(response);
    }
    
    /**
     * 提取数据特征
     */
    @GetMapping("/features/{sensorId}")
    public ResponseEntity<?> extractFeatures(
            @PathVariable String sensorId,
            @RequestParam(defaultValue = "24") int windowSize) {
        
        LocalDateTime end = LocalDateTime.now();
        LocalDateTime start = end.minusHours(windowSize);
        
        List<SensorData> data = dataService.getTimeSeriesData(sensorId, start, end);
        DataFeatures features = dataService.extractFeatures(data, windowSize);
        
        if (features == null) {
            return ResponseEntity.notFound().build();
        }
        
        Map<String, Object> response = new HashMap<>();
        response.put("sensorId", sensorId);
        response.put("windowSize", windowSize);
        response.put("dryWeatherFlow", features.dryWeatherFlow());
        response.put("levelFluctuation", features.levelFluctuation());
        response.put("avgFlow", features.avgFlow());
        response.put("avgLevel", features.avgLevel());
        
        return ResponseEntity.ok(response);
    }
    
    /**
     * 批量保存数据
     */
    @PostMapping("/batch")
    public ResponseEntity<?> saveBatchData(@RequestBody List<SensorData> dataList) {
        List<SensorData> saved = dataService.saveAllData(dataList);
        
        Map<String, Object> response = new HashMap<>();
        response.put("savedCount", saved.size());
        response.put("message", "Data saved successfully");
        
        return ResponseEntity.ok(response);
    }
}
