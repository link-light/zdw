package com.sewage.repository;

import com.sewage.entity.PredictionResult;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;

/**
 * 预测结果数据访问层
 */
@Repository
public interface PredictionResultRepository extends JpaRepository<PredictionResult, Long> {
    
    /**
     * 查询指定传感器在目标时间之后的预测结果
     */
    List<PredictionResult> findBySensorIdAndTargetTimeGreaterThanEqualOrderByTargetTimeAsc(
            String sensorId, LocalDateTime targetTime);
    
    /**
     * 查询指定传感器最新的预测结果
     */
    @Query("SELECT pr FROM PredictionResult pr WHERE pr.sensorId = :sensorId ORDER BY pr.predictionTime DESC LIMIT :limit")
    List<PredictionResult> findLatestBySensorId(@Param("sensorId") String sensorId, @Param("limit") int limit);
    
    /**
     * 查询预测时间在指定范围内的结果
     */
    List<PredictionResult> findByPredictionTimeBetweenOrderByPredictionTimeDesc(
            LocalDateTime start, LocalDateTime end);
}
