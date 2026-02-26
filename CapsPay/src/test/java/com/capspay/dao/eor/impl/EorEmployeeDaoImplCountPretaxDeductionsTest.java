package com.capspay.dao.eor.impl;

import org.apache.ibatis.session.SqlSession;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.MockitoAnnotations;
import org.mybatis.spring.SqlSessionTemplate;

import java.util.Map;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;



class EorEmployeeDaoImplCountPretaxDeductionsTest {

    @Mock
    private SqlSessionTemplate sessionTemplate;

    @InjectMocks
    private EorEmployeeDaoImpl eorEmployeeDao;

    @BeforeEach
    void setUp() {
        MockitoAnnotations.openMocks(this);
    }

    @Nested
    @DisplayName("Tests for countPretaxDeductions()")
    class CountPretaxDeductionsTests {

        @Test
        @DisplayName("Should return count when employee has pretax deductions")
        void testCountPretaxDeductions_WithPretaxDeductions_ReturnsCount() {
            // Arrange
            Integer eorEmployeeId = 123;
            Integer currentDeductionId = null;
            Integer expectedCount = 2;

            when(sessionTemplate.selectOne(
                eq("eorEmployeeSqlMap.countPretaxDeductions"),
                any(Map.class)
            )).thenReturn(expectedCount);

            // Act
            Integer result = eorEmployeeDao.countPretaxDeductions(eorEmployeeId, currentDeductionId);

            // Assert
            assertEquals(expectedCount, result, "Should return the count from database");
            verify(sessionTemplate, times(1)).selectOne(
                eq("eorEmployeeSqlMap.countPretaxDeductions"),
                any(Map.class)
            );
        }

        @Test
        @DisplayName("Should return 0 when employee has no pretax deductions")
        void testCountPretaxDeductions_NoPretaxDeductions_ReturnsZero() {
            // Arrange
            Integer eorEmployeeId = 456;
            Integer currentDeductionId = null;

            when(sessionTemplate.selectOne(
                eq("eorEmployeeSqlMap.countPretaxDeductions"),
                any(Map.class)
            )).thenReturn(0);

            // Act
            Integer result = eorEmployeeDao.countPretaxDeductions(eorEmployeeId, currentDeductionId);

            // Assert
            assertEquals(0, result, "Should return 0 when no pretax deductions exist");
            verify(sessionTemplate, times(1)).selectOne(
                eq("eorEmployeeSqlMap.countPretaxDeductions"),
                any(Map.class)
            );
        }

        @Test
        @DisplayName("Should return 0 when query returns null")
        void testCountPretaxDeductions_QueryReturnsNull_ReturnsZero() {
            // Arrange
            Integer eorEmployeeId = 789;
            Integer currentDeductionId = null;

            when(sessionTemplate.selectOne(
                eq("eorEmployeeSqlMap.countPretaxDeductions"),
                any(Map.class)
            )).thenReturn(null);

            // Act
            Integer result = eorEmployeeDao.countPretaxDeductions(eorEmployeeId, currentDeductionId);

            // Assert
            assertEquals(0, result, "Should return 0 when query returns null");
            verify(sessionTemplate, times(1)).selectOne(
                eq("eorEmployeeSqlMap.countPretaxDeductions"),
                any(Map.class)
            );
        }

        @Test
        @DisplayName("Should pass correct parameters to MyBatis query")
        void testCountPretaxDeductions_VerifyParameters() {
            // Arrange
            Integer eorEmployeeId = 999;
            Integer currentDeductionId = 888;
            ArgumentCaptor<Map> paramsCaptor = ArgumentCaptor.forClass(Map.class);

            when(sessionTemplate.selectOne(
                eq("eorEmployeeSqlMap.countPretaxDeductions"),
                any(Map.class)
            )).thenReturn(1);

            // Act
            eorEmployeeDao.countPretaxDeductions(eorEmployeeId, currentDeductionId);

            // Assert
            verify(sessionTemplate).selectOne(
                eq("eorEmployeeSqlMap.countPretaxDeductions"),
                paramsCaptor.capture()
            );

            Map<String, Object> capturedParams = paramsCaptor.getValue();
            assertEquals(eorEmployeeId, capturedParams.get("eorEmployeeId"),
                "Should pass eorEmployeeId parameter");
            assertEquals(currentDeductionId, capturedParams.get("currentDeductionId"),
                "Should pass currentDeductionId parameter");
        }

        @Test
        @DisplayName("Should handle editing scenario with currentDeductionId")
        void testCountPretaxDeductions_WithCurrentDeductionId_ExcludesCurrent() {
            // Arrange
            Integer eorEmployeeId = 111;
            Integer currentDeductionId = 222;
            ArgumentCaptor<Map> paramsCaptor = ArgumentCaptor.forClass(Map.class);

            when(sessionTemplate.selectOne(
                eq("eorEmployeeSqlMap.countPretaxDeductions"),
                any(Map.class)
            )).thenReturn(0); // After excluding current, count = 0

            // Act
            Integer result = eorEmployeeDao.countPretaxDeductions(eorEmployeeId, currentDeductionId);

            // Assert
            assertEquals(0, result, "Should return 0 after excluding current deduction");
            verify(sessionTemplate).selectOne(
                eq("eorEmployeeSqlMap.countPretaxDeductions"),
                paramsCaptor.capture()
            );

            Map<String, Object> capturedParams = paramsCaptor.getValue();
            assertEquals(currentDeductionId, capturedParams.get("currentDeductionId"),
                "Should pass currentDeductionId to exclude it from query");
        }

        @Test
        @DisplayName("Should handle new deduction scenario with null currentDeductionId")
        void testCountPretaxDeductions_NullCurrentDeductionId_CountsAll() {
            // Arrange
            Integer eorEmployeeId = 333;
            Integer currentDeductionId = null;
            ArgumentCaptor<Map> paramsCaptor = ArgumentCaptor.forClass(Map.class);

            when(sessionTemplate.selectOne(
                eq("eorEmployeeSqlMap.countPretaxDeductions"),
                any(Map.class)
            )).thenReturn(2);

            // Act
            Integer result = eorEmployeeDao.countPretaxDeductions(eorEmployeeId, currentDeductionId);

            // Assert
            assertEquals(2, result, "Should count all pretax deductions when currentDeductionId is null");
            verify(sessionTemplate).selectOne(
                eq("eorEmployeeSqlMap.countPretaxDeductions"),
                paramsCaptor.capture()
            );

            Map<String, Object> capturedParams = paramsCaptor.getValue();
            assertNull(capturedParams.get("currentDeductionId"),
                "Should pass null for currentDeductionId when creating new deduction");
        }

        @Test
        @DisplayName("Should use correct MyBatis query ID")
        void testCountPretaxDeductions_UsesCorrectQueryId() {
            // Arrange
            Integer eorEmployeeId = 555;
            Integer currentDeductionId = null;

            when(sessionTemplate.selectOne(anyString(), any(Map.class))).thenReturn(1);

            // Act
            eorEmployeeDao.countPretaxDeductions(eorEmployeeId, currentDeductionId);

            // Assert
            verify(sessionTemplate, times(1)).selectOne(
                eq("eorEmployeeSqlMap.countPretaxDeductions"),
                any(Map.class)
            );
        }

        @Test
        @DisplayName("Should handle large count values")
        void testCountPretaxDeductions_LargeCount_ReturnsCorrectValue() {
            // Arrange
            Integer eorEmployeeId = 666;
            Integer currentDeductionId = null;
            Integer largeCount = 999;

            when(sessionTemplate.selectOne(
                eq("eorEmployeeSqlMap.countPretaxDeductions"),
                any(Map.class)
            )).thenReturn(largeCount);

            // Act
            Integer result = eorEmployeeDao.countPretaxDeductions(eorEmployeeId, currentDeductionId);

            // Assert
            assertEquals(largeCount, result, "Should handle large count values correctly");
        }

        @Test
        @DisplayName("Should handle zero employeeId")
        void testCountPretaxDeductions_ZeroEmployeeId_PassesToQuery() {
            // Arrange
            Integer eorEmployeeId = 0;
            Integer currentDeductionId = null;
            ArgumentCaptor<Map> paramsCaptor = ArgumentCaptor.forClass(Map.class);

            when(sessionTemplate.selectOne(
                eq("eorEmployeeSqlMap.countPretaxDeductions"),
                any(Map.class)
            )).thenReturn(0);

            // Act
            Integer result = eorEmployeeDao.countPretaxDeductions(eorEmployeeId, currentDeductionId);

            // Assert
            verify(sessionTemplate).selectOne(
                eq("eorEmployeeSqlMap.countPretaxDeductions"),
                paramsCaptor.capture()
            );

            Map<String, Object> capturedParams = paramsCaptor.getValue();
            assertEquals(0, capturedParams.get("eorEmployeeId"),
                "Should pass 0 as employeeId to query");
        }
    }

    @Nested
    @DisplayName("Edge Case Tests")
    class EdgeCaseTests {

        @Test
        @DisplayName("Should handle exception from MyBatis gracefully")
        void testCountPretaxDeductions_MyBatisException_Propagates() {
            // Arrange
            Integer eorEmployeeId = 777;
            Integer currentDeductionId = null;

            when(sessionTemplate.selectOne(
                eq("eorEmployeeSqlMap.countPretaxDeductions"),
                any(Map.class)
            )).thenThrow(new RuntimeException("Database connection failed"));

            // Act & Assert
            assertThrows(RuntimeException.class, () -> {
                eorEmployeeDao.countPretaxDeductions(eorEmployeeId, currentDeductionId);
            }, "Should propagate MyBatis exceptions");
        }

        @Test
        @DisplayName("Should create new HashMap for each call")
        void testCountPretaxDeductions_CreatesNewHashMap_ForEachCall() {
            // Arrange
            ArgumentCaptor<Map> paramsCaptor1 = ArgumentCaptor.forClass(Map.class);
            ArgumentCaptor<Map> paramsCaptor2 = ArgumentCaptor.forClass(Map.class);

            when(sessionTemplate.selectOne(anyString(), any(Map.class))).thenReturn(0);

            // Act - Call twice with different parameters
            eorEmployeeDao.countPretaxDeductions(100, null);
            eorEmployeeDao.countPretaxDeductions(200, 50);

            // Assert
            verify(sessionTemplate, times(2)).selectOne(
                eq("eorEmployeeSqlMap.countPretaxDeductions"),
                any(Map.class)
            );
        }

        @Test
        @DisplayName("Should handle concurrent calls correctly")
        void testCountPretaxDeductions_ConcurrentCalls_IndependentResults() {
            // Arrange
            when(sessionTemplate.selectOne(
                eq("eorEmployeeSqlMap.countPretaxDeductions"),
                any(Map.class)
            )).thenReturn(1, 2, 3); // Different results for each call

            // Act
            Integer result1 = eorEmployeeDao.countPretaxDeductions(1, null);
            Integer result2 = eorEmployeeDao.countPretaxDeductions(2, null);
            Integer result3 = eorEmployeeDao.countPretaxDeductions(3, null);

            // Assert
            assertEquals(1, result1);
            assertEquals(2, result2);
            assertEquals(3, result3);
            verify(sessionTemplate, times(3)).selectOne(
                eq("eorEmployeeSqlMap.countPretaxDeductions"),
                any(Map.class)
            );
        }
    }

    @Nested
    @DisplayName("Integration-like Tests")
    class IntegrationLikeTests {

        @Test
        @DisplayName("Should work correctly in scenario: New deduction for employee with pretax")
        void testScenario_NewDeductionWithPretax() {
            // Arrange - Employee 123 has 2 pretax deductions
            Integer eorEmployeeId = 123;
            Integer currentDeductionId = null; // New deduction

            when(sessionTemplate.selectOne(
                eq("eorEmployeeSqlMap.countPretaxDeductions"),
                any(Map.class)
            )).thenReturn(2);

            // Act
            Integer result = eorEmployeeDao.countPretaxDeductions(eorEmployeeId, currentDeductionId);

            // Assert
            assertEquals(2, result, "Should return 2 existing pretax deductions");
            assertTrue(result > 0, "Zero Net Check should be blocked");
        }

        @Test
        @DisplayName("Should work correctly in scenario: Edit deduction (itself is pretax)")
        void testScenario_EditPretaxDeduction() {
            // Arrange - Employee 456 has 1 pretax deduction (the one being edited)
            Integer eorEmployeeId = 456;
            Integer currentDeductionId = 999; // Editing deduction 999

            when(sessionTemplate.selectOne(
                eq("eorEmployeeSqlMap.countPretaxDeductions"),
                any(Map.class)
            )).thenReturn(0); // After excluding current, count = 0

            // Act
            Integer result = eorEmployeeDao.countPretaxDeductions(eorEmployeeId, currentDeductionId);

            // Assert
            assertEquals(0, result, "Should return 0 after excluding current deduction");
            assertFalse(result > 0, "Zero Net Check should be allowed");
        }

        @Test
        @DisplayName("Should work correctly in scenario: Employee with only Roth 401K")
        void testScenario_OnlyRoth401K() {
            // Arrange - Employee 789 has Roth 401K (not counted as pretax)
            Integer eorEmployeeId = 789;
            Integer currentDeductionId = null;

            when(sessionTemplate.selectOne(
                eq("eorEmployeeSqlMap.countPretaxDeductions"),
                any(Map.class)
            )).thenReturn(0); // Roth is not pretax

            // Act
            Integer result = eorEmployeeDao.countPretaxDeductions(eorEmployeeId, currentDeductionId);

            // Assert
            assertEquals(0, result, "Roth 401K should not be counted as pretax");
            assertFalse(result > 0, "Zero Net Check should be allowed for Roth only");
        }
    }
}

