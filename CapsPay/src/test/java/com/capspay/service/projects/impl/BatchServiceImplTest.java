package com.capspay.service.projects.impl;

import com.capspay.dao.projects.BatchDao;
import com.capspay.dao.projects.PayrollInputDao;
import lombok.var;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.junit.jupiter.params.provider.ValueSource;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.util.*;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.Mockito.*;

/**
 * Unit tests for BatchServiceImpl.getBatchDetailsByBatchId method
 * CPY-4028: Add ingestedTimecardCount to Batch Details API Response
 *
 * Test Coverage:
 * - Positive scenarios (complete and partial ingestion)
 * - Negative scenarios (null/invalid batch IDs, missing data)
 * - Edge cases (empty defaults, large batches, boundary conditions)
 * - Integration scenarios (with batch defaults, various statuses)
 * - Data integrity and consistency tests
 */
@ExtendWith(MockitoExtension.class)
class BatchServiceImplTest {

    @Mock
    private BatchDao batchDao;

    @Mock
    private PayrollInputDao payrollInputDao;

    @InjectMocks
    private BatchServiceImpl batchService;

    private Long batchId;
    private List<Map<String, Object>> batchDetailsList;
    private List<Map<String, Object>> batchDefaultDetailsList;

    @BeforeEach
    void setUp() {
        batchId = 1482313L;

        // Setup batch details
        Map<String, Object> batchDetails = new HashMap<>();
        batchDetails.put("batchTotal", 76001.37);
        batchDetails.put("expectedTimecardCount", 86);
        batchDetails.put("isDeleted", 0);
        batchDetails.put("estimatedGross", 39521.19);
        batchDetails.put("projectLocationId", 448);
        batchDetails.put("workStartDate", "2025-06-29");
        batchDetails.put("Batchstatus", "Open");
        batchDetails.put("batchDescription", "Test Batch");
        batchDetails.put("projectId", 348);
        batchDetails.put("importFileReference", "test-uuid");

        batchDetailsList = new ArrayList<>();
        batchDetailsList.add(batchDetails);

        // Setup batch default details (empty for most tests)
        batchDefaultDetailsList = new ArrayList<>();
    }

    // ========== POSITIVE TEST CASES ==========

    @Test
    void test01_getBatchDetailsByBatchId_withValidBatchId_includesIngestedTimecardCount() throws Exception {
        // GIVEN
        Integer expectedIngestedCount = 86;
        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(1))).thenReturn(batchDetailsList);
        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(2))).thenReturn(batchDefaultDetailsList);
        when(payrollInputDao.getIngestedTimecardCountByBatchId(eq(batchId))).thenReturn(expectedIngestedCount);

        // WHEN
        Map<String, Object> result = batchService.getBatchDetailsByBatchId(batchId);

        // THEN
        assertThat(result).isNotNull();
        assertThat(result).containsKey("ingestedTimecardCount");
        assertThat(result.get("ingestedTimecardCount")).isEqualTo(expectedIngestedCount);
        assertThat(result).containsKey("expectedTimecardCount");
        assertThat(result).containsKey("batchTotal");

        verify(batchDao, times(1)).getBatchDetailsByBatchId(eq(batchId), eq(1));
        verify(batchDao, times(1)).getBatchDetailsByBatchId(eq(batchId), eq(2));
        verify(payrollInputDao, times(1)).getIngestedTimecardCountByBatchId(eq(batchId));
    }

    @Test
    void test02_getBatchDetailsByBatchId_withPartialIngestion_returnsCorrectCount() throws Exception {
        // GIVEN
        Integer expectedIngestedCount = 50; // Less than expectedTimecardCount (86)
        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(1))).thenReturn(batchDetailsList);
        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(2))).thenReturn(batchDefaultDetailsList);
        when(payrollInputDao.getIngestedTimecardCountByBatchId(eq(batchId))).thenReturn(expectedIngestedCount);

        // WHEN
        Map<String, Object> result = batchService.getBatchDetailsByBatchId(batchId);

        // THEN
        assertThat(result).isNotNull();
        assertThat(result.get("ingestedTimecardCount")).isEqualTo(expectedIngestedCount);
        assertThat(result.get("expectedTimecardCount")).isEqualTo(86);
        assertThat((Integer) result.get("ingestedTimecardCount"))
                .isLessThan((Integer) result.get("expectedTimecardCount"));
    }

    @Test
    void test03_getBatchDetailsByBatchId_withZeroIngestion_returnsZero() throws Exception {
        // GIVEN
        Integer expectedIngestedCount = 0;
        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(1))).thenReturn(batchDetailsList);
        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(2))).thenReturn(batchDefaultDetailsList);
        when(payrollInputDao.getIngestedTimecardCountByBatchId(eq(batchId))).thenReturn(expectedIngestedCount);

        // WHEN
        Map<String, Object> result = batchService.getBatchDetailsByBatchId(batchId);

        // THEN
        assertThat(result).isNotNull();
        assertThat(result.get("ingestedTimecardCount")).isEqualTo(0);
    }

    @Test
    void test04_getBatchDetailsByBatchId_withInvalidBatchId_returnsNull() throws Exception {
        // GIVEN
        Long invalidBatchId = 999999L;
        when(batchDao.getBatchDetailsByBatchId(eq(invalidBatchId), eq(1))).thenReturn(Collections.emptyList());

        // WHEN
        Map<String, Object> result = batchService.getBatchDetailsByBatchId(invalidBatchId);

        // THEN
        assertThat(result).isNull();
        verify(payrollInputDao, never()).getIngestedTimecardCountByBatchId(any());
    }

    @Test
    void test05_getBatchDetailsByBatchId_withBatchDefaults_includesAllFields() throws Exception {
        // GIVEN
        Integer expectedIngestedCount = 75;

        Map<String, Object> batchDefault = new HashMap<>();
        batchDefault.put("isNdbFlag", true);
        batchDefault.put("isWalkingMeal", false);
        batchDefault.put("isGraceMeal1", true);
        batchDefault.put("isGraceMeal2", false);
        batchDefault.put("isGraceWrap", true);

        batchDefaultDetailsList.add(batchDefault);

        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(1))).thenReturn(batchDetailsList);
        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(2))).thenReturn(batchDefaultDetailsList);
        when(payrollInputDao.getIngestedTimecardCountByBatchId(eq(batchId))).thenReturn(expectedIngestedCount);

        // WHEN
        Map<String, Object> result = batchService.getBatchDetailsByBatchId(batchId);

        // THEN
        assertThat(result).isNotNull();
        assertThat(result).containsKey("ingestedTimecardCount");
        assertThat(result).containsKey("batchDefaultDetails");
        assertThat(result.get("ingestedTimecardCount")).isEqualTo(expectedIngestedCount);
        assertThat(result.get("batchDefaultDetails")).isNotNull();

        @SuppressWarnings("unchecked")
        List<Map<String, Object>> defaults = (List<Map<String, Object>>) result.get("batchDefaultDetails");
        assertThat(defaults).isNotEmpty();
        assertThat(defaults.get(0).get("isNdbFlag")).isEqualTo(1);
        assertThat(defaults.get(0).get("isWalkingMeal")).isEqualTo(0);
    }

    @Test
    void test06_getBatchDetailsByBatchId_withLargeBatch_returnsCorrectCount() throws Exception {
        // GIVEN
        Integer expectedIngestedCount = 250;
        batchDetailsList.get(0).put("expectedTimecardCount", 250);

        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(1))).thenReturn(batchDetailsList);
        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(2))).thenReturn(batchDefaultDetailsList);
        when(payrollInputDao.getIngestedTimecardCountByBatchId(eq(batchId))).thenReturn(expectedIngestedCount);

        // WHEN
        Map<String, Object> result = batchService.getBatchDetailsByBatchId(batchId);

        // THEN
        assertThat(result).isNotNull();
        assertThat(result.get("ingestedTimecardCount")).isEqualTo(expectedIngestedCount);
        assertThat(result.get("expectedTimecardCount")).isEqualTo(250);
    }

    @Test
    void test07_getBatchDetailsByBatchId_doesNotAlterExistingFields() throws Exception {
        // GIVEN
        Integer expectedIngestedCount = 86;
        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(1))).thenReturn(batchDetailsList);
        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(2))).thenReturn(batchDefaultDetailsList);
        when(payrollInputDao.getIngestedTimecardCountByBatchId(eq(batchId))).thenReturn(expectedIngestedCount);

        // WHEN
        Map<String, Object> result = batchService.getBatchDetailsByBatchId(batchId);

        // THEN - Verify all original fields remain unchanged
        assertThat(result.get("batchTotal")).isEqualTo(76001.37);
        assertThat(result.get("expectedTimecardCount")).isEqualTo(86);
        assertThat(result.get("isDeleted")).isEqualTo(0);
        assertThat(result.get("estimatedGross")).isEqualTo(39521.19);
        assertThat(result.get("projectLocationId")).isEqualTo(448);
        assertThat(result.get("Batchstatus")).isEqualTo("Open");

        // And the new field is added
        assertThat(result.get("ingestedTimecardCount")).isEqualTo(expectedIngestedCount);
    }

    // ========== NEGATIVE TEST CASES ==========

    @Test
    void test08_getBatchDetailsByBatchId_withNullBatchId_returnsNull() throws Exception {
        // GIVEN
        Long nullBatchId = null;
        when(batchDao.getBatchDetailsByBatchId(eq(nullBatchId), eq(1))).thenReturn(Collections.emptyList());

        // WHEN
        Map<String, Object> result = batchService.getBatchDetailsByBatchId(nullBatchId);

        // THEN
        assertThat(result).isNull();
        verify(payrollInputDao, never()).getIngestedTimecardCountByBatchId(any());
    }

    @Test
    void test09_getBatchDetailsByBatchId_withEmptyBatchDetailsList_returnsNull() throws Exception {
        // GIVEN
        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(1))).thenReturn(Collections.emptyList());

        // WHEN
        Map<String, Object> result = batchService.getBatchDetailsByBatchId(batchId);

        // THEN
        assertThat(result).isNull();
        verify(payrollInputDao, never()).getIngestedTimecardCountByBatchId(any());
    }

    @Test
    void test10_getBatchDetailsByBatchId_withNullBatchDetailsList_returnsNull() throws Exception {
        // GIVEN
        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(1))).thenReturn(null);

        // WHEN
        Map<String, Object> result = batchService.getBatchDetailsByBatchId(batchId);

        // THEN
        assertThat(result).isNull();
        verify(payrollInputDao, never()).getIngestedTimecardCountByBatchId(any());
    }

    @Test
    void test11_getBatchDetailsByBatchId_withNegativeBatchId_handlesGracefully() throws Exception {
        // GIVEN
        Long negativeBatchId = -1L;
        when(batchDao.getBatchDetailsByBatchId(eq(negativeBatchId), eq(1))).thenReturn(Collections.emptyList());

        // WHEN
        Map<String, Object> result = batchService.getBatchDetailsByBatchId(negativeBatchId);

        // THEN
        assertThat(result).isNull();
    }

    @Test
    void test12_getBatchDetailsByBatchId_withZeroBatchId_handlesGracefully() throws Exception {
        // GIVEN
        Long zeroBatchId = 0L;
        when(batchDao.getBatchDetailsByBatchId(eq(zeroBatchId), eq(1))).thenReturn(Collections.emptyList());

        // WHEN
        Map<String, Object> result = batchService.getBatchDetailsByBatchId(zeroBatchId);

        // THEN
        assertThat(result).isNull();
    }

    // ========== EDGE CASES WITH BATCH DEFAULTS ==========

    @Test
    void test13_getBatchDetailsByBatchId_withNullBatchDefaults_setsToNull() throws Exception {
        // GIVEN
        Integer expectedIngestedCount = 50;
        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(1))).thenReturn(batchDetailsList);
        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(2))).thenReturn(null);
        when(payrollInputDao.getIngestedTimecardCountByBatchId(eq(batchId))).thenReturn(expectedIngestedCount);

        // WHEN
        Map<String, Object> result = batchService.getBatchDetailsByBatchId(batchId);

        // THEN
        assertThat(result).isNotNull();
        assertThat(result.get("batchDefaultDetails")).isNull();
        assertThat(result.get("ingestedTimecardCount")).isEqualTo(expectedIngestedCount);
    }

    @Test
    void test14_getBatchDetailsByBatchId_withEmptyBatchDefaults_setsToNull() throws Exception {
        // GIVEN
        Integer expectedIngestedCount = 75;
        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(1))).thenReturn(batchDetailsList);
        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(2))).thenReturn(Collections.emptyList());
        when(payrollInputDao.getIngestedTimecardCountByBatchId(eq(batchId))).thenReturn(expectedIngestedCount);

        // WHEN
        Map<String, Object> result = batchService.getBatchDetailsByBatchId(batchId);

        // THEN
        assertThat(result).isNotNull();
        assertThat(result.get("batchDefaultDetails")).isNull();
        assertThat(result.get("ingestedTimecardCount")).isEqualTo(expectedIngestedCount);
    }

    @Test
    void test15_getBatchDetailsByBatchId_withMultipleBatchDefaults_includesAll() throws Exception {
        // GIVEN
        Integer expectedIngestedCount = 60;

        Map<String, Object> default1 = new HashMap<>();
        default1.put("isNdbFlag", true);
        default1.put("isWalkingMeal", false);

        Map<String, Object> default2 = new HashMap<>();
        default2.put("isGraceMeal1", true);
        default2.put("isGraceMeal2", false);

        batchDefaultDetailsList.add(default1);
        batchDefaultDetailsList.add(default2);

        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(1))).thenReturn(batchDetailsList);
        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(2))).thenReturn(batchDefaultDetailsList);
        when(payrollInputDao.getIngestedTimecardCountByBatchId(eq(batchId))).thenReturn(expectedIngestedCount);

        // WHEN
        Map<String, Object> result = batchService.getBatchDetailsByBatchId(batchId);

        // THEN
        assertThat(result).isNotNull();
        @SuppressWarnings("unchecked")
        List<Map<String, Object>> defaults = (List<Map<String, Object>>) result.get("batchDefaultDetails");
        assertThat(defaults).hasSize(2);
        assertThat(result.get("ingestedTimecardCount")).isEqualTo(expectedIngestedCount);
    }

    // ========== BATCH STATUS SCENARIOS ==========

    @Test
    void test16_getBatchDetailsByBatchId_withOpenBatch_returnsCorrectData() throws Exception {
        // GIVEN
        batchDetailsList.get(0).put("Batchstatus", "Open");
        Integer expectedIngestedCount = 45;

        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(1))).thenReturn(batchDetailsList);
        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(2))).thenReturn(batchDefaultDetailsList);
        when(payrollInputDao.getIngestedTimecardCountByBatchId(eq(batchId))).thenReturn(expectedIngestedCount);

        // WHEN
        Map<String, Object> result = batchService.getBatchDetailsByBatchId(batchId);

        // THEN
        assertThat(result.get("Batchstatus")).isEqualTo("Open");
        assertThat(result.get("ingestedTimecardCount")).isEqualTo(expectedIngestedCount);
    }

    @Test
    void test17_getBatchDetailsByBatchId_withClosedBatch_returnsCorrectData() throws Exception {
        // GIVEN
        batchDetailsList.get(0).put("Batchstatus", "Closed");
        Integer expectedIngestedCount = 100;

        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(1))).thenReturn(batchDetailsList);
        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(2))).thenReturn(batchDefaultDetailsList);
        when(payrollInputDao.getIngestedTimecardCountByBatchId(eq(batchId))).thenReturn(expectedIngestedCount);

        // WHEN
        Map<String, Object> result = batchService.getBatchDetailsByBatchId(batchId);

        // THEN
        assertThat(result.get("Batchstatus")).isEqualTo("Closed");
        assertThat(result.get("ingestedTimecardCount")).isEqualTo(expectedIngestedCount);
    }

    @Test
    void test18_getBatchDetailsByBatchId_withInvoicedBatch_returnsCorrectData() throws Exception {
        // GIVEN
        batchDetailsList.get(0).put("Batchstatus", "Invoiced-cp");
        Integer expectedIngestedCount = 86;

        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(1))).thenReturn(batchDetailsList);
        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(2))).thenReturn(batchDefaultDetailsList);
        when(payrollInputDao.getIngestedTimecardCountByBatchId(eq(batchId))).thenReturn(expectedIngestedCount);

        // WHEN
        Map<String, Object> result = batchService.getBatchDetailsByBatchId(batchId);

        // THEN
        assertThat(result.get("Batchstatus")).isEqualTo("Invoiced-cp");
        assertThat(result.get("ingestedTimecardCount")).isEqualTo(expectedIngestedCount);
    }

    // ========== DATA INTEGRITY TESTS ==========

    @Test
    void test19_getBatchDetailsByBatchId_ingestedCountLessThanExpected_isValid() throws Exception {
        // GIVEN - Partial ingestion scenario
        batchDetailsList.get(0).put("expectedTimecardCount", 100);
        Integer expectedIngestedCount = 50; // Less than expected

        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(1))).thenReturn(batchDetailsList);
        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(2))).thenReturn(batchDefaultDetailsList);
        when(payrollInputDao.getIngestedTimecardCountByBatchId(eq(batchId))).thenReturn(expectedIngestedCount);

        // WHEN
        Map<String, Object> result = batchService.getBatchDetailsByBatchId(batchId);

        // THEN
        assertThat((Integer) result.get("ingestedTimecardCount")).isLessThan((Integer) result.get("expectedTimecardCount"));
    }

    @Test
    void test20_getBatchDetailsByBatchId_ingestedCountEqualsExpected_isValid() throws Exception {
        // GIVEN - Complete ingestion
        batchDetailsList.get(0).put("expectedTimecardCount", 86);
        Integer expectedIngestedCount = 86; // Same as expected

        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(1))).thenReturn(batchDetailsList);
        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(2))).thenReturn(batchDefaultDetailsList);
        when(payrollInputDao.getIngestedTimecardCountByBatchId(eq(batchId))).thenReturn(expectedIngestedCount);

        // WHEN
        Map<String, Object> result = batchService.getBatchDetailsByBatchId(batchId);

        // THEN
        assertThat(result.get("ingestedTimecardCount")).isEqualTo(result.get("expectedTimecardCount"));
    }

    @Test
    void test21_getBatchDetailsByBatchId_ingestedCountGreaterThanExpected_isValid() throws Exception {
        // GIVEN - More ingested than expected (edge case)
        batchDetailsList.get(0).put("expectedTimecardCount", 50);
        Integer expectedIngestedCount = 60; // More than expected

        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(1))).thenReturn(batchDetailsList);
        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(2))).thenReturn(batchDefaultDetailsList);
        when(payrollInputDao.getIngestedTimecardCountByBatchId(eq(batchId))).thenReturn(expectedIngestedCount);

        // WHEN
        Map<String, Object> result = batchService.getBatchDetailsByBatchId(batchId);

        // THEN
        assertThat((Integer) result.get("ingestedTimecardCount")).isGreaterThan((Integer) result.get("expectedTimecardCount"));
    }

    // ========== CONSISTENCY AND VERIFICATION TESTS ==========

    @Test
    void test22_getBatchDetailsByBatchId_callsDAOsInCorrectOrder() throws Exception {
        // GIVEN
        Integer expectedIngestedCount = 86;
        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(1))).thenReturn(batchDetailsList);
        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(2))).thenReturn(batchDefaultDetailsList);
        when(payrollInputDao.getIngestedTimecardCountByBatchId(eq(batchId))).thenReturn(expectedIngestedCount);

        // WHEN
        batchService.getBatchDetailsByBatchId(batchId);

        // THEN - Verify order of calls
        var inOrder = inOrder(batchDao, payrollInputDao);
        inOrder.verify(batchDao).getBatchDetailsByBatchId(eq(batchId), eq(1));
        inOrder.verify(batchDao).getBatchDetailsByBatchId(eq(batchId), eq(2));
        inOrder.verify(payrollInputDao).getIngestedTimecardCountByBatchId(eq(batchId));
    }

    @Test
    void test23_getBatchDetailsByBatchId_onlyCallsPayrollInputDaoWhenBatchDetailsExist() throws Exception {
        // GIVEN - Batch details don't exist
        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(1))).thenReturn(Collections.emptyList());

        // WHEN
        batchService.getBatchDetailsByBatchId(batchId);

        // THEN - PayrollInputDao should NOT be called
        verify(payrollInputDao, never()).getIngestedTimecardCountByBatchId(any());
    }

    @Test
    void test24_getBatchDetailsByBatchId_alwaysCallsBothBatchDaoMethods() throws Exception {
        // GIVEN
        Integer expectedIngestedCount = 86;
        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(1))).thenReturn(batchDetailsList);
        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(2))).thenReturn(batchDefaultDetailsList);
        when(payrollInputDao.getIngestedTimecardCountByBatchId(eq(batchId))).thenReturn(expectedIngestedCount);

        // WHEN
        batchService.getBatchDetailsByBatchId(batchId);

        // THEN
        verify(batchDao, times(1)).getBatchDetailsByBatchId(eq(batchId), eq(1));
        verify(batchDao, times(1)).getBatchDetailsByBatchId(eq(batchId), eq(2));
    }

    // ========== BOUNDARY VALUE TESTS ==========

    @Test
    void test25_getBatchDetailsByBatchId_withVerySmallBatchId_works() throws Exception {
        // GIVEN
        Long smallBatchId = 1L;
        Integer expectedIngestedCount = 5;
        when(batchDao.getBatchDetailsByBatchId(eq(smallBatchId), eq(1))).thenReturn(batchDetailsList);
        when(batchDao.getBatchDetailsByBatchId(eq(smallBatchId), eq(2))).thenReturn(batchDefaultDetailsList);
        when(payrollInputDao.getIngestedTimecardCountByBatchId(eq(smallBatchId))).thenReturn(expectedIngestedCount);

        // WHEN
        Map<String, Object> result = batchService.getBatchDetailsByBatchId(smallBatchId);

        // THEN
        assertThat(result).isNotNull();
        assertThat(result.get("ingestedTimecardCount")).isEqualTo(expectedIngestedCount);
    }

    @Test
    void test26_getBatchDetailsByBatchId_withVeryLargeBatchId_works() throws Exception {
        // GIVEN
        Long largeBatchId = 99999999L;
        Integer expectedIngestedCount = 1000;
        when(batchDao.getBatchDetailsByBatchId(eq(largeBatchId), eq(1))).thenReturn(batchDetailsList);
        when(batchDao.getBatchDetailsByBatchId(eq(largeBatchId), eq(2))).thenReturn(batchDefaultDetailsList);
        when(payrollInputDao.getIngestedTimecardCountByBatchId(eq(largeBatchId))).thenReturn(expectedIngestedCount);

        // WHEN
        Map<String, Object> result = batchService.getBatchDetailsByBatchId(largeBatchId);

        // THEN
        assertThat(result).isNotNull();
        assertThat(result.get("ingestedTimecardCount")).isEqualTo(expectedIngestedCount);
    }

    // ========== SPECIAL FIELD TESTS ==========

    @Test
    void test27_getBatchDetailsByBatchId_withNullImportFileReference_handlesGracefully() throws Exception {
        // GIVEN
        batchDetailsList.get(0).put("importFileReference", null);
        Integer expectedIngestedCount = 50;

        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(1))).thenReturn(batchDetailsList);
        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(2))).thenReturn(batchDefaultDetailsList);
        when(payrollInputDao.getIngestedTimecardCountByBatchId(eq(batchId))).thenReturn(expectedIngestedCount);

        // WHEN
        Map<String, Object> result = batchService.getBatchDetailsByBatchId(batchId);

        // THEN
        assertThat(result).isNotNull();
        assertThat(result.get("importFileReference")).isNull();
        assertThat(result.get("ingestedTimecardCount")).isEqualTo(expectedIngestedCount);
    }

    @Test
    void test28_getBatchDetailsByBatchId_withZeroBatchTotal_works() throws Exception {
        // GIVEN
        batchDetailsList.get(0).put("batchTotal", 0.0);
        Integer expectedIngestedCount = 0;

        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(1))).thenReturn(batchDetailsList);
        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(2))).thenReturn(batchDefaultDetailsList);
        when(payrollInputDao.getIngestedTimecardCountByBatchId(eq(batchId))).thenReturn(expectedIngestedCount);

        // WHEN
        Map<String, Object> result = batchService.getBatchDetailsByBatchId(batchId);

        // THEN
        assertThat(result).isNotNull();
        assertThat(result.get("batchTotal")).isEqualTo(0.0);
        assertThat(result.get("ingestedTimecardCount")).isEqualTo(0);
    }

    @Test
    void test29_getBatchDetailsByBatchId_withIsDeletedFlag_works() throws Exception {
        // GIVEN
        batchDetailsList.get(0).put("isDeleted", 1);
        Integer expectedIngestedCount = 0;

        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(1))).thenReturn(batchDetailsList);
        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(2))).thenReturn(batchDefaultDetailsList);
        when(payrollInputDao.getIngestedTimecardCountByBatchId(eq(batchId))).thenReturn(expectedIngestedCount);

        // WHEN
        Map<String, Object> result = batchService.getBatchDetailsByBatchId(batchId);

        // THEN
        assertThat(result).isNotNull();
        assertThat(result.get("isDeleted")).isEqualTo(1);
        assertThat(result.get("ingestedTimecardCount")).isEqualTo(0);
    }

    @Test
    void test30_getBatchDetailsByBatchId_returnsMapWithCorrectTypes() throws Exception {
        // GIVEN
        Integer expectedIngestedCount = 86;
        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(1))).thenReturn(batchDetailsList);
        when(batchDao.getBatchDetailsByBatchId(eq(batchId), eq(2))).thenReturn(batchDefaultDetailsList);
        when(payrollInputDao.getIngestedTimecardCountByBatchId(eq(batchId))).thenReturn(expectedIngestedCount);

        // WHEN
        Map<String, Object> result = batchService.getBatchDetailsByBatchId(batchId);

        // THEN
        assertThat(result).isInstanceOf(Map.class);
        assertThat(result.get("ingestedTimecardCount")).isInstanceOf(Integer.class);
        assertThat(result.get("expectedTimecardCount")).isInstanceOf(Integer.class);
        assertThat(result.get("projectId")).isInstanceOf(Integer.class);
    }
}

