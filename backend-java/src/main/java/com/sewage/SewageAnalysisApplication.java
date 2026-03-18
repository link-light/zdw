package com.sewage;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cache.annotation.EnableCaching;
import org.springframework.scheduling.annotation.EnableAsync;
import org.springframework.scheduling.annotation.EnableScheduling;

/**
 * 污水管网入流入渗智能分析平台 - 主启动类
 */
@SpringBootApplication
@EnableCaching
@EnableAsync
@EnableScheduling
public class SewageAnalysisApplication {
    
    public static void main(String[] args) {
        SpringApplication.run(SewageAnalysisApplication.class, args);
    }
}
