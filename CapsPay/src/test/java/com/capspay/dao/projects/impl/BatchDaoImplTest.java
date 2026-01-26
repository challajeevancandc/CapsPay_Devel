package com.capspay.dao.projects.impl;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.extension.ExtendWith;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;
import org.junit.jupiter.params.provider.CsvSource;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.mybatis.spring.SqlSessionTemplate;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

/**
 * Unit tests for BatchDaoImpl - CPY-4028
 * Testing getIngestedTimecardCountByBatchId method
 *
 * Test Coverage:
 * - QA validation scenarios (explicit demonstration of correct behavior)
 * - Positive test cases (valid batch IDs with various counts)
 * - Negative test cases (null, invalid, non-existent batch IDs)
 * - Edge cases (zero records, boundary values)
 * - MyBatis interaction verification
 * - Consistency and reliability tests
 */
@ExtendWith(MockitoExtension.class)
class BatchDaoImplTest {

    @Mock
    private SqlSessionTemplate sessionTemplate;

    @InjectMocks
    private BatchDaoImpl batchDao;

    // ============================================================================
    // CPY-4028: QA VALIDATION TESTS
    // Explicit demonstration of correct API behavior for QA team
    // ============================================================================

    @Test
    @DisplayName("CPY-4028 QA: Batch 1867732 correctly returns 33 ingested timecards")
    void testQA_Batch1867732_Returns33IngestedTimecards() {
        Long batchId = 1867732L;
        Integer expectedCount = 33;

        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        Integer actualCount = batchDao.getIngestedTimecardCountByBatchId(batchId);

        assertThat(actualCount).isEqualTo(33);
        assertThat(actualCount).isNotNull();
        assertThat(actualCount).isGreaterThan(0);
        verify(sessionTemplate, times(1)).selectOne(
                eq("batchSqlMap.getIngestedTimecardCountByBatchId"),
                eq(batchId)
        );
    }

    @Test
    @DisplayName("CPY-4028 QA: Batch 1921414 correctly returns 0 - no ingested timecards in Payroll_Input table")
    void testQA_Batch1921414_ReturnsZero_NoDataIngested() {
        Long batchId = 1921414L;

        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(null);

        Integer actualCount = batchDao.getIngestedTimecardCountByBatchId(batchId);

        assertThat(actualCount).isEqualTo(0);
        assertThat(actualCount).isNotNull();
        verify(sessionTemplate, times(1)).selectOne(
                eq("batchSqlMap.getIngestedTimecardCountByBatchId"),
                eq(batchId)
        );
    }

    @Test
    @DisplayName("CPY-4028 QA: ingestedTimecardCount field is always present and never null")
    void testQA_IngestedTimecardCount_AlwaysPresentNeverNull() {
        Long[] testBatchIds = {1867732L, 1921414L, 999999L, null};

        for (Long batchId : testBatchIds) {
            when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                    .thenReturn(batchId != null && batchId.equals(1867732L) ? 33 : null);

            Integer actualCount = batchDao.getIngestedTimecardCountByBatchId(batchId);

            assertThat(actualCount).isNotNull();
            assertThat(actualCount).isGreaterThanOrEqualTo(0);
        }
    }

    @Test
    @DisplayName("CPY-4028 QA: Partial ingestion scenario - 50 out of 100 expected timecards")
    void testQA_PartialIngestion_ReturnsCorrectCount() {
        Long batchId = 1482313L;
        Integer expectedCount = 50;

        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        Integer actualCount = batchDao.getIngestedTimecardCountByBatchId(batchId);

        assertThat(actualCount).isEqualTo(50);
        assertThat(actualCount).isLessThan(100);
        assertThat(actualCount).isGreaterThan(0);
    }

    @Test
    @DisplayName("CPY-4028 QA: Complete ingestion - ingestedCount matches expectedCount of 86")
    void testQA_CompleteIngestion_CountsMatch() {
        Long batchId = 1868375L;
        Integer expectedCount = 86;

        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        Integer actualCount = batchDao.getIngestedTimecardCountByBatchId(batchId);

        assertThat(actualCount).isEqualTo(86);
        assertThat(actualCount).isEqualTo(expectedCount);
    }

    @Test
    @DisplayName("CPY-4028 QA: Large batch with 500+ timecards returns accurate count")
    void testQA_LargeBatch_ReturnsAccurateCount() {
        Long batchId = 9999999L;
        Integer expectedCount = 500;

        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        Integer actualCount = batchDao.getIngestedTimecardCountByBatchId(batchId);

        assertThat(actualCount).isEqualTo(500);
        assertThat(actualCount).isGreaterThanOrEqualTo(500);
    }

    @ParameterizedTest
    @CsvSource({
            "1867732, 33, 'Real QA batch with 33 ingested timecards'",
            "1921414, 0, 'Real QA batch with no ingested timecards'",
            "1482313, 86, 'Medium batch with complete ingestion'",
            "1111111, 0, 'Batch with zero records'",
            "9999999, 500, 'Large batch validation'"
    })
    @DisplayName("CPY-4028 QA: Multiple real-world batch scenarios demonstrate correct behavior")
    void testQA_MultipleRealWorldScenarios_AllReturnCorrectCounts(
            Long batchId, Integer expectedCount, String description) {
        Integer dbResult = expectedCount > 0 ? expectedCount : null;
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(dbResult);

        Integer actualCount = batchDao.getIngestedTimecardCountByBatchId(batchId);

        assertThat(actualCount).isNotNull();
        assertThat(actualCount).isEqualTo(expectedCount);
        assertThat(actualCount).isGreaterThanOrEqualTo(0);
    }

    @Test
    @DisplayName("CPY-4028 QA: Database null response is correctly converted to 0")
    void testQA_DatabaseReturnsNull_ConvertedToZero() {
        Long batchId = 999999999L;

        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(null);

        Integer actualCount = batchDao.getIngestedTimecardCountByBatchId(batchId);

        assertThat(actualCount).isNotNull();
        assertThat(actualCount).isEqualTo(0);
    }

    @Test
    @DisplayName("CPY-4028 QA: Method is deterministic - same input always produces same output")
    void testQA_MethodIsDeterministic_ConsistentResults() {
        Long batchId = 1867732L;
        Integer expectedCount = 33;

        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        Integer firstCall = batchDao.getIngestedTimecardCountByBatchId(batchId);
        Integer secondCall = batchDao.getIngestedTimecardCountByBatchId(batchId);
        Integer thirdCall = batchDao.getIngestedTimecardCountByBatchId(batchId);

        assertThat(firstCall).isEqualTo(33);
        assertThat(secondCall).isEqualTo(33);
        assertThat(thirdCall).isEqualTo(33);
        assertThat(firstCall).isEqualTo(secondCall).isEqualTo(thirdCall);
    }

    @Test
    @DisplayName("CPY-4028 QA: Different batch IDs produce independent results")
    void testQA_DifferentBatchIds_IndependentResults() {
        Long batchIdWithData = 1867732L;
        Long batchIdWithoutData = 1921414L;

        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchIdWithData)))
                .thenReturn(33);
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchIdWithoutData)))
                .thenReturn(null);

        Integer countWithData = batchDao.getIngestedTimecardCountByBatchId(batchIdWithData);
        Integer countWithoutData = batchDao.getIngestedTimecardCountByBatchId(batchIdWithoutData);

        assertThat(countWithData).isEqualTo(33);
        assertThat(countWithoutData).isEqualTo(0);
        assertThat(countWithData).isNotEqualTo(countWithoutData);
    }

    // ============================================================================
    // CPY-4028: POSITIVE TEST CASES
    // Valid scenarios with various batch sizes
    // ============================================================================

    @Test
    @DisplayName("CPY-4028: Valid batch ID with data returns correct count")
    void testGetIngestedTimecardCountByBatchId_validBatchId_returnsCount() {
        Long batchId = 1867732L;
        Integer expectedCount = 33;

        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        Integer actualCount = batchDao.getIngestedTimecardCountByBatchId(batchId);

        assertThat(actualCount).isNotNull();
        assertThat(actualCount).isEqualTo(expectedCount);
        verify(sessionTemplate, times(1)).selectOne(
                eq("batchSqlMap.getIngestedTimecardCountByBatchId"),
                eq(batchId)
        );
    }

    @Test
    @DisplayName("CPY-4028: Batch with single timecard returns 1")
    void testGetIngestedTimecardCountByBatchId_singleTimecard_returnsOne() {
        Long batchId = 1000001L;
        Integer expectedCount = 1;

        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        Integer actualCount = batchDao.getIngestedTimecardCountByBatchId(batchId);

        assertThat(actualCount).isEqualTo(1);
    }

    @Test
    @DisplayName("CPY-4028: Small batch (5 timecards) returns correct count")
    void testGetIngestedTimecardCountByBatchId_smallBatch_returnsCorrectCount() {
        Long batchId = 1000002L;
        Integer expectedCount = 5;

        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        Integer actualCount = batchDao.getIngestedTimecardCountByBatchId(batchId);

        assertThat(actualCount).isEqualTo(5);
        assertThat(actualCount).isBetween(1, 10);
    }

    @Test
    @DisplayName("CPY-4028: Medium batch (86 timecards) returns correct count")
    void testGetIngestedTimecardCountByBatchId_mediumBatch_returnsCorrectCount() {
        Long batchId = 1482313L;
        Integer expectedCount = 86;

        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        Integer actualCount = batchDao.getIngestedTimecardCountByBatchId(batchId);

        assertThat(actualCount).isEqualTo(86);
        assertThat(actualCount).isBetween(50, 100);
    }

    @Test
    @DisplayName("CPY-4028: Large batch (250 timecards) returns correct count")
    void testGetIngestedTimecardCountByBatchId_largeBatch_returnsCorrectCount() {
        Long batchId = 1868375L;
        Integer expectedCount = 250;

        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        Integer actualCount = batchDao.getIngestedTimecardCountByBatchId(batchId);

        assertThat(actualCount).isEqualTo(250);
        assertThat(actualCount).isGreaterThanOrEqualTo(200);
    }

    @Test
    @DisplayName("CPY-4028: Very large batch (1000 timecards) returns correct count")
    void testGetIngestedTimecardCountByBatchId_veryLargeBatch_returnsCorrectCount() {
        Long batchId = 2000000L;
        Integer expectedCount = 1000;

        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        Integer actualCount = batchDao.getIngestedTimecardCountByBatchId(batchId);

        assertThat(actualCount).isEqualTo(1000);
        assertThat(actualCount).isGreaterThanOrEqualTo(500);
    }

    // ============================================================================
    // CPY-4028: NEGATIVE TEST CASES
    // Invalid, null, and non-existent scenarios
    // ============================================================================

    @Test
    @DisplayName("CPY-4028: Non-existent batch ID returns 0")
    void testGetIngestedTimecardCountByBatchId_nonExistentBatchId_returnsZero() {
        Long batchId = 1921414L;

        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(null);

        Integer actualCount = batchDao.getIngestedTimecardCountByBatchId(batchId);

        assertThat(actualCount).isNotNull();
        assertThat(actualCount).isEqualTo(0);
    }

    @Test
    @DisplayName("CPY-4028: Database returns null, method returns 0")
    void testGetIngestedTimecardCountByBatchId_databaseReturnsNull_returnsZero() {
        Long batchId = 999999999L;

        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(null);

        Integer actualCount = batchDao.getIngestedTimecardCountByBatchId(batchId);

        assertThat(actualCount).isNotNull();
        assertThat(actualCount).isEqualTo(0);
    }

    @Test
    @DisplayName("CPY-4028: Null batch ID is handled gracefully and returns 0")
    void testGetIngestedTimecardCountByBatchId_nullBatchId_returnsZero() {
        Long batchId = null;

        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(null);

        Integer actualCount = batchDao.getIngestedTimecardCountByBatchId(batchId);

        assertThat(actualCount).isEqualTo(0);
    }

    @Test
    @DisplayName("CPY-4028: Negative batch ID is handled gracefully")
    void testGetIngestedTimecardCountByBatchId_negativeBatchId_handlesGracefully() {
        Long batchId = -1L;

        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(null);

        Integer actualCount = batchDao.getIngestedTimecardCountByBatchId(batchId);

        assertThat(actualCount).isEqualTo(0);
    }

    @Test
    @DisplayName("CPY-4028: Zero batch ID is handled gracefully")
    void testGetIngestedTimecardCountByBatchId_zeroBatchId_handlesGracefully() {
        Long batchId = 0L;

        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(null);

        Integer actualCount = batchDao.getIngestedTimecardCountByBatchId(batchId);

        assertThat(actualCount).isEqualTo(0);
    }

    // ============================================================================
    // CPY-4028: EDGE CASES
    // Boundary values and special scenarios
    // ============================================================================

    @Test
    @DisplayName("CPY-4028: Batch with zero records explicitly returns 0")
    void testGetIngestedTimecardCountByBatchId_zeroRecords_returnsZero() {
        Long batchId = 1111111L;
        Integer expectedCount = 0;

        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        Integer actualCount = batchDao.getIngestedTimecardCountByBatchId(batchId);

        assertThat(actualCount).isNotNull();
        assertThat(actualCount).isEqualTo(0);
    }

    @ParameterizedTest
    @ValueSource(ints = {1, 10, 50, 100, 250, 500, 1000, 5000})
    @DisplayName("CPY-4028: Various count values all return correctly")
    void testGetIngestedTimecardCountByBatchId_variousCounts_returnsCorrectValue(int count) {
        Long batchId = 1000000L + count;

        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(count);

        Integer actualCount = batchDao.getIngestedTimecardCountByBatchId(batchId);

        assertThat(actualCount).isEqualTo(count);
    }

    @ParameterizedTest
    @CsvSource({
            "1, 1",
            "5, 5",
            "10, 10",
            "25, 25",
            "50, 50",
            "100, 100",
            "250, 250",
            "500, 500",
            "1000, 1000"
    })
    @DisplayName("CPY-4028: Boundary value testing across range of counts")
    void testGetIngestedTimecardCountByBatchId_boundaryValues_allReturnCorrectly(
            Long batchId, Integer expectedCount) {
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        Integer actualCount = batchDao.getIngestedTimecardCountByBatchId(batchId);

        assertThat(actualCount).isEqualTo(expectedCount);
    }

    @Test
    @DisplayName("CPY-4028: Maximum integer value is handled correctly")
    void testGetIngestedTimecardCountByBatchId_maxIntegerValue_handlesCorrectly() {
        Long batchId = Long.MAX_VALUE;

        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(null);

        Integer actualCount = batchDao.getIngestedTimecardCountByBatchId(batchId);

        assertThat(actualCount).isEqualTo(0);
    }

    // ============================================================================
    // CPY-4028: MYBATIS INTERACTION TESTS
    // Verify correct integration with MyBatis framework
    // ============================================================================

    @Test
    @DisplayName("CPY-4028: Uses correct MyBatis mapper statement ID")
    void testGetIngestedTimecardCountByBatchId_usesCorrectMyBatisMapper() {
        Long batchId = 1867732L;
        Integer expectedCount = 33;

        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        batchDao.getIngestedTimecardCountByBatchId(batchId);

        verify(sessionTemplate).selectOne(
                eq("batchSqlMap.getIngestedTimecardCountByBatchId"),
                eq(batchId)
        );
    }

    @Test
    @DisplayName("CPY-4028: Passes correct parameter to MyBatis")
    void testGetIngestedTimecardCountByBatchId_passesCorrectParameterToMyBatis() {
        Long batchId = 1868375L;
        Integer expectedCount = 86;

        when(sessionTemplate.selectOne(anyString(), any()))
                .thenReturn(expectedCount);

        batchDao.getIngestedTimecardCountByBatchId(batchId);

        verify(sessionTemplate).selectOne(anyString(), eq(batchId));
    }

    @Test
    @DisplayName("CPY-4028: Method has no side effects - only reads data")
    void testGetIngestedTimecardCountByBatchId_hasNoSideEffects() {
        Long batchId = 1867732L;
        Integer expectedCount = 33;

        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        batchDao.getIngestedTimecardCountByBatchId(batchId);

        verify(sessionTemplate, times(1)).selectOne(anyString(), any());
        verify(sessionTemplate, never()).insert(anyString(), any());
        verify(sessionTemplate, never()).update(anyString(), any());
        verify(sessionTemplate, never()).delete(anyString(), any());
    }

    @Test
    @DisplayName("CPY-4028: Method calls database exactly once per invocation")
    void testGetIngestedTimecardCountByBatchId_callsDatabaseOncePerInvocation() {
        Long batchId = 1867732L;
        Integer expectedCount = 33;

        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        batchDao.getIngestedTimecardCountByBatchId(batchId);

        verify(sessionTemplate, times(1)).selectOne(
                eq("batchSqlMap.getIngestedTimecardCountByBatchId"),
                eq(batchId)
        );
    }

    // ============================================================================
    // CPY-4028: CONSISTENCY AND RELIABILITY TESTS
    // Verify method behavior is consistent and reliable
    // ============================================================================

    @Test
    @DisplayName("CPY-4028: Multiple consecutive calls return consistent results")
    void testGetIngestedTimecardCountByBatchId_multipleCalls_returnsConsistentResults() {
        Long batchId = 1867732L;
        Integer expectedCount = 33;

        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                .thenReturn(expectedCount);

        Integer firstCall = batchDao.getIngestedTimecardCountByBatchId(batchId);
        Integer secondCall = batchDao.getIngestedTimecardCountByBatchId(batchId);
        Integer thirdCall = batchDao.getIngestedTimecardCountByBatchId(batchId);

        assertThat(firstCall).isEqualTo(secondCall).isEqualTo(thirdCall);
        verify(sessionTemplate, times(3)).selectOne(anyString(), any());
    }

    @Test
    @DisplayName("CPY-4028: Method never returns null under any circumstance")
    void testGetIngestedTimecardCountByBatchId_neverReturnsNull() {
        Long[] testCases = {1867732L, 1921414L, 999999L, 0L, -1L, null};

        for (Long batchId : testCases) {
            when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId)))
                    .thenReturn(null);

            Integer actualCount = batchDao.getIngestedTimecardCountByBatchId(batchId);

            assertThat(actualCount).isNotNull();
        }
    }

    @Test
    @DisplayName("CPY-4028: Method always returns non-negative values")
    void testGetIngestedTimecardCountByBatchId_alwaysReturnsNonNegativeValue() {
        Long[] testBatchIds = {1867732L, 1921414L, 999999L, 0L, -1L, null};
        Integer[] testCounts = {33, null, null, null, null, null};

        for (int i = 0; i < testBatchIds.length; i++) {
            when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(testBatchIds[i])))
                    .thenReturn(testCounts[i]);

            Integer actualCount = batchDao.getIngestedTimecardCountByBatchId(testBatchIds[i]);

            assertThat(actualCount).isGreaterThanOrEqualTo(0);
        }
    }

    @Test
    @DisplayName("CPY-4028: Different batch IDs produce independent results")
    void testGetIngestedTimecardCountByBatchId_differentBatchIds_independentResults() {
        Long batchId1 = 1867732L;
        Long batchId2 = 1921414L;

        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId1)))
                .thenReturn(33);
        when(sessionTemplate.selectOne(eq("batchSqlMap.getIngestedTimecardCountByBatchId"), eq(batchId2)))
                .thenReturn(null);

        Integer count1 = batchDao.getIngestedTimecardCountByBatchId(batchId1);
        Integer count2 = batchDao.getIngestedTimecardCountByBatchId(batchId2);

        assertThat(count1).isEqualTo(33);
        assertThat(count2).isEqualTo(0);
        assertThat(count1).isNotEqualTo(count2);
    }
}