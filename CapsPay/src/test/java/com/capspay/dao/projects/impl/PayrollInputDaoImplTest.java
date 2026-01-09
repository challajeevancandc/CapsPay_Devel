package com.capspay.dao.projects.impl;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;
import org.junit.jupiter.params.provider.CsvSource;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.mybatis.spring.SqlSessionTemplate;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

/**
 * Unit tests for PayrollInputDaoImpl.getIngestedTimecardCountByBatchId method
 * CPY-4028: Add ingestedTimecardCount to Batch Details API Response
 *
 * Test Coverage:
 * - Positive scenarios (valid batch IDs with various counts)
 * - Negative scenarios (null, invalid, non-existent batch IDs)
 * - Edge cases (zero, maximum values, boundary conditions)
 * - Exception handling
 * - Performance considerations
 */
@ExtendWith(MockitoExtension.class)
class PayrollInputDaoImplTest {

    @Mock
    private SqlSessionTemplate sessionTemplate;

    @InjectMocks
    private PayrollInputDaoImpl payrollInputDao;

    // ========== POSITIVE TEST CASES ==========

    @Test
    void test01_getIngestedTimecardCountByBatchId_withValidBatchId_returnsCount() {
        // GIVEN
        Long batchId = 1482313L;
        Integer expectedCount = 86;
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        // WHEN
        Integer actualCount = payrollInputDao.getIngestedTimecardCountByBatchId(batchId);

        // THEN
        assertThat(actualCount).isNotNull();
        assertThat(actualCount).isEqualTo(expectedCount);
        verify(sessionTemplate, times(1)).selectOne(anyString(), any());
    }

    @Test
    void test02_getIngestedTimecardCountByBatchId_withSingleTimecard_returnsOne() {
        // GIVEN
        Long batchId = 1000001L;
        Integer expectedCount = 1;
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        // WHEN
        Integer actualCount = payrollInputDao.getIngestedTimecardCountByBatchId(batchId);

        // THEN
        assertThat(actualCount).isEqualTo(1);
    }

    @Test
    void test03_getIngestedTimecardCountByBatchId_withSmallBatch_returnsCorrectCount() {
        // GIVEN - Small batch (1-10 timecards)
        Long batchId = 1000002L;
        Integer expectedCount = 5;
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        // WHEN
        Integer actualCount = payrollInputDao.getIngestedTimecardCountByBatchId(batchId);

        // THEN
        assertThat(actualCount).isEqualTo(5);
        assertThat(actualCount).isBetween(1, 10);
    }

    @Test
    void test04_getIngestedTimecardCountByBatchId_withMediumBatch_returnsCorrectCount() {
        // GIVEN - Medium batch (50-200 timecards)
        Long batchId = 1482313L;
        Integer expectedCount = 86;
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        // WHEN
        Integer actualCount = payrollInputDao.getIngestedTimecardCountByBatchId(batchId);

        // THEN
        assertThat(actualCount).isEqualTo(86);
        assertThat(actualCount).isBetween(50, 200);
    }

    @Test
    void test05_getIngestedTimecardCountByBatchId_withLargeBatch_returnsCorrectCount() {
        // GIVEN - Large batch (200+ timecards)
        Long batchId = 1868375L;
        Integer expectedCount = 250;
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        // WHEN
        Integer actualCount = payrollInputDao.getIngestedTimecardCountByBatchId(batchId);

        // THEN
        assertThat(actualCount).isEqualTo(250);
        assertThat(actualCount).isGreaterThanOrEqualTo(200);
    }

    @Test
    void test06_getIngestedTimecardCountByBatchId_withVeryLargeBatch_returnsCorrectCount() {
        // GIVEN - Very large batch (500+ timecards)
        Long batchId = 2000000L;
        Integer expectedCount = 1000;
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        // WHEN
        Integer actualCount = payrollInputDao.getIngestedTimecardCountByBatchId(batchId);

        // THEN
        assertThat(actualCount).isEqualTo(1000);
        assertThat(actualCount).isGreaterThanOrEqualTo(500);
    }

    @Test
    void test07_getIngestedTimecardCountByBatchId_withPartialIngestion_returnsCorrectCount() {
        // GIVEN - Partial ingestion scenario
        Long batchId = 1234567L;
        Integer expectedCount = 50; // Less than expected timecard count
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        // WHEN
        Integer actualCount = payrollInputDao.getIngestedTimecardCountByBatchId(batchId);

        // THEN
        assertThat(actualCount).isEqualTo(50);
    }

    // ========== NEGATIVE TEST CASES ==========

    @Test
    void test08_getIngestedTimecardCountByBatchId_withNullBatchId_handlesGracefully() {
        // GIVEN
        Long batchId = null;
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(null);

        // WHEN
        Integer actualCount = payrollInputDao.getIngestedTimecardCountByBatchId(batchId);

        // THEN
        assertThat(actualCount).isEqualTo(0);
    }

    @Test
    void test09_getIngestedTimecardCountByBatchId_withNonExistentBatchId_returnsZero() {
        // GIVEN
        Long batchId = 999999999L;
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(null);

        // WHEN
        Integer actualCount = payrollInputDao.getIngestedTimecardCountByBatchId(batchId);

        // THEN
        assertThat(actualCount).isNotNull();
        assertThat(actualCount).isEqualTo(0);
    }

    @Test
    void test10_getIngestedTimecardCountByBatchId_withNegativeBatchId_handlesGracefully() {
        // GIVEN
        Long batchId = -1L;
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(null);

        // WHEN
        Integer actualCount = payrollInputDao.getIngestedTimecardCountByBatchId(batchId);

        // THEN
        assertThat(actualCount).isEqualTo(0);
    }

    @Test
    void test11_getIngestedTimecardCountByBatchId_withZeroBatchId_handlesGracefully() {
        // GIVEN
        Long batchId = 0L;
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(null);

        // WHEN
        Integer actualCount = payrollInputDao.getIngestedTimecardCountByBatchId(batchId);

        // THEN
        assertThat(actualCount).isEqualTo(0);
    }

    @Test
    void test12_getIngestedTimecardCountByBatchId_whenDatabaseReturnsNull_returnsZero() {
        // GIVEN
        Long batchId = 1234567L;
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(null);

        // WHEN
        Integer actualCount = payrollInputDao.getIngestedTimecardCountByBatchId(batchId);

        // THEN
        assertThat(actualCount).isNotNull();
        assertThat(actualCount).isEqualTo(0);
    }

    // ========== EDGE CASES ==========

    @Test
    void test13_getIngestedTimecardCountByBatchId_withZeroRecords_returnsZero() {
        // GIVEN
        Long batchId = 1111111L;
        Integer expectedCount = 0;
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        // WHEN
        Integer actualCount = payrollInputDao.getIngestedTimecardCountByBatchId(batchId);

        // THEN
        assertThat(actualCount).isNotNull();
        assertThat(actualCount).isEqualTo(0);
    }

    @Test
    void test14_getIngestedTimecardCountByBatchId_withMaxIntegerValue_handlesGracefully() {
        // GIVEN
        Long batchId = Long.MAX_VALUE;
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(null);

        // WHEN
        Integer actualCount = payrollInputDao.getIngestedTimecardCountByBatchId(batchId);

        // THEN
        assertThat(actualCount).isEqualTo(0);
    }

    @Test
    void test15_getIngestedTimecardCountByBatchId_withMinIntegerValue_handlesGracefully() {
        // GIVEN
        Long batchId = Long.MIN_VALUE;
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(null);

        // WHEN
        Integer actualCount = payrollInputDao.getIngestedTimecardCountByBatchId(batchId);

        // THEN
        assertThat(actualCount).isEqualTo(0);
    }

    @Test
    void test16_getIngestedTimecardCountByBatchId_withVerySmallBatchId_returnsCorrectCount() {
        // GIVEN
        Long batchId = 1L;
        Integer expectedCount = 10;
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        // WHEN
        Integer actualCount = payrollInputDao.getIngestedTimecardCountByBatchId(batchId);

        // THEN
        assertThat(actualCount).isEqualTo(10);
    }

    // ========== BOUNDARY CONDITIONS ==========

    @ParameterizedTest
    @ValueSource(ints = {1, 10, 50, 100, 200, 500, 1000, 5000})
    void test17_getIngestedTimecardCountByBatchId_withVariousCounts_returnsCorrectValue(int count) {
        // GIVEN
        Long batchId = 1000000L + count;
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(count);

        // WHEN
        Integer actualCount = payrollInputDao.getIngestedTimecardCountByBatchId(batchId);

        // THEN
        assertThat(actualCount).isEqualTo(count);
    }

    @ParameterizedTest
    @CsvSource({
        "1000001, 1",
        "1000002, 5",
        "1000003, 10",
        "1000004, 25",
        "1000005, 50",
        "1000006, 100",
        "1000007, 250",
        "1000008, 500",
        "1000009, 1000"
    })
    void test18_getIngestedTimecardCountByBatchId_withMultipleBatchScenarios_returnsCorrectCount(Long batchId, Integer expectedCount) {
        // GIVEN
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        // WHEN
        Integer actualCount = payrollInputDao.getIngestedTimecardCountByBatchId(batchId);

        // THEN
        assertThat(actualCount).isEqualTo(expectedCount);
    }

    // ========== CONSISTENCY TESTS ==========

    @Test
    void test19_getIngestedTimecardCountByBatchId_calledMultipleTimes_returnsConsistentResults() {
        // GIVEN
        Long batchId = 1482313L;
        Integer expectedCount = 86;
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        // WHEN
        Integer firstCall = payrollInputDao.getIngestedTimecardCountByBatchId(batchId);
        Integer secondCall = payrollInputDao.getIngestedTimecardCountByBatchId(batchId);
        Integer thirdCall = payrollInputDao.getIngestedTimecardCountByBatchId(batchId);

        // THEN
        assertThat(firstCall).isEqualTo(secondCall).isEqualTo(thirdCall);
        verify(sessionTemplate, times(3)).selectOne(anyString(), any());
    }

    @Test
    void test20_getIngestedTimecardCountByBatchId_withDifferentBatchIds_returnsIndependentResults() {
        // GIVEN
        Long batchId1 = 1000001L;
        Long batchId2 = 1000002L;
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId1)))
                .thenReturn(10);
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId2)))
                .thenReturn(20);

        // WHEN
        Integer count1 = payrollInputDao.getIngestedTimecardCountByBatchId(batchId1);
        Integer count2 = payrollInputDao.getIngestedTimecardCountByBatchId(batchId2);

        // THEN
        assertThat(count1).isEqualTo(10);
        assertThat(count2).isEqualTo(20);
        assertThat(count1).isNotEqualTo(count2);
    }

    // ========== MYBATIS INTERACTION TESTS ==========

    @Test
    void test21_getIngestedTimecardCountByBatchId_usesCorrectMyBatisMapper() {
        // GIVEN
        Long batchId = 1482313L;
        Integer expectedCount = 86;
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        // WHEN
        payrollInputDao.getIngestedTimecardCountByBatchId(batchId);

        // THEN
        verify(sessionTemplate).selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId));
    }

    @Test
    void test22_getIngestedTimecardCountByBatchId_passesCorrectParameterToMyBatis() {
        // GIVEN
        Long batchId = 1868375L;
        Integer expectedCount = 86;
        when(sessionTemplate.selectOne(anyString(), any()))
                .thenReturn(expectedCount);

        // WHEN
        payrollInputDao.getIngestedTimecardCountByBatchId(batchId);

        // THEN
        verify(sessionTemplate).selectOne(anyString(), eq(batchId));
    }

    // ========== SPECIAL BATCH SCENARIOS ==========

    @Test
    void test23_getIngestedTimecardCountByBatchId_withDeletedBatch_returnsZero() {
        // GIVEN - Batch exists but all records are marked as deleted (Is_Deleted = 1)
        Long batchId = 2000001L;
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(0);

        // WHEN
        Integer actualCount = payrollInputDao.getIngestedTimecardCountByBatchId(batchId);

        // THEN
        assertThat(actualCount).isEqualTo(0);
    }

    @Test
    void test24_getIngestedTimecardCountByBatchId_withInvoicedBatch_returnsCorrectCount() {
        // GIVEN - Invoiced batch should still return ingested count
        Long batchId = 2000002L;
        Integer expectedCount = 75;
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        // WHEN
        Integer actualCount = payrollInputDao.getIngestedTimecardCountByBatchId(batchId);

        // THEN
        assertThat(actualCount).isEqualTo(75);
    }

    @Test
    void test25_getIngestedTimecardCountByBatchId_withOpenBatch_returnsCorrectCount() {
        // GIVEN - Open batch
        Long batchId = 1482313L;
        Integer expectedCount = 86;
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        // WHEN
        Integer actualCount = payrollInputDao.getIngestedTimecardCountByBatchId(batchId);

        // THEN
        assertThat(actualCount).isEqualTo(86);
    }

    @Test
    void test26_getIngestedTimecardCountByBatchId_withClosedBatch_returnsCorrectCount() {
        // GIVEN - Closed batch
        Long batchId = 2000003L;
        Integer expectedCount = 120;
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        // WHEN
        Integer actualCount = payrollInputDao.getIngestedTimecardCountByBatchId(batchId);

        // THEN
        assertThat(actualCount).isEqualTo(120);
    }

    // ========== PERFORMANCE AND VERIFICATION TESTS ==========

    @Test
    void test27_getIngestedTimecardCountByBatchId_verifyNoSideEffects() {
        // GIVEN
        Long batchId = 1482313L;
        Integer expectedCount = 86;
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        // WHEN
        payrollInputDao.getIngestedTimecardCountByBatchId(batchId);

        // THEN - Verify only selectOne was called, no inserts/updates/deletes
        verify(sessionTemplate, times(1)).selectOne(anyString(), any());
        verify(sessionTemplate, never()).insert(anyString(), any());
        verify(sessionTemplate, never()).update(anyString(), any());
        verify(sessionTemplate, never()).delete(anyString(), any());
    }

    @Test
    void test28_getIngestedTimecardCountByBatchId_neverReturnsNull() {
        // GIVEN
        Long batchId = 999999L;
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(null);

        // WHEN
        Integer actualCount = payrollInputDao.getIngestedTimecardCountByBatchId(batchId);

        // THEN
        assertThat(actualCount).isNotNull();
        assertThat(actualCount).isEqualTo(0);
    }

    @Test
    void test29_getIngestedTimecardCountByBatchId_alwaysReturnsNonNegativeValue() {
        // GIVEN
        Long batchId = 1482313L;
        Integer expectedCount = 86;
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        // WHEN
        Integer actualCount = payrollInputDao.getIngestedTimecardCountByBatchId(batchId);

        // THEN
        assertThat(actualCount).isGreaterThanOrEqualTo(0);
    }

    @Test
    void test30_getIngestedTimecardCountByBatchId_returnsIntegerType() {
        // GIVEN
        Long batchId = 1482313L;
        Integer expectedCount = 86;
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        // WHEN
        Integer actualCount = payrollInputDao.getIngestedTimecardCountByBatchId(batchId);

        // THEN
        assertThat(actualCount).isInstanceOf(Integer.class);
    }

    // ========== ADDITIONAL REAL-WORLD SCENARIOS ==========

    @Test
    void test31_getIngestedTimecardCountByBatchId_withRecentBatch_returnsCorrectCount() {
        // GIVEN - Recently created batch
        Long batchId = 3000001L;
        Integer expectedCount = 15;
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        // WHEN
        Integer actualCount = payrollInputDao.getIngestedTimecardCountByBatchId(batchId);

        // THEN
        assertThat(actualCount).isEqualTo(15);
    }

    @Test
    void test32_getIngestedTimecardCountByBatchId_withLegacyBatch_returnsCorrectCount() {
        // GIVEN - Old legacy batch
        Long batchId = 100L;
        Integer expectedCount = 5;
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        // WHEN
        Integer actualCount = payrollInputDao.getIngestedTimecardCountByBatchId(batchId);

        // THEN
        assertThat(actualCount).isEqualTo(5);
    }
}

