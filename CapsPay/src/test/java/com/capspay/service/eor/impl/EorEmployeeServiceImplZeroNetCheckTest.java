package com.capspay.service.eor.impl;

import com.capspay.dao.eor.EorEmployeeDao;
import com.capspay.dto.eor.EorEmployeeDeductionDto;
import com.capspay.utils.ApplicationConstants;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.MockitoAnnotations;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;


class EorEmployeeServiceImplZeroNetCheckTest {

    @Mock
    private EorEmployeeDao eorEmployeeDao;

    @InjectMocks
    private EorEmployeeServiceImpl eorEmployeeService;

    @BeforeEach
    void setUp() {
        MockitoAnnotations.openMocks(this);
    }

    /**
     * Setup common mocks to avoid NullPointerException in validateEorEmployeeDeductions
     */
    private void setupCommonMocks() {
        when(eorEmployeeDao.checkIs401KDeduction(anyInt())).thenReturn(false);
        when(eorEmployeeDao.checkIsBillableDeduction(anyInt())).thenReturn(false);
        when(eorEmployeeDao.getValidZeroNet(anyInt(), anyInt())).thenReturn(0);
    }

    // =========================================================================
    // Tests for validateEorEmployeeDeductions() method
    // =========================================================================

    @Nested
    @DisplayName("Tests for validateEorEmployeeDeductions()")
    class ValidateEorEmployeeDeductionsTests {

        @Test
        @DisplayName("Should allow Zero Net Check when employee has NO pretax deductions")
        void testValidate_NoPretaxDeductions_ShouldAllow() {
            // Arrange
            setupCommonMocks();
            EorEmployeeDeductionDto deductionDto = createDeductionDto(null, 123, 1);
            when(eorEmployeeDao.countPretaxDeductions(eq(123), isNull())).thenReturn(0);

            // Act - Should not throw exception related to pretax
            try {
                eorEmployeeService.validateEorEmployeeDeductions(deductionDto);
            } catch (Exception e) {
                // May throw other validation errors, but NOT pretax error
                assertFalse(e.getMessage().contains(ApplicationConstants.ZERO_NET_CHECK_PRETAX_ERROR),
                    "Should not contain pretax error message");
            }

            // Assert
            verify(eorEmployeeDao, times(1)).countPretaxDeductions(123, null);
        }

        @Test
        @DisplayName("Should block Zero Net Check when employee has Pretax 401K")
        void testValidate_WithPretax401K_ShouldBlock() {
            // Arrange
            setupCommonMocks();
            EorEmployeeDeductionDto deductionDto = createDeductionDto(null, 456, 1);
            when(eorEmployeeDao.countPretaxDeductions(eq(456), isNull())).thenReturn(1);

            // Act
            Exception exception = assertThrows(Exception.class, () -> {
                eorEmployeeService.validateEorEmployeeDeductions(deductionDto);
            });

            // Assert
            assertTrue(exception.getMessage().contains(ApplicationConstants.ZERO_NET_CHECK_PRETAX_ERROR),
                "Should contain pretax error message when employee has Pretax 401K");
            verify(eorEmployeeDao, times(1)).countPretaxDeductions(456, null);
        }

        @Test
        @DisplayName("Should block Zero Net Check when employee has S125 (Pretax Insurance)")
        void testValidate_WithS125_ShouldBlock() {
            // Arrange
            setupCommonMocks();
            EorEmployeeDeductionDto deductionDto = createDeductionDto(null, 789, 1);
            when(eorEmployeeDao.countPretaxDeductions(eq(789), isNull())).thenReturn(1);

            // Act
            Exception exception = assertThrows(Exception.class, () -> {
                eorEmployeeService.validateEorEmployeeDeductions(deductionDto);
            });

            // Assert
            assertTrue(exception.getMessage().contains(ApplicationConstants.ZERO_NET_CHECK_PRETAX_ERROR),
                "Should contain pretax error message when employee has S125");
            verify(eorEmployeeDao, times(1)).countPretaxDeductions(789, null);
        }

        @Test
        @DisplayName("Should allow Zero Net Check when employee only has Roth 401K (post-tax)")
        void testValidate_WithOnlyRoth401K_ShouldAllow() {
            // Arrange
            setupCommonMocks();
            EorEmployeeDeductionDto deductionDto = createDeductionDto(null, 999, 1);
            when(eorEmployeeDao.countPretaxDeductions(eq(999), isNull())).thenReturn(0); // Roth is not counted

            // Act - Should not throw pretax exception
            try {
                eorEmployeeService.validateEorEmployeeDeductions(deductionDto);
            } catch (Exception e) {
                assertFalse(e.getMessage().contains(ApplicationConstants.ZERO_NET_CHECK_PRETAX_ERROR),
                    "Should allow Zero Net Check when only Roth 401K exists");
            }

            // Assert
            verify(eorEmployeeDao, times(1)).countPretaxDeductions(999, null);
        }

        @Test
        @DisplayName("Should exclude current deduction when editing existing deduction")
        void testValidate_EditingExisting_ShouldExcludeCurrent() {
            // Arrange
            setupCommonMocks();
            Integer currentDeductionId = 888;
            EorEmployeeDeductionDto deductionDto = createDeductionDto(currentDeductionId, 123, 1);
            when(eorEmployeeDao.countPretaxDeductions(eq(123), eq(currentDeductionId))).thenReturn(0);

            // Act
            try {
                eorEmployeeService.validateEorEmployeeDeductions(deductionDto);
            } catch (Exception e) {
                assertFalse(e.getMessage().contains(ApplicationConstants.ZERO_NET_CHECK_PRETAX_ERROR),
                    "Should exclude current deduction from check");
            }

            // Assert
            verify(eorEmployeeDao, times(1)).countPretaxDeductions(123, currentDeductionId);
        }

        @Test
        @DisplayName("Should NOT validate when Zero Net Check is disabled (isZeroNet = 0)")
        void testValidate_ZeroNetCheckDisabled_NoValidation() {
            // Arrange
            setupCommonMocks();
            EorEmployeeDeductionDto deductionDto = createDeductionDto(null, 123, 0); // isZeroNet = 0

            // Act
            try {
                eorEmployeeService.validateEorEmployeeDeductions(deductionDto);
            } catch (Exception e) {
                // Ignore other validation errors
            }

            // Assert - Should NOT call countPretaxDeductions
            verify(eorEmployeeDao, never()).countPretaxDeductions(anyInt(), any());
        }

        @Test
        @DisplayName("Should handle multiple pretax deductions correctly")
        void testValidate_MultiplePretaxDeductions_ShouldBlock() {
            // Arrange
            setupCommonMocks();
            EorEmployeeDeductionDto deductionDto = createDeductionDto(null, 555, 1);
            when(eorEmployeeDao.countPretaxDeductions(eq(555), isNull())).thenReturn(3); // Multiple pretax

            // Act
            Exception exception = assertThrows(Exception.class, () -> {
                eorEmployeeService.validateEorEmployeeDeductions(deductionDto);
            });

            // Assert
            assertTrue(exception.getMessage().contains(ApplicationConstants.ZERO_NET_CHECK_PRETAX_ERROR),
                "Should block when multiple pretax deductions exist");
            verify(eorEmployeeDao, times(1)).countPretaxDeductions(555, null);
        }

        @Test
        @DisplayName("Should handle null eorEmployeeId gracefully")
        void testValidate_NullEmployeeId_ShouldSkipValidation() {
            // Arrange
            setupCommonMocks();
            EorEmployeeDeductionDto deductionDto = createDeductionDto(null, null, 1);

            // Act
            try {
                eorEmployeeService.validateEorEmployeeDeductions(deductionDto);
            } catch (Exception e) {
                // Ignore other validation errors
            }

            // Assert - Should NOT call countPretaxDeductions with null
            verify(eorEmployeeDao, never()).countPretaxDeductions(any(), any());
        }
    }

    @Test
    @DisplayName("Test 1: Employee with NO pretax deductions - Zero Net Check should be ALLOWED")
    void testZeroNetCheck_NoPretaxDeductions_ShouldAllow() throws Exception {
        // Arrange
        setupCommonMocks();
        EorEmployeeDeductionDto deductionDto = createDeductionDto(null, 123, 1); // isZeroNet = 1

        // Mock: Employee has 0 pretax deductions
        when(eorEmployeeDao.countPretaxDeductions(eq(123), isNull())).thenReturn(0);

        // Act - Should NOT throw exception (null means success)
        String result = eorEmployeeService.validateEorEmployeeDeductions(deductionDto);

        // Assert - Should return null (no errors) or not contain pretax error
        if (result != null && result.length() > 0) {
            assertFalse(result.contains(ApplicationConstants.ZERO_NET_CHECK_PRETAX_ERROR),
                "Should not contain pretax error when employee has no pretax deductions");
        }

        verify(eorEmployeeDao, times(1)).countPretaxDeductions(123, null);
    }

    @Test
    @DisplayName("Test 2: Employee with Pretax 401K - Zero Net Check should be BLOCKED")
    void testZeroNetCheck_WithPretax401K_ShouldBlock() throws Exception {
        // Arrange
        setupCommonMocks();
        EorEmployeeDeductionDto deductionDto = createDeductionDto(null, 123, 1); // isZeroNet = 1

        // Mock: Employee has 1 pretax deduction (Pretax 401K)
        when(eorEmployeeDao.countPretaxDeductions(eq(123), isNull())).thenReturn(1);

        // Act
        Exception exception = assertThrows(Exception.class, () -> {
            eorEmployeeService.validateEorEmployeeDeductions(deductionDto);
        });

        // Assert
        assertTrue(exception.getMessage().contains(ApplicationConstants.ZERO_NET_CHECK_PRETAX_ERROR),
            "Zero Net Check should be blocked when employee has Pretax 401K deduction");

        verify(eorEmployeeDao, times(1)).countPretaxDeductions(123, null);
    }

    @Test
    @DisplayName("Test 3: Employee with S125 (Pretax Insurance) - Zero Net Check should be BLOCKED")
    void testZeroNetCheck_WithS125_ShouldBlock() throws Exception {
        // Arrange
        setupCommonMocks();
        EorEmployeeDeductionDto deductionDto = createDeductionDto(null, 456, 1); // isZeroNet = 1

        // Mock: Employee has 1 pretax deduction (S125)
        when(eorEmployeeDao.countPretaxDeductions(eq(456), isNull())).thenReturn(1);

        // Act
        Exception exception = assertThrows(Exception.class, () -> {
            eorEmployeeService.validateEorEmployeeDeductions(deductionDto);
        });

        // Assert
        assertTrue(exception.getMessage().contains(ApplicationConstants.ZERO_NET_CHECK_PRETAX_ERROR),
            "Zero Net Check should be blocked when employee has S125 deduction");

        verify(eorEmployeeDao, times(1)).countPretaxDeductions(456, null);
    }

    @Test
    @DisplayName("Test 4: Employee with only Roth 401K (post-tax) - Zero Net Check should be ALLOWED")
    void testZeroNetCheck_WithOnlyRoth401K_ShouldAllow() throws Exception {
        // Arrange
        setupCommonMocks();
        EorEmployeeDeductionDto deductionDto = createDeductionDto(null, 789, 1); // isZeroNet = 1

        // Mock: Employee has 0 pretax deductions (Roth is post-tax, not counted)
        when(eorEmployeeDao.countPretaxDeductions(eq(789), isNull())).thenReturn(0);

        // Act - Should NOT throw exception (null means success)
        String result = eorEmployeeService.validateEorEmployeeDeductions(deductionDto);

        // Assert - Should return null (no errors) or not contain pretax error
        if (result != null && result.length() > 0) {
            assertFalse(result.contains(ApplicationConstants.ZERO_NET_CHECK_PRETAX_ERROR),
                "Should not contain pretax error when employee only has Roth 401K (post-tax)");
        }

        verify(eorEmployeeDao, times(1)).countPretaxDeductions(789, null);
    }

    @Test
    @DisplayName("Test 5: Editing existing deduction - Should exclude current deduction from check")
    void testZeroNetCheck_EditingExistingDeduction_ShouldExcludeCurrent() throws Exception {
        // Arrange
        setupCommonMocks();
        Integer currentDeductionId = 999;
        EorEmployeeDeductionDto deductionDto = createDeductionDto(currentDeductionId, 123, 1); // isZeroNet = 1

        // Mock: When excluding current deduction, count = 0
        when(eorEmployeeDao.countPretaxDeductions(eq(123), eq(currentDeductionId))).thenReturn(0);

        // Act - Should NOT throw exception (null means success)
        String result = eorEmployeeService.validateEorEmployeeDeductions(deductionDto);

        // Assert - Should return null (no errors) or not contain pretax error
        if (result != null && result.length() > 0) {
            assertFalse(result.contains(ApplicationConstants.ZERO_NET_CHECK_PRETAX_ERROR),
                "Should not contain pretax error when current deduction is excluded");
        }

        verify(eorEmployeeDao, times(1)).countPretaxDeductions(123, currentDeductionId);
    }

    @Test
    @DisplayName("Test 6: Zero Net Check = 0 (disabled) - No validation needed")
    void testZeroNetCheck_Disabled_NoValidation() throws Exception {
        // Arrange
        setupCommonMocks();
        EorEmployeeDeductionDto deductionDto = createDeductionDto(null, 123, 0); // isZeroNet = 0


        // Act & Assert - Should not call countPretaxDeductions
        try {
            eorEmployeeService.validateEorEmployeeDeductions(deductionDto);
        } catch (Exception e) {
            // May throw other validation errors, but should NOT check pretax
        }

        verify(eorEmployeeDao, never()).countPretaxDeductions(anyInt(), anyInt());
    }

    @Test
    @DisplayName("Test 7: Multiple pretax deductions - Zero Net Check should be BLOCKED")
    void testZeroNetCheck_MultiplePretaxDeductions_ShouldBlock() throws Exception {
        // Arrange
        setupCommonMocks();
        EorEmployeeDeductionDto deductionDto = createDeductionDto(null, 999, 1); // isZeroNet = 1

        // Mock: Employee has 3 pretax deductions (e.g., S125 + Pretax 401K + Pretax 403B)
        when(eorEmployeeDao.countPretaxDeductions(eq(999), isNull())).thenReturn(3);

        // Act
        Exception exception = assertThrows(Exception.class, () -> {
            eorEmployeeService.validateEorEmployeeDeductions(deductionDto);
        });

        // Assert
        assertTrue(exception.getMessage().contains(ApplicationConstants.ZERO_NET_CHECK_PRETAX_ERROR),
            "Zero Net Check should be blocked when employee has multiple pretax deductions");

        verify(eorEmployeeDao, times(1)).countPretaxDeductions(999, null);
    }

    /**
     * Helper method to create a test EorEmployeeDeductionDto
     */
    private EorEmployeeDeductionDto createDeductionDto(Integer deductionId, Integer employeeId, Integer isZeroNet) {
        EorEmployeeDeductionDto dto = new EorEmployeeDeductionDto();
        dto.setEorEmployeeDeductionId(deductionId);
        dto.setEorEmployeeId(employeeId);
        dto.setIsZeroNet(isZeroNet);
        dto.setDeductionTypeId(100); // Mock deduction type
        dto.setDeductionType("TEST_DEDUCTION");
        dto.setIsActive(1);
        dto.setUpdateUser(1);
        dto.setUpdateCount(0);
        dto.setCalculateBy("A");
        dto.setCalculateOn("G");

        // Set all BigDecimal fields to avoid NullPointerException
        dto.setNetCheckMinimum(java.math.BigDecimal.ZERO);
        dto.setCapLifetimeAmount(java.math.BigDecimal.ZERO);
        dto.setCapYtdAmount(java.math.BigDecimal.ZERO);
        dto.setCapMonthAmount(java.math.BigDecimal.ZERO);
        dto.setCapCheckAmount(java.math.BigDecimal.ZERO);
        dto.setCapWorkPeriodAmount(java.math.BigDecimal.ZERO);
        dto.setCalculateRate(java.math.BigDecimal.ZERO);

        // Set other required fields
        dto.setIsBillableDeduction(0);
        dto.setIsRestrictToClientParent(0);
        dto.setIsRestrictToClient(0);
        dto.setBankAccount("");
        dto.setBankRoute("");
        dto.setInActiveReason("");

        return dto;
    }
}

