package com.capspay.service.reports.impl;


import com.capspay.dao.reports.MasterTaxDao;
import com.capspay.dto.reports.QuarterlyTaxParamsDto;
import com.capspay.service.redis.RedisService;
import com.capspay.utils.EmailService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.concurrent.ExecutorService;
import java.util.concurrent.Future;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.mockito.Mockito.*;
import static org.springframework.test.util.AssertionErrors.fail;

@ExtendWith(MockitoExtension.class)
public class MasterTaxQuarterlyServiceImplTest {

    @Mock
    private MasterTaxDao masterTaxDao;

    @Mock
    private ExecutorService executor;

    @Mock
    private RedisService redisService;

    @Mock
    private EmailService emailService;


    @InjectMocks
    private MasterTaxQuarterlyServiceImpl service;

    @BeforeEach
    public void setup() {

        service = new MasterTaxQuarterlyServiceImpl(masterTaxDao, executor, redisService, emailService);
    }


    @Test
    public void testOrchestrateEtlQuarterlyMasterTax_no_error_success() {
        service.orchestrateEtlQuarterlyMasterTax(new QuarterlyTaxParamsDto());
        verify(redisService, never()).deleteEntity(anyString());
    }

    @Test
    public void testOrchestrateEtlQuarterlyMasterTax_executorThrows_exceptionHandled() {
        QuarterlyTaxParamsDto params = new QuarterlyTaxParamsDto();
        params.setEMail("test@example.com");

        // Executor throws when submit is called
        when(executor.submit(any(Runnable.class))).thenThrow(new RuntimeException("Executor failed"));

        try {
            service.orchestrateEtlQuarterlyMasterTax(params);
            fail("Expected RuntimeException");
        } catch (RuntimeException e) {
            assertEquals("Failed to start ETL execution", e.getMessage());
        }

        // Redis lock should be deleted if executor fails
        verify(redisService).deleteEntity("masterTaxQuarterlyTax");

    }

    @Test
    public void testOrchestrateEtlQuarterlyMasterTax_deletesRedisLockAndSkipsWorkOnExecutorFailure() {

        String email = "test@example.com";
        QuarterlyTaxParamsDto params = new QuarterlyTaxParamsDto();
        params.setEMail(email);
        params.setStartDate("1980-05-20");
        params.setEndDate("1980-05-20");
        params.setUserId(3L);

        when(executor.submit(any(Runnable.class))).thenThrow(new RuntimeException("Executor failed"));

        // Spy the service so we can verify runProcedureWithTimeout calls
        MasterTaxQuarterlyServiceImpl spyService = spy(service);

        try {
            spyService.orchestrateEtlQuarterlyMasterTax(params);
        } catch (RuntimeException e) {
            // Expected exception, swallow
        }

        verify(spyService, never()).runProcedureWithTimeout(any(Runnable.class), any());
        verify(emailService, never()).sendEmail(any(), any(), any(), any());
        verify(redisService).deleteEntity("masterTaxQuarterlyTax");
    }

    @Test
    public void testRunOrchestrateEtlQuarterlyMasterTax_callsDaoAndEmails() {
        String email = "test@example.com";
        QuarterlyTaxParamsDto params = new QuarterlyTaxParamsDto();
        params.setEMail(email);
        params.setStartDate("1980-05-20");
        params.setEndDate("1980-05-20");
        params.setUserId(3L);

        // Mock executor.submit to immediately run the procedure
        @SuppressWarnings("unchecked")
        Future<?> future = mock(Future.class);
        when(executor.submit(any(Runnable.class))).thenAnswer(invocation -> {
            Runnable r = (Runnable) invocation.getArguments()[0];
            r.run(); // run immediately
            return future;
        });

        // Spy the service so we can verify runProcedureWithTimeout calls
        MasterTaxQuarterlyServiceImpl spyService = spy(service);

        //  doNothing().when(spyService).runProcedureWithTimeout(any(Runnable.class), anyString());

        // Call method
        spyService.runOrchestrateEtlQuarterlyMasterTax(params);

        // Verify DAO calls via runProcedureWithTimeout
        verify(spyService).runProcedureWithTimeout(any(Runnable.class), eq("initializeQuarterlyTaxTables"));
        verify(spyService).runProcedureWithTimeout(any(Runnable.class), eq("calculateUnemploymentInsuranceWorkStatistics"));
        verify(spyService).runProcedureWithTimeout(any(Runnable.class), eq("calculateFUIQuarterlyWorkStats"));
        verify(spyService).runProcedureWithTimeout(any(Runnable.class), eq("calculateLocalTaxWorkStats"));
        verify(spyService).runProcedureWithTimeout(any(Runnable.class), eq("calculateQuarterlySuiWages"));
        verify(spyService).runProcedureWithTimeout(any(Runnable.class), eq("executeMastertaxQuarterlyReport"));
        verify(spyService).runProcedureWithTimeout(any(Runnable.class), eq("executeMastertaxNyQuarterlyReport"));
        verify(spyService).runProcedureWithTimeout(any(Runnable.class), eq("mastertaxRTSQuarterlyOrchestrator"));
        verify(spyService).runProcedureWithTimeout(any(Runnable.class), eq("calculateQuarterlySUI601"));

        // Verify email sent
        verify(emailService).sendEmail(email, "", "orchestrateEtl quarterly master tax step 1 is complete in ${siteEnv}",
                "step 1 is complete. please run step 2 'Create RTS Files'");

        // Verify Redis lock is deleted
        verify(redisService).deleteEntity("masterTaxQuarterlyTax");
    }
}
