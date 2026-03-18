package com.sewage.service;

import com.sewage.entity.SensorData;
import com.sewage.repository.SensorDataRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Duration;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

/**
 * 传感器数据服务层
 * 包含数据获取与预处理逻辑
 */
@Service
@RequiredArgsConstructor
public class SensorDataService {
    
    private final SensorDataRepository dataRepository;
    private final RedisTemplate<String, Object> redisTemplate;
    
    private static final String CACHE_PREFIX = "sensor:data:";
    private static final Duration CACHE_TTL = Duration.ofMinutes(5);
    
    /**
     * 获取指定时间范围的传感器数据
     */
    public List<SensorData> getTimeSeriesData(String sensorId, LocalDateTime start, LocalDateTime end) {
        String cacheKey = CACHE_PREFIX + sensorId + ":" + start + ":" + end;
        
        @SuppressWarnings("unchecked")
        List<SensorData> cached = (List<SensorData>) redisTemplate.opsForValue().get(cacheKey);
        if (cached != null) {
            return cached;
        }
        
        List<SensorData> data = dataRepository.findBySensorIdAndTimestampBetweenOrderByTimestampAsc(
                sensorId, start, end);
        
        // 预处理数据
        data = preprocessData(data);
        
        redisTemplate.opsForValue().set(cacheKey, data, CACHE_TTL);
        return data;
    }
    
    /**
     * 获取传感器最新数据
     */
    public SensorData getLatestData(String sensorId) {
        return dataRepository.findLatestBySensorId(sensorId);
    }
    
    /**
     * 获取传感器最近N条数据
     */
    public List<SensorData> getRecentData(String sensorId, int limit) {
        return dataRepository.findRecentBySensorId(sensorId, limit);
    }
    
    /**
     * 保存传感器数据
     */
    @Transactional
    public SensorData saveData(SensorData data) {
        return dataRepository.save(data);
    }
    
    /**
     * 批量保存传感器数据
     */
    @Transactional
    public List<SensorData> saveAllData(List<SensorData> dataList) {
        return dataRepository.saveAll(dataList);
    }
    
    /**
     * 数据预处理：线性插值填补缺失值、3σ原则剔除异常值
     */
    public List<SensorData> preprocessData(List<SensorData> rawData) {
        if (rawData == null || rawData.size() < 2) {
            return rawData;
        }
        
        List<SensorData> processedData = new ArrayList<>();
        
        // 计算统计量
        double levelMean = rawData.stream()
                .filter(d -> d.getLevel() != null)
                .mapToDouble(SensorData::getLevel)
                .average()
                .orElse(0.0);
        
        double levelStd = calculateStd(rawData.stream()
                .filter(d -> d.getLevel() != null)
                .mapToDouble(SensorData::getLevel)
                .toArray());
        
        double flowMean = rawData.stream()
                .filter(d -> d.getFlow() != null)
                .mapToDouble(SensorData::getFlow)
                .average()
                .orElse(0.0);
        
        double flowStd = calculateStd(rawData.stream()
                .filter(d -> d.getFlow() != null)
                .mapToDouble(SensorData::getFlow)
                .toArray());
        
        // 3σ原则剔除异常值
        double levelLower = levelMean - 3 * levelStd;
        double levelUpper = levelMean + 3 * levelStd;
        double flowLower = flowMean - 3 * flowStd;
        double flowUpper = flowMean + 3 * flowStd;
        
        for (SensorData data : rawData) {
            if (data.getLevel() != null) {
                if (data.getLevel() < levelLower || data.getLevel() > levelUpper) {
                    data.setLevel(null);  // 标记为异常值，后续插值处理
                }
            }
            if (data.getFlow() != null) {
                if (data.getFlow() < flowLower || data.getFlow() > flowUpper) {
                    data.setFlow(null);
                }
            }
            processedData.add(data);
        }
        
        // 线性插值填补缺失值
        processedData = interpolateMissingValues(processedData);
        
        return processedData;
    }
    
    /**
     * 计算标准差
     */
    private double calculateStd(double[] values) {
        if (values.length == 0) return 0.0;
        double mean = 0.0;
        for (double v : values) mean += v;
        mean /= values.length;
        
        double variance = 0.0;
        for (double v : values) variance += Math.pow(v - mean, 2);
        variance /= values.length;
        
        return Math.sqrt(variance);
    }
    
    /**
     * 线性插值填补缺失值
     */
    private List<SensorData> interpolateMissingValues(List<SensorData> data) {
        // 液位插值
        interpolateColumn(data, "level");
        // 流量插值
        interpolateColumn(data, "flow");
        return data;
    }
    
    private void interpolateColumn(List<SensorData> data, String column) {
        int n = data.size();
        for (int i = 0; i < n; i++) {
            Double value = column.equals("level") ? data.get(i).getLevel() : data.get(i).getFlow();
            if (value == null) {
                // 查找前一个有效值
                int prevIdx = -1;
                for (int j = i - 1; j >= 0; j--) {
                    Double prev = column.equals("level") ? data.get(j).getLevel() : data.get(j).getFlow();
                    if (prev != null) {
                        prevIdx = j;
                        break;
                    }
                }
                // 查找后一个有效值
                int nextIdx = -1;
                for (int j = i + 1; j < n; j++) {
                    Double next = column.equals("level") ? data.get(j).getLevel() : data.get(j).getFlow();
                    if (next != null) {
                        nextIdx = j;
                        break;
                    }
                }
                
                Double interpolated = null;
                if (prevIdx != -1 && nextIdx != -1) {
                    Double prevVal = column.equals("level") ? data.get(prevIdx).getLevel() : data.get(prevIdx).getFlow();
                    Double nextVal = column.equals("level") ? data.get(nextIdx).getLevel() : data.get(nextIdx).getFlow();
                    double ratio = (double)(i - prevIdx) / (nextIdx - prevIdx);
                    interpolated = prevVal + ratio * (nextVal - prevVal);
                } else if (prevIdx != -1) {
                    interpolated = column.equals("level") ? data.get(prevIdx).getLevel() : data.get(prevIdx).getFlow();
                } else if (nextIdx != -1) {
                    interpolated = column.equals("level") ? data.get(nextIdx).getLevel() : data.get(nextIdx).getFlow();
                }
                
                if (interpolated != null) {
                    if (column.equals("level")) {
                        data.get(i).setLevel(interpolated);
                    } else {
                        data.get(i).setFlow(interpolated);
                    }
                }
            }
        }
    }
    
    /**
     * 提取特征：旱天基准流量、液位波动幅度（滑动窗口统计）
     */
    public DataFeatures extractFeatures(List<SensorData> data, int windowSize) {
        if (data == null || data.isEmpty()) {
            return null;
        }
        
        // 旱天基准流量：取最小流量作为基准
        double dryWeatherFlow = data.stream()
                .filter(d -> d.getFlow() != null)
                .mapToDouble(SensorData::getFlow)
                .min()
                .orElse(0.0);
        
        // 液位波动幅度：最大值 - 最小值
        double levelMax = data.stream()
                .filter(d -> d.getLevel() != null)
                .mapToDouble(SensorData::getLevel)
                .max()
                .orElse(0.0);
        double levelMin = data.stream()
                .filter(d -> d.getLevel() != null)
                .mapToDouble(SensorData::getLevel)
                .min()
                .orElse(0.0);
        double levelFluctuation = levelMax - levelMin;
        
        // 平均流量
        double avgFlow = data.stream()
                .filter(d -> d.getFlow() != null)
                .mapToDouble(SensorData::getFlow)
                .average()
                .orElse(0.0);
        
        // 平均液位
        double avgLevel = data.stream()
                .filter(d -> d.getLevel() != null)
                .mapToDouble(SensorData::getLevel)
                .average()
                .orElse(0.0);
        
        return new DataFeatures(dryWeatherFlow, levelFluctuation, avgFlow, avgLevel);
    }
    
    /**
     * 数据特征类
     */
    public record DataFeatures(
            double dryWeatherFlow,   // 旱天基准流量
            double levelFluctuation, // 液位波动幅度
            double avgFlow,          // 平均流量
            double avgLevel          // 平均液位
    ) {}
}
