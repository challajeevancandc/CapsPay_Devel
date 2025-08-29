package com.capspay.service.reports.impl;

import com.capspay.dao.reports.MasterTaxDao;
import com.capspay.dao.reports.mastertax.CMasterTaxRTS;
import com.capspay.dto.reports.QuarterlyTaxParamsDto;
import com.capspay.service.redis.RedisService;
import com.capspay.service.reports.MasterTaxQuarterlyService;
import com.capspay.utils.DateUtil;
import com.capspay.utils.EmailService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.stereotype.Service;

import javax.validation.constraints.NotNull;
import java.io.BufferedWriter;
import java.io.FileWriter;
import java.io.IOException;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ResourceBundle;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Future;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.TimeoutException;


@Service
public class MasterTaxQuarterlyServiceImpl implements MasterTaxQuarterlyService {

    private static final Logger logger = LoggerFactory.getLogger(MasterTaxQuarterlyServiceImpl.class);
    private static final String MASTER_TAX_QUARTERLY_TAX_KEY = "masterTaxQuarterlyTax";
    private final MasterTaxDao masterTaxDao;
    private final ExecutorService executor;
    private final RedisService redisService;
    private final EmailService emailService;
    private final int TIME_TO_LIVE_IN_MINUTES = 60;

    private final DateTimeFormatter yearMonthDayFormat = DateTimeFormatter.ofPattern("yyyy-MM-dd");

    public MasterTaxQuarterlyServiceImpl(MasterTaxDao masterTaxDao,
                                         @Qualifier("masterTaxExecutor") ExecutorService executor,
                                         RedisService redisService,
                                         EmailService emailService) {
        this.masterTaxDao = masterTaxDao;
        this.executor = executor;
        this.redisService = redisService;
        this.emailService = emailService;
    }

    @Override
    public void orchestrateEtlQuarterlyMasterTax(QuarterlyTaxParamsDto params) {
        // Acquire Redis lock; will throw exception if already locked
        boolean acquiredLock = redisService.acquireEtlLock(MASTER_TAX_QUARTERLY_TAX_KEY, TIME_TO_LIVE_IN_MINUTES, TimeUnit.MINUTES);

        if (!acquiredLock) {
            throw new RuntimeException("Failed to acquire quarterly master tax lock");
        }

        try {
            executor.submit(() -> runOrchestrateEtlQuarterlyMasterTax(params));
        } catch (Exception e) {
            // Clean up Redis lock in case of submission failure
            redisService.deleteEntity(MASTER_TAX_QUARTERLY_TAX_KEY);
            throw new RuntimeException("Failed to start ETL execution", e);
        }
    }

    public void runOrchestrateEtlQuarterlyMasterTax(QuarterlyTaxParamsDto params) {
        try {

            QuarterlyTaxParamsDto cmd = new QuarterlyTaxParamsDto();

            cmd.setEmail(params.getEmail());
            cmd.setStartDate(DateUtil.getStartOfDay(params.getStartDate()));
            cmd.setEndDate(DateUtil.getEndOfDay(params.getEndDate()));
            cmd.setUserId(params.getUserId());

            runProcedureWithTimeout(() -> masterTaxDao.initializeQuarterlyTaxTables(cmd), "initializeQuarterlyTaxTables");
            runProcedureWithTimeout(() -> masterTaxDao.calculateUnemploymentInsuranceWorkStatistics(cmd), "calculateUnemploymentInsuranceWorkStatistics");
            runProcedureWithTimeout(() -> masterTaxDao.calculateFUIQuarterlyWorkStats(cmd), "calculateFUIQuarterlyWorkStats");
            runProcedureWithTimeout(() -> masterTaxDao.calculateLocalTaxWorkStats(cmd), "calculateLocalTaxWorkStats");
            runProcedureWithTimeout(() -> masterTaxDao.calculateQuarterlySuiWages(cmd), "calculateQuarterlySuiWages");
            runProcedureWithTimeout(() -> masterTaxDao.executeMastertaxQuarterlyReport(cmd), "executeMastertaxQuarterlyReport");
            runProcedureWithTimeout(() -> masterTaxDao.executeMastertaxNyQuarterlyReport(cmd), "executeMastertaxNyQuarterlyReport");
            runProcedureWithTimeout(() -> masterTaxDao.mastertaxRTSQuarterlyOrchestrator(cmd), "mastertaxRTSQuarterlyOrchestrator");
            runProcedureWithTimeout(() -> masterTaxDao.calculateQuarterlySUI601(cmd), "calculateQuarterlySUI601");

            emailUser(params.getEmail(),
                    "orchestrateEtl quarterly master tax step 1 is complete",
                    "step 1 is complete. please run step 2 'Create RTS Files'");
        } finally {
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

    void runProcedureWithTimeout(Runnable procedure, String name) {
        long startTime = System.currentTimeMillis();
        Future<?> future = executor.submit(procedure);
        try {
            logger.info("Starting {}", name);
            future.get(TIME_TO_LIVE_IN_MINUTES, TimeUnit.MINUTES);
            long duration = System.currentTimeMillis() - startTime;
            logger.info("Finished {} in {} ms", name, duration);
        } catch (TimeoutException e) {
            logger.error("{} timed out after {} minutes", name, TIME_TO_LIVE_IN_MINUTES);
            future.cancel(true);
            throw new RuntimeException(name + " timed out", e);
        } catch (Exception e) {
            logger.error("{} failed", name, e);
            throw new RuntimeException(name + " failed", e);
        }
    }

    void createEtlQuarterlyMasterTaxRTSFile(@NotNull String cbxCompany, @NotNull LocalDate dtStartDate, LocalDate dtEndDate) {

        String padded = String.format("%-10s", cbxCompany); // Pad right to 10 characters
        String m_ccorp = padded.substring(0, 10);     // Get first 10 characters

       int checkCount =  masterTaxDao.getCheckCount(dtStartDate.format(yearMonthDayFormat));


       logger.info(checkCount + " checks cut, "  + ", finished @" +  LocalDateTime.now());

        CMasterTaxRTS.FileHeader rtsFH = new CMasterTaxRTS.FileHeader();
        rtsFH.setCustomerId("10439");
        rtsFH.setVersion("48");

        // Try-with-resources ensures the file is closed automatically
        try (BufferedWriter fOut = new BufferedWriter(new FileWriter(filePath))) {
            fOut.write(rtsFH.getRecord());
            fOut.newLine(); // equivalent to WriteLine in C#
            nRecordsWritten++;
        } catch (IOException e) {
            e.printStackTrace();
        }


    }
}