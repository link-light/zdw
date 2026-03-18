package com.sewage.service;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.sewage.entity.AnalysisResult;
import com.sewage.entity.PredictionResult;
import com.sewage.entity.Sensor;
import com.sewage.entity.SensorData;
import com.sewage.repository.AnalysisResultRepository;
import com.sewage.repository.PredictionResultRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.client.RestTemplate;

import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * 机器学习服务层
 * 调用Python ML服务进行分析和预测
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class MLService {
    
    @Value("${ml.service.url:http://localhost:5001}")
    private String mlServiceUrl;
    
    private final RestTemplate restTemplate = new RestTemplate();
    private final ObjectMapper objectMapper = new ObjectMapper();
    
    private final AnalysisResultRepository analysisRepository;
    private final PredictionResultRepository predictionRepository;
    private final SensorDataService dataService;
    
    /**
     * 入流入渗分析（随机森林/XGBoost）
     */
    @Transactional
    public AnalysisResult analyzeInfiltration(String sensorId, String modelType) {
        try {
            // 获取最近7天的数据
            LocalDateTime end = LocalDateTime.now();
            LocalDateTime start = end.minusDays(7);
            List<SensorData> data = dataService.getTimeSeriesData(sensorId, start, end);
            
            if (data.isEmpty()) {
                log.warn("No data available for sensor: {}", sensorId);
                return null;
            }
            
            // 提取特征
            SensorDataService.DataFeatures features = dataService.extractFeatures(data, 24);
            
            // 构建请求
            Map<String, Object> request = new HashMap<>();
            request.put("sensor_id", sensorId);
            request.put("model_type", modelType);  // "random_forest" 或 "xgboost"
            request.put("drainage_area", data.get(0).getSensor() != null ? 
                    data.get(0).getSensor().getDrainageArea() : 10000);
            request.put("pipeline_length", data.get(0).getSensor() != null ? 
                    data.get(0).getSensor().getPipelineLength() : 5000);
            request.put("dry_weather_flow", features.dryWeatherFlow());
            request.put("level_fluctuation", features.levelFluctuation());
            request.put("avg_flow", features.avgFlow());
            request.put("avg_level", features.avgLevel());
            
            // 调用ML服务
            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_JSON);
            HttpEntity<Map<String, Object>> entity = new HttpEntity<>(request, headers);
            
            ResponseEntity<String> response = restTemplate.postForEntity(
                    mlServiceUrl + "/api/ml/analyze", entity, String.class);
            
            if (response.getStatusCode() == HttpStatus.OK) {
                JsonNode result = objectMapper.readTree(response.getBody());
                
                AnalysisResult analysis = new AnalysisResult();
                analysis.setSensorId(sensorId);
                analysis.setAnalysisTime(LocalDateTime.now());
                analysis.setInfiltrationVolume(result.get("infiltration_volume").asDouble());
                analysis.setInfiltrationIndex(result.get("infiltration_index").asDouble());
                analysis.setDryWeatherFlow(features.dryWeatherFlow());
                analysis.setLevelFluctuation(features.levelFluctuation());
                analysis.setModelType(modelType);
                analysis.setConfidence(result.get("confidence").asDouble());
                
                return analysisRepository.save(analysis);
            }
        } catch (Exception e) {
            log.error("ML analysis failed for sensor: {}", sensorId, e);
        }
        return null;
    }
    
    /**
     * 入流入渗预测（LSTM）
     * 预测未来12-24小时的入渗量
     */
    @Transactional
    public PredictionResult predictInfiltration(String sensorId, double rainfall, int duration) {
        try {
            // 获取最近3天的历史数据
            LocalDateTime end = LocalDateTime.now();
            LocalDateTime start = end.minusDays(3);
            List<SensorData> data = dataService.getTimeSeriesData(sensorId, start, end);
            
            // 构建请求
            Map<String, Object> request = new HashMap<>();
            request.put("sensor_id", sensorId);
            request.put("rainfall", rainfall);
            request.put("duration", duration);
            request.put("prediction_horizon", 24);  // 预测24小时
            
            // 构建时序特征
            List<Map<String, Double>> timeSeries = data.stream()
                    .map(d -> {
                        Map<String, Double> m = new HashMap<>();
                        m.put("level", d.getLevel());
                        m.put("flow", d.getFlow());
                        m.put("rainfall", d.getRainfall());
                        return m;
                    })
                    .toList();
            request.put("time_series", timeSeries);
            
            // 调用ML服务
            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_JSON);
            HttpEntity<Map<String, Object>> entity = new HttpEntity<>(request, headers);
            
            ResponseEntity<String> response = restTemplate.postForEntity(
                    mlServiceUrl + "/api/ml/predict", entity, String.class);
            
            if (response.getStatusCode() == HttpStatus.OK) {
                JsonNode result = objectMapper.readTree(response.getBody());
                
                PredictionResult prediction = new PredictionResult();
                prediction.setSensorId(sensorId);
                prediction.setPredictionTime(LocalDateTime.now());
                prediction.setTargetTime(LocalDateTime.now().plusHours(24));
                prediction.setPredictedInfiltration(result.get("predicted_infiltration").asDouble());
                prediction.setRainfallInput(rainfall);
                prediction.setRainfallDuration(duration);
                prediction.setPredictionHorizon(24);
                prediction.setModelVersion("lstm_v1");
                prediction.setConfidenceLower(result.get("confidence_lower").asDouble());
                prediction.setConfidenceUpper(result.get("confidence_upper").asDouble());
                
                return predictionRepository.save(prediction);
            }
        } catch (Exception e) {
            log.error("ML prediction failed for sensor: {}", sensorId, e);
        }
        return null;
    }
    
    /**
     * 获取传感器的最新分析结果
     */
    public AnalysisResult getLatestAnalysis(String sensorId) {
        return analysisRepository.findLatestBySensorId(sensorId).orElse(null);
    }
    
    /**
     * 获取传感器的最新预测结果
     */
    public List<PredictionResult> getLatestPredictions(String sensorId, int limit) {
        return predictionRepository.findLatestBySensorId(sensorId, limit);
    }
    
    /**
     * 批量分析多个传感器
     */
    @Transactional
    public void batchAnalyze(List<String> sensorIds, String modelType) {
        sensorIds.parallelStream().forEach(id -> {
            try {
                analyzeInfiltration(id, modelType);
            } catch (Exception e) {
                log.error("Batch analysis failed for sensor: {}", id, e);
            }
        });
    }
    
    /**
     * 检查ML服务健康状态
     */
    public boolean checkMLServiceHealth() {
        try {
            ResponseEntity<String> response = restTemplate.getForEntity(
                    mlServiceUrl + "/api/ml/health", String.class);
            return response.getStatusCode() == HttpStatus.OK;
        } catch (Exception e) {
            log.warn("ML service is not available");
            return false;
        }
    }
}
