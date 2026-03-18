package com.sewage.repository;

import com.sewage.entity.AnalysisResult;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

/**
 * 分析结果数据访问层
 */
@Repository
public interface AnalysisResultRepository extends JpaRepository<AnalysisResult, Long> {
    
    /**
     * 查询指定传感器的最新分析结果
     */
    @Query("SELECT ar FROM AnalysisResult ar WHERE ar.sensorId = :sensorId ORDER BY ar.analysisTime DESC LIMIT 1")
    Optional<AnalysisResult> findLatestBySensorId(@Param("sensorId") String sensorId);
    
    /**
     * 查询指定传感器在时间段内的分析结果
     */
    List<AnalysisResult> findBySensorIdAndAnalysisTimeBetweenOrderByAnalysisTimeAsc(
            String sensorId, LocalDateTime start, LocalDateTime end);
    
    /**
     * 查询指定传感器的所有分析结果
     */
    List<AnalysisResult> findBySensorIdOrderByAnalysisTimeDesc(String sensorId);
}
