package com.capspay.service.reports.impl;

import com.capspay.dao.reports.MasterTaxDao;
import com.capspay.dto.reports.QuarterlyTaxParamsDto;
import com.capspay.service.redis.RedisService;
import com.capspay.service.reports.MasterTaxQuarterlyService;
import com.capspay.utils.EmailService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Service;

import java.util.ResourceBundle;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Future;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.TimeoutException;
import java.util.concurrent.locks.ReentrantLock;


@Service
public class MasterTaxQuarterlyServiceImpl implements MasterTaxQuarterlyService {
    private static final Logger logger = LoggerFactory.getLogger(MasterTaxQuarterlyServiceImpl.class);
    public static final String MASTER_TAX_QUARTERLY_TAX_KEY = "masterTaxQuarterlyTax";
    private final MasterTaxDao masterTaxDao;
    private final ExecutorService executor;//= Executors.newSingleThreadExecutor();
    private final RedisService redisService;
    private final ReentrantLock lock = new ReentrantLock();
    private final EmailService emailService;
    private final int TIME_TO_LIVE_IN_MINUTES = 60;

    public MasterTaxQuarterlyServiceImpl(MasterTaxDao masterTaxDao, @Qualifier("masterTaxExecutor") ExecutorService executor, RedisService redisService, EmailService emailService) {
        this.masterTaxDao = masterTaxDao;
        this.executor = executor;
        this.redisService = redisService;
        this.emailService = emailService;
    }

    @Async
    public void orchestrateEtlQuarterlyMasterTax(QuarterlyTaxParamsDto params) {
        runOrchestrateEtlQuarterlyMasterTax(params);
        emailUser(params.getEMail(), "orchestrateEtl quarterly master tax step 1 is complete", "step 1 is complete. please run step 2 'Create RTS Files'");
    }


    private void runOrchestrateEtlQuarterlyMasterTax(QuarterlyTaxParamsDto params) {
        boolean acquired = lock.tryLock();
        if (!acquired) {
            logger.warn("ETL job is already running. Skipping this execution.");
            throw new RuntimeException("ETL is already running");
        }

        redisService.setLockKey(MASTER_TAX_QUARTERLY_TAX_KEY, TIME_TO_LIVE_IN_MINUTES, TimeUnit.MINUTES);

        try {
            runProcedureWithTimeout(() -> masterTaxDao.initializeQuarterlyTaxTables(params), "initializeQuarterlyTaxTables");
            runProcedureWithTimeout(() -> masterTaxDao.calculateUnemploymentInsuranceWorkStatistics(params), "calculateUnemploymentInsuranceWorkStatistics");
            runProcedureWithTimeout(() -> masterTaxDao.calculateFUIQuarterlyWorkStats(params), "calculateFUIQuarterlyWorkStats");
            runProcedureWithTimeout(() -> masterTaxDao.calculateLocalTaxWorkStats(params), "calculateLocalTaxWorkStats");
            runProcedureWithTimeout(() -> masterTaxDao.calculateQuarterlySuiWages(params), "calculateQuarterlySuiWages");
            runProcedureWithTimeout(() -> masterTaxDao.executeMastertaxQuarterlyReport(params), "executeMastertaxQuarterlyReport");
            runProcedureWithTimeout(() -> masterTaxDao.executeMastertaxNyQuarterlyReport(params), "executeMastertaxNyQuarterlyReport");
            runProcedureWithTimeout(() -> masterTaxDao.mastertaxRTSQuarterlyOrchestrator(params), "mastertaxRTSQuarterlyOrchestrator");
            runProcedureWithTimeout(() -> masterTaxDao.calculateQuarterlySUI601(params), "calculateQuarterlySUI601");
        } finally {
            lock.unlock();
            redisService.deleteEntity(MASTER_TAX_QUARTERLY_TAX_KEY);
        }

    }


    private void emailUser(String toEmail, String subject, String message) {
        String ccAddresses = "";
        ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
        String serverEnvironment = resource.getString("serverEnvironment");
        String environmentName = "";
        if (!"PROD".equals(serverEnvironment)) {
            environmentName = " in " + serverEnvironment;
        }
        subject = subject + environmentName;
        emailService.sendEmail(toEmail, ccAddresses, subject, message);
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