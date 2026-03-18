package com.sewage.controller;

import com.sewage.entity.AnalysisResult;
import com.sewage.entity.PredictionResult;
import com.sewage.service.MLService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * 机器学习控制器
 * 提供分析和预测的REST API
 */
@RestController
@RequestMapping("/api/ml")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class MLController {
    
    private final MLService mlService;
    
    /**
     * 入流入渗分析
     */
    @PostMapping("/analyze/{sensorId}")
    public ResponseEntity<?> analyzeInfiltration(
            @PathVariable String sensorId,
            @RequestParam(defaultValue = "random_forest") String modelType) {
        
        AnalysisResult result = mlService.analyzeInfiltration(sensorId, modelType);
        
        if (result == null) {
            Map<String, String> error = new HashMap<>();
            error.put("error", "Analysis failed");
            error.put("message", "ML service may be unavailable or insufficient data");
            return ResponseEntity.status(503).body(error);
        }
        
        return ResponseEntity.ok(result);
    }
    
    /**
     * 入流入渗预测（降雨场景）
     */
    @PostMapping("/predict/{sensorId}")
    public ResponseEntity<?> predictInfiltration(
            @PathVariable String sensorId,
            @RequestBody Map<String, Object> request) {
        
        double rainfall = Double.parseDouble(request.getOrDefault("rainfall", 0).toString());
        int duration = Integer.parseInt(request.getOrDefault("duration", 1).toString());
        
        PredictionResult result = mlService.predictInfiltration(sensorId, rainfall, duration);
        
        if (result == null) {
            Map<String, String> error = new HashMap<>();
            error.put("error", "Prediction failed");
            error.put("message", "ML service may be unavailable or insufficient data");
            return ResponseEntity.status(503).body(error);
        }
        
        return ResponseEntity.ok(result);
    }
    
    /**
     * 获取最新分析结果
     */
    @GetMapping("/analysis/{sensorId}/latest")
    public ResponseEntity<?> getLatestAnalysis(@PathVariable String sensorId) {
        AnalysisResult result = mlService.getLatestAnalysis(sensorId);
        if (result == null) {
            return ResponseEntity.notFound().build();
        }
        return ResponseEntity.ok(result);
    }
    
    /**
     * 获取最新预测结果
     */
    @GetMapping("/prediction/{sensorId}/latest")
    public ResponseEntity<?> getLatestPredictions(
            @PathVariable String sensorId,
            @RequestParam(defaultValue = "10") int limit) {
        
        List<PredictionResult> results = mlService.getLatestPredictions(sensorId, limit);
        return ResponseEntity.ok(results);
    }
    
    /**
     * 批量分析
     */
    @PostMapping("/analyze/batch")
    public ResponseEntity<?> batchAnalyze(
            @RequestBody List<String> sensorIds,
            @RequestParam(defaultValue = "random_forest") String modelType) {
        
        mlService.batchAnalyze(sensorIds, modelType);
        
        Map<String, Object> response = new HashMap<>();
        response.put("message", "Batch analysis started");
        response.put("sensorCount", sensorIds.size());
        response.put("modelType", modelType);
        
        return ResponseEntity.accepted().body(response);
    }
    
    /**
     * 检查ML服务健康状态
     */
    @GetMapping("/health")
    public ResponseEntity<?> checkHealth() {
        boolean healthy = mlService.checkMLServiceHealth();
        
        Map<String, Object> response = new HashMap<>();
        response.put("status", healthy ? "healthy" : "unhealthy");
        response.put("mlServiceAvailable", healthy);
        
        return healthy ? ResponseEntity.ok(response) : ResponseEntity.status(503).body(response);
    }
}
