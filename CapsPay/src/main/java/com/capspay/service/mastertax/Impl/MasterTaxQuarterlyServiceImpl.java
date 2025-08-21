package com.capspay.service.mastertax.Impl;


import com.capspay.dao.projects.MasterTaxDao;
import com.capspay.dto.rules.QuarterlyTaxParamsDto;
import com.capspay.service.mastertax.MasterTaxQuarterlyService;
import com.capspay.service.redis.RedisService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Service;

import java.util.concurrent.ExecutorService;
import java.util.concurrent.Future;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.TimeoutException;
import java.util.concurrent.locks.ReentrantLock;

/// TODO 1. make sure that only one person can access this function.
/// A. make it synchronized
/// B. add a check in reddis
/// TODO 2. makee use of logger
/// Make use of sns
/// make it async


@Service
public class MasterTaxQuarterlyServiceImpl implements MasterTaxQuarterlyService {

    private static final Logger logger = LoggerFactory.getLogger(MasterTaxQuarterlyServiceImpl.class);

    private final MasterTaxDao masterTaxDao;
    private final ExecutorService executor;//= Executors.newSingleThreadExecutor();

    private final RedisService redisService;
    private final ReentrantLock lock = new ReentrantLock();

    private final int  TIME_TO_LIVE_IN_MINUTES = 60;

    public MasterTaxQuarterlyServiceImpl(MasterTaxDao masterTaxDao, ExecutorService executor, RedisService redisService) {
        this.masterTaxDao = masterTaxDao;
        this.executor = executor;
        this.redisService = redisService;

    }
    @Async
    public void   orchestrateEtlQuarterlyMasterTax(QuarterlyTaxParamsDto params) {

        redisService.setLockKey("masterTaxQuarterlyTax", 60, TimeUnit.MINUTES);
        boolean acquired = lock.tryLock();
        if (!acquired) {
            logger.warn("ETL job is already running. Skipping this execution.");
            throw new RuntimeException("ETL is already running");
        }

        runProcedureWithTimeout(() -> masterTaxDao.initializeQuarterlyTaxTables(params), "initializeQuarterlyTaxTables");
        runProcedureWithTimeout(() -> masterTaxDao.calculateUnemploymentInsuranceWorkStatistics(params), "calculateUnemploymentInsuranceWorkStatistics");
        runProcedureWithTimeout(() -> masterTaxDao.calculateFUIQuarterlyWorkStats(params), "calculateFUIQuarterlyWorkStats");
        runProcedureWithTimeout(() -> masterTaxDao.calculateLocalTaxWorkStats(params), "calculateLocalTaxWorkStats");
        runProcedureWithTimeout(() -> masterTaxDao.calculateQuarterlySuiWages(params), "calculateQuarterlySuiWages");
        runProcedureWithTimeout(() -> masterTaxDao.executeMastertaxQuarterlyReport(params), "executeMastertaxQuarterlyReport");
        runProcedureWithTimeout(() -> masterTaxDao.executeMastertaxNyQuarterlyReport(params), "executeMastertaxNyQuarterlyReport");
        runProcedureWithTimeout(() -> masterTaxDao.mastertaxRTSQuarterlyOrchestrator(params), "mastertaxRTSQuarterlyOrchestrator");
        runProcedureWithTimeout(() -> masterTaxDao.calculateQuarterlySUI601(params), "calculateQuarterlySUI601");
    }


    private void runProcedureWithTimeout(Runnable procedure, String name) {
        int retries = 1; // number of retries if procedure fails

        for (int attempt = 1; attempt <= retries; attempt++) {
            long startTime = System.currentTimeMillis();
            Future<?> future = executor.submit(procedure);
            try {
                logger.info("Starting {} (attempt {}/{})", name, attempt, retries);
                future.get(TIME_TO_LIVE_IN_MINUTES, TimeUnit.MINUTES);
                long duration = System.currentTimeMillis() - startTime;
                logger.info("Finished {} in {} ms", name, duration);
                return;
            } catch (TimeoutException e) {
                logger.error("{} timed out after {} minutes", name, TIME_TO_LIVE_IN_MINUTES);
                future.cancel(true); // interrupt if possible
            } catch (Exception e) {
                logger.error("{} failed on attempt {}/{}", name, attempt, retries, e);
            }
        }
        logger.error("{} failed after {} attempts", name, retries);
    }

}
