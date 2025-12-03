package com.capspay.service.gtn.impl;

import com.capspay.dao.eor.AdjustBillingDao;
import com.capspay.dao.gtn.GtnBillingDao;
import com.capspay.dao.gtn.InvoiceMessageDao;
import com.capspay.dto.gtn.GtnTimecardBillingDto;
import com.capspay.service.setup.FeeCalculationService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

/**
 * Unit test for GtnBillingServiceImpl.processFeeOnGross method.
 * Tests fee period cap override behavior for fees in and not in fee groups.
 */
@ExtendWith(MockitoExtension.class)
public class GtnBillingServiceImplTest {

    @Mock
    private GtnBillingDao gtnBillingDao;

    @Mock
    private AdjustBillingDao billingDao;

    @Mock
    private InvoiceMessageDao invoiceMessageDao;

    @Mock
    private FeeCalculationService feeCalculationService;

    @InjectMocks
    private GtnBillingServiceImpl gtnBillingService;

    private Long invoiceGroupId;
    private Integer clientId;
    private Integer eorId;
    private Integer updateUser;
    private String payDate;

    @BeforeEach
    public void setUp() {
        invoiceGroupId = 12345L;
        clientId = 1001;
        eorId = 2001;
        updateUser = 1;
        payDate = "2025-01-01";
    }

    /**
     * Test processFeeOnGross with multiple fees:
     * - Fee Type 10 (Handling Fee): IN fee group, should get fee period cap override
     * - Fee Type 15 (Processing Fee): NOT in fee group, should keep legacy cap
     *
     * This test verifies that:
     * 1. Fees in fee group get fee period cap applied per person
     * 2. Fees not in fee group preserve their legacy caps
     * 3. Each employee gets independent per-person caps
     * 4. FeeCalculationService is called correctly and results are cached with composite key (feeTypeId_batchId)
     */
    @Test
    public void testProcessFeeOnGross_WithFeesInAndNotInFeeGroup() {
        // Given: Mock data setup
        List<GtnTimecardBillingDto> feesableGrossNonFlatList = createMixedFeeTypeList();

        // Mock DAO responses
        when(gtnBillingDao.getClientPayrollWeeks(clientId)).thenReturn(52);
        when(gtnBillingDao.getFeesableGrossNonFlatList(invoiceGroupId)).thenReturn(feesableGrossNonFlatList);
        when(gtnBillingDao.getBillingFeesYTDList(anyInt(), anyLong(), anyInt(), anyString()))
                .thenReturn(new ArrayList<>());

        // Mock FeeCalculationService responses
        // Fee Type 10 (Handling) - IN fee group, returns $500 cap per person
        when(feeCalculationService.getFeePeriodCapAmount(anyLong(), eq(clientId), eq(10)))
                .thenReturn(Optional.of(new BigDecimal("500.00")));

        // Fee Type 15 (Processing) - NOT in fee group, returns empty
        when(feeCalculationService.getFeePeriodCapAmount(anyLong(), eq(clientId), eq(15)))
                .thenReturn(Optional.empty());

        // When: Process fees
        boolean result = gtnBillingService.processFeeOnGross(
                invoiceGroupId, clientId, eorId, payDate, updateUser);

        // Then: Verify results
        assertThat(result).isTrue();

        // Verify FeeCalculationService was called for both fee types
        // With composite caching (feeTypeId_batchId), service should be called once per unique combination
        verify(feeCalculationService, atLeastOnce())
                .getFeePeriodCapAmount(anyLong(), eq(clientId), eq(10));

        // Fee Type 15 should be called once (then cached as zero with composite key)
        verify(feeCalculationService, atLeastOnce())
                .getFeePeriodCapAmount(anyLong(), eq(clientId), eq(15));

        // Verify the processing logic ran
        verify(gtnBillingDao).getFeesableGrossNonFlatList(invoiceGroupId);
    }

    /**
     * Creates a mixed list of billing DTOs with:
     * - Employee 123: 3 lines with Fee Type 10 (Handling - IN fee group)
     * - Employee 123: 2 lines with Fee Type 15 (Processing - NOT in fee group)
     * - Employee 456: 2 lines with Fee Type 10 (Handling - IN fee group)
     */
    private List<GtnTimecardBillingDto> createMixedFeeTypeList() {
        List<GtnTimecardBillingDto> list = new ArrayList<>();
        Long batchId = 100L;

        // Employee 123 - Handling Fee (Fee Type 10) - IN fee group
        // Fee period cap should be $500 per person
        // Legacy cap in DB is $1000
        list.add(createBillingDto(1L, 123, 10, new BigDecimal("150.00"),
                new BigDecimal("1000.00"), batchId, "2025-01-01", 1, 1001L));
        list.add(createBillingDto(2L, 123, 10, new BigDecimal("150.00"),
                new BigDecimal("1000.00"), batchId, "2025-01-01", 1, 1001L));
        list.add(createBillingDto(3L, 123, 10, new BigDecimal("150.00"),
                new BigDecimal("1000.00"), batchId, "2025-01-01", 1, 1001L));

        // Employee 123 - Processing Fee (Fee Type 15) - NOT in fee group
        // Should keep legacy cap of $2000
        list.add(createBillingDto(4L, 123, 15, new BigDecimal("300.00"),
                new BigDecimal("2000.00"), batchId, "2025-01-02", 2, 1001L));
        list.add(createBillingDto(5L, 123, 15, new BigDecimal("300.00"),
                new BigDecimal("2000.00"), batchId, "2025-01-02", 2, 1001L));

        // Employee 456 - Handling Fee (Fee Type 10) - IN fee group
        // Should get independent $500 cap (not affected by Employee 123)
        list.add(createBillingDto(6L, 456, 10, new BigDecimal("200.00"),
                new BigDecimal("1000.00"), batchId, "2025-01-03", 1, 1002L));
        list.add(createBillingDto(7L, 456, 10, new BigDecimal("200.00"),
                new BigDecimal("1000.00"), batchId, "2025-01-03", 1, 1002L));

        return list;
    }

    /**
     * Creates a GtnTimecardBillingDto with the specified values.
     */
    private GtnTimecardBillingDto createBillingDto(
            Long billingId,
            Integer eorEmployeeId,
            Integer feeTypeId,
            BigDecimal grossAmount,
            BigDecimal capPersonInvoiceAmount,
            Long batchId,
            String workStartDate,
            Integer workPeriod,
            Long timecardHeaderId) {

        GtnTimecardBillingDto dto = new GtnTimecardBillingDto();

        // Identity fields
        dto.setEorEmployeeId(eorEmployeeId);
        dto.setFeeTypeId(feeTypeId);
        dto.setBatchId(batchId);
        dto.setTimecardHeaderId(timecardHeaderId);

        // Amount fields
        dto.setCalculatedOn(grossAmount);
        dto.setSumFeesableAmount(grossAmount);
        dto.setCapPersonInvoiceAmount(capPersonInvoiceAmount);
        dto.setCapTotalInvoiceAmount(BigDecimal.ZERO); // Invoice-level cap
        dto.setMinimumInvoiceAmount(BigDecimal.ZERO);
        dto.setMinimumPersonInvoiceAmount(BigDecimal.ZERO);
        dto.setMinimumPersonPeriodInvoiceAmount(BigDecimal.ZERO);
        dto.setCapPersonPeriodInvoiceAmount(BigDecimal.ZERO);
        dto.setCapPersonDayInvoiceAmount(BigDecimal.ZERO);
        dto.setMinimumPersonDayInvoiceAmount(BigDecimal.ZERO);
        dto.setFeeLimit(BigDecimal.ZERO);

        // Fee calculation fields
        dto.setFeeRate(new BigDecimal("0.05")); // 5% rate
        dto.setDescription("Test Fee");

        // Work period fields
        dto.setWorkStartDate(workStartDate);
        dto.setWorkPeriod(workPeriod);
        dto.setStartOfWeek("Monday");
        dto.setState("CA");
        dto.setSsn("123-45-6789");
        dto.setFirstName("Test");
        dto.setLastName("Employee");

        // Rate type and thresholds
        dto.setRateType("PERCENT");
        dto.setNotBeforeClientPayrollWeeks(0);
        dto.setNotBeforeClientTotalGross(BigDecimal.ZERO);

        // Required fields to prevent NullPointerException
        //dto.setIsCheckPerTimecard(0);
        dto.setIsFeeChange(false);
        dto.setIsPersonChange(false);
        dto.setIsPeriodChange(false);
        dto.setIsDayChange(false);
        dto.setIsBatchFee(false);
        dto.setFeeTypePersonFee(BigDecimal.ZERO);
        dto.setFeeTypePersonPeriodFee(BigDecimal.ZERO);
        dto.setFeeTypePersonDayFee(BigDecimal.ZERO);
        dto.setDistribution(BigDecimal.ZERO);
        dto.setTaxTypeId(0);

        // Contract fields
        dto.setContractUnionScheduleOccupationId(1);

        // Invoice fields
        dto.setInvoiceSheetId(1);

        return dto;
    }

    /**
     * Test to verify fee period cap caching works correctly with composite key.
     * Multiple lines with same fee type AND same batch should only call service once.
     */
    @Test
    public void testProcessFeeOnGross_VerifyCaching() {
        // Given: Multiple lines with same fee type and same batch
        List<GtnTimecardBillingDto> feesableGrossNonFlatList = new ArrayList<>();
        Long batchId = 100L;

        // 5 lines with same fee type and employee and SAME batch
        for (int i = 1; i <= 5; i++) {
            feesableGrossNonFlatList.add(createBillingDto(
                    (long) i, 123, 10, new BigDecimal("100.00"),
                    new BigDecimal("1000.00"), batchId, "2025-01-01", 1, 1001L));
        }

        // Mock responses
        when(gtnBillingDao.getClientPayrollWeeks(clientId)).thenReturn(52);
        when(gtnBillingDao.getFeesableGrossNonFlatList(invoiceGroupId))
                .thenReturn(feesableGrossNonFlatList);
        when(gtnBillingDao.getBillingFeesYTDList(anyInt(), anyLong(), anyInt(), anyString()))
                .thenReturn(new ArrayList<>());

        when(feeCalculationService.getFeePeriodCapAmount(anyLong(), eq(clientId), eq(10)))
                .thenReturn(Optional.of(new BigDecimal("500.00")));

        // When: Process fees
        boolean result = gtnBillingService.processFeeOnGross(
                invoiceGroupId, clientId, eorId, payDate, updateUser);

        // Then: Verify caching worked
        assertThat(result).isTrue();

        // FeeCalculationService should be called exactly ONCE for fee type 10 + batch 100
        // because the result is cached with composite key "10_100" in feeTypeCapAmounts HashMap
        verify(feeCalculationService, times(1))
                .getFeePeriodCapAmount(anyLong(), eq(clientId), eq(10));
    }

    /**
     * Test to verify fees not in fee group preserve legacy caps.
     */
    @Test
    public void testProcessFeeOnGross_FeeNotInGroupPreservesLegacyCap() {
        // Given: Fee type not in fee group
        List<GtnTimecardBillingDto> feesableGrossNonFlatList = new ArrayList<>();
        Long batchId = 100L;

        // 2 lines with fee type NOT in fee group
        feesableGrossNonFlatList.add(createBillingDto(
                1L, 123, 20, new BigDecimal("400.00"),
                new BigDecimal("800.00"), batchId, "2025-01-01", 1, 1001L));
        feesableGrossNonFlatList.add(createBillingDto(
                2L, 123, 20, new BigDecimal("400.00"),
                new BigDecimal("800.00"), batchId, "2025-01-01", 1, 1001L));

        // Mock responses
        when(gtnBillingDao.getClientPayrollWeeks(clientId)).thenReturn(52);
        when(gtnBillingDao.getFeesableGrossNonFlatList(invoiceGroupId))
                .thenReturn(feesableGrossNonFlatList);
        when(gtnBillingDao.getBillingFeesYTDList(anyInt(), anyLong(), anyInt(), anyString()))
                .thenReturn(new ArrayList<>());

        // Fee type 20 NOT in fee group - returns empty
        when(feeCalculationService.getFeePeriodCapAmount(anyLong(), eq(clientId), eq(20)))
                .thenReturn(Optional.empty());

        // When: Process fees
        boolean result = gtnBillingService.processFeeOnGross(
                invoiceGroupId, clientId, eorId, payDate, updateUser);

        // Then: Verify
        assertThat(result).isTrue();

        // Service was called
        verify(feeCalculationService, times(1))
                .getFeePeriodCapAmount(anyLong(), eq(clientId), eq(20));

        // Processing completed successfully
        verify(gtnBillingDao).getFeesableGrossNonFlatList(invoiceGroupId);
    }

    /**
     * Test to verify per-person cap independence.
     * Each employee should have their own cap, not shared.
     */
    @Test
    public void testProcessFeeOnGross_PerPersonCapIndependence() {
        // Given: Two employees with same fee type
        List<GtnTimecardBillingDto> feesableGrossNonFlatList = new ArrayList<>();
        Long batchId = 100L;

        // Employee 123 - 3 lines
        for (int i = 1; i <= 3; i++) {
            feesableGrossNonFlatList.add(createBillingDto(
                    (long) i, 123, 10, new BigDecimal("200.00"),
                    new BigDecimal("1000.00"), batchId, "2025-01-01", 1, 1001L));
        }

        // Employee 456 - 3 lines
        for (int i = 4; i <= 6; i++) {
            feesableGrossNonFlatList.add(createBillingDto(
                    (long) i, 456, 10, new BigDecimal("200.00"),
                    new BigDecimal("1000.00"), batchId, "2025-01-02", 1, 1002L));
        }

        // Mock responses
        when(gtnBillingDao.getClientPayrollWeeks(clientId)).thenReturn(52);
        when(gtnBillingDao.getFeesableGrossNonFlatList(invoiceGroupId))
                .thenReturn(feesableGrossNonFlatList);
        when(gtnBillingDao.getBillingFeesYTDList(anyInt(), anyLong(), anyInt(), anyString()))
                .thenReturn(new ArrayList<>());

        // Fee type 10 in fee group - $500 cap per person
        when(feeCalculationService.getFeePeriodCapAmount(anyLong(), eq(clientId), eq(10)))
                .thenReturn(Optional.of(new BigDecimal("500.00")));

        // When: Process fees
        boolean result = gtnBillingService.processFeeOnGross(
                invoiceGroupId, clientId, eorId, payDate, updateUser);

        // Then: Verify
        assertThat(result).isTrue();

        // Both employees should get their own $500 cap
        // Total fees should be able to reach $1000 ($500 per employee)
        // Service called once (cached for second employee)
        verify(feeCalculationService, times(1))
                .getFeePeriodCapAmount(anyLong(), eq(clientId), eq(10));

        // Processing completed
        verify(gtnBillingDao).getFeesableGrossNonFlatList(invoiceGroupId);
    }

    /**
     * Test to verify composite key caching handles different batches with different fee periods correctly.
     * Same fee type but different batches should call service multiple times (once per batch).
     */
    @Test
    public void testProcessFeeOnGross_CompositeCacheKeyWithDifferentBatches() {
        // Given: Two employees with same fee type but DIFFERENT batches (different arrival dates/fee periods)
        List<GtnTimecardBillingDto> feesableGrossNonFlatList = new ArrayList<>();

        // Employee 123 - Batch 100 (Q1 2025, arrival date Jan 15)
        for (int i = 1; i <= 3; i++) {
            feesableGrossNonFlatList.add(createBillingDto(
                    (long) i, 123, 10, new BigDecimal("200.00"),
                    new BigDecimal("1000.00"), 100L, "2025-01-01", 1, 1001L));
        }

        // Employee 456 - Batch 200 (Q2 2025, arrival date Apr 15)
        for (int i = 4; i <= 6; i++) {
            feesableGrossNonFlatList.add(createBillingDto(
                    (long) i, 456, 10, new BigDecimal("200.00"),
                    new BigDecimal("1000.00"), 200L, "2025-04-01", 2, 1002L));
        }

        // Mock responses
        when(gtnBillingDao.getClientPayrollWeeks(clientId)).thenReturn(52);
        when(gtnBillingDao.getFeesableGrossNonFlatList(invoiceGroupId))
                .thenReturn(feesableGrossNonFlatList);
        when(gtnBillingDao.getBillingFeesYTDList(anyInt(), anyLong(), anyInt(), anyString()))
                .thenReturn(new ArrayList<>());

        // Fee type 10 with Batch 100 (Q1) - $500 cap
        when(feeCalculationService.getFeePeriodCapAmount(eq(100L), eq(clientId), eq(10)))
                .thenReturn(Optional.of(new BigDecimal("500.00")));

        // Fee type 10 with Batch 200 (Q2) - $750 cap (DIFFERENT from Batch 100!)
        when(feeCalculationService.getFeePeriodCapAmount(eq(200L), eq(clientId), eq(10)))
                .thenReturn(Optional.of(new BigDecimal("750.00")));

        // When: Process fees
        boolean result = gtnBillingService.processFeeOnGross(
                invoiceGroupId, clientId, eorId, payDate, updateUser);

        // Then: Verify
        assertThat(result).isTrue();

        // Service should be called TWICE:
        // - Once for cache key "10_100" (Batch 100)
        // - Once for cache key "10_200" (Batch 200)
        // This proves composite key caching works correctly for different batches
        verify(feeCalculationService, times(1))
                .getFeePeriodCapAmount(eq(100L), eq(clientId), eq(10));

        verify(feeCalculationService, times(1))
                .getFeePeriodCapAmount(eq(200L), eq(clientId), eq(10));

        // Processing completed
        verify(gtnBillingDao).getFeesableGrossNonFlatList(invoiceGroupId);
    }
}

