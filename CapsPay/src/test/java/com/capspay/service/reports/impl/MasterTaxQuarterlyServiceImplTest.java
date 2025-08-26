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

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.concurrent.*;

import static org.junit.jupiter.api.Assertions.*;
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


    @Mock private Future<?> mockFuture;

    @InjectMocks
    private MasterTaxQuarterlyServiceImpl service;


    private QuarterlyTaxParamsDto params;
    @BeforeEach
    void setup() {
        params = new QuarterlyTaxParamsDto();
        params.setEmail("test@example.com");
        params.setStartDate(LocalDate.now().minusDays(1).atStartOfDay().format(DateTimeFormatter.ofPattern("yyyy-MM-dd")));
        params.setEndDate(LocalDate.now().atStartOfDay().plusDays(1).format(DateTimeFormatter.ofPattern("yyyy-MM-dd")));
        params.setUserId(123L);

    }


    @Test
    void orchestrateEtlQuarterlyMasterTax_shouldThrowWhenLockNotAcquired() {
        when(redisService.acquireEtlLock(anyString(), anyInt(), any()))
                .thenReturn(false);

        RuntimeException ex = assertThrows(RuntimeException.class,
                () -> service.orchestrateEtlQuarterlyMasterTax(params));

        assertTrue(ex.getMessage().contains("Failed to acquire"));
        verifyNoInteractions(executor);
    }

    @Test
    void orchestrateEtlQuarterlyMasterTax_shouldCleanupWhenExecutorSubmitFails() {
        when(redisService.acquireEtlLock(anyString(), anyInt(), any()))
                .thenReturn(true);
        doThrow(new RejectedExecutionException("boom"))
                .when(executor).submit(any(Runnable.class));

        assertThrows(RuntimeException.class,
                () -> service.orchestrateEtlQuarterlyMasterTax(params));

        verify(redisService).deleteEntity("masterTaxQuarterlyTax");
    }


    // 4. Timeout in runProcedureWithTimeout
    @Test
    void runProcedureWithTimeout_shouldThrowOnTimeout() throws Exception {
        when(mockFuture.get(anyLong(), any())).thenThrow(new TimeoutException("timeout"));

        when(executor.submit(any(Runnable.class)))
                .thenAnswer(invocation -> {
                    Runnable task = invocation.getArgument(0);
                    FutureTask<?> futureTask = new FutureTask<>(task, null);
                    futureTask.run(); // Run it synchronously
                    return mockFuture;
                });

        RuntimeException ex = assertThrows(RuntimeException.class,
                () -> service.runProcedureWithTimeout(() -> {}, "testProc"));

        assertTrue(ex.getMessage().contains("timed out"));
        verify(mockFuture).cancel(true);
    }



    // 7. Finally block cleanup always called
    @Test
    void runOrchestrateEtlQuarterlyMasterTax_shouldAlwaysDeleteLock() {


        assertThrows(RuntimeException.class,
                () -> service.runOrchestrateEtlQuarterlyMasterTax(params));

        verify(redisService).deleteEntity("masterTaxQuarterlyTax");
    }

    @Test
    public void testOrchestrateEtlQuarterlyMasterTax_executorThrows_exceptionHandled() {
        QuarterlyTaxParamsDto params = new QuarterlyTaxParamsDto();
        params.setEmail("test@example.com");

        //redisService.acquireEtlLock(MASTER_TAX_QUARTERLY_TAX_KEY, TIME_TO_LIVE_IN_MINUTES, TimeUnit.MINUTES);
        when(redisService.acquireEtlLock(anyString(), anyInt(), any())).thenReturn(true);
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
        params.setEmail(email);
        params.setStartDate("1980-05-20");
        params.setEndDate("1980-05-20");
        params.setUserId(3L);
        when(redisService.acquireEtlLock(anyString(), anyInt(), any())).thenReturn(true);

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
        params.setEmail(email);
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
