package com.capspay.service.batch.Impl.reports;


import com.capspay.dao.reports.MasterTaxDao;
import com.capspay.dto.reports.QuarterlyTaxParamsDto;
import com.capspay.service.redis.RedisService;
import com.capspay.service.reports.impl.MasterTaxQuarterlyServiceImpl;
import com.capspay.utils.EmailService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.MockitoAnnotations;

import java.util.concurrent.ExecutorService;
import java.util.concurrent.Future;
import java.util.concurrent.TimeUnit;

import static org.assertj.core.api.Fail.fail;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.Mockito.*;


public class MasterTaxQuarterlyServiceImplTest {

    @Mock
    private MasterTaxDao masterTaxDao;

    @Mock
    private RedisService redisService;

    @Mock
    private EmailService emailService;

    @Mock
    private ExecutorService executor;

    @InjectMocks
    private MasterTaxQuarterlyServiceImpl service;

    @Mock
    private Future<?> future;

    @BeforeEach
    public void setUp() {
        MockitoAnnotations.initMocks(this);
        service = new MasterTaxQuarterlyServiceImpl(masterTaxDao, executor, redisService, emailService);
    }

    @Test
    public void testOrchestrateEtlQuarterlyMasterTax_success() throws Exception {
        QuarterlyTaxParamsDto params = new QuarterlyTaxParamsDto();
        params.setEMail("test@example.com");

        // Mock executor.submit() to return a completed Future
        when(executor.submit(any(Runnable.class))).thenAnswer(invocation -> {
            Runnable runnable = invocation.getArgument(0);
            runnable.run(); // run the code synchronously for testing
            return future;
        });

        // Call the method
        service.orchestrateEtlQuarterlyMasterTax(params);

        // Verify Redis lock is set and deleted
        verify(redisService).setLockKey(eq(MasterTaxQuarterlyServiceImpl.MASTER_TAX_QUARTERLY_TAX_KEY),
                eq(60), eq(TimeUnit.MINUTES));
        verify(redisService).deleteEntity(MasterTaxQuarterlyServiceImpl.MASTER_TAX_QUARTERLY_TAX_KEY);

        // Verify DAO methods are called
        verify(masterTaxDao).initializeQuarterlyTaxTables(params);
        verify(masterTaxDao).calculateUnemploymentInsuranceWorkStatistics(params);
        verify(masterTaxDao).calculateFUIQuarterlyWorkStats(params);
        verify(masterTaxDao).calculateLocalTaxWorkStats(params);
        verify(masterTaxDao).calculateQuarterlySuiWages(params);
        verify(masterTaxDao).executeMastertaxQuarterlyReport(params);
        verify(masterTaxDao).executeMastertaxNyQuarterlyReport(params);
        verify(masterTaxDao).mastertaxRTSQuarterlyOrchestrator(params);
        verify(masterTaxDao).calculateQuarterlySUI601(params);

        // Verify email is sent
        verify(emailService).sendEmail(eq("test@example.com"), eq(""),
                contains("step 1 is complete"), anyString());
    }

    @Test
    public void testOrchestrateEtlQuarterlyMasterTax_daoFails() throws Exception {
        QuarterlyTaxParamsDto params = new QuarterlyTaxParamsDto();
        params.setEMail("test@example.com");

        // Mock DAO to throw exception
        doThrow(new RuntimeException("DB error")).when(masterTaxDao).initializeQuarterlyTaxTables(params);

        // Mock executor to run the Runnable synchronously
        when(executor.submit(any(Runnable.class))).thenAnswer(invocation -> {
            Runnable runnable = invocation.getArgument(0);
            runnable.run();
            return future;
        });

        // Call the async method synchronously for testing
        try {
            service.runOrchestrateEtlQuarterlyMasterTax(params);
            fail("Expected RuntimeException was not thrown");
        } catch (RuntimeException e) {
            // The message comes from runProcedureWithTimeout
            assertTrue(e.getMessage().contains("DB error"));
        }

        // Redis delete should still be called even on failure
        verify(redisService).deleteEntity("masterTaxQuarterlyTax");
    }
}
