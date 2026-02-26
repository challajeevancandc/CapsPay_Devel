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
        @DisplayName("Should allow Zero Net Check when current deduction is NOT pretax")
        void testValidate_NoPretaxDeductions_ShouldAllow() {
            // Arrange
            setupCommonMocks();
            EorEmployeeDeductionDto deductionDto = createDeductionDto(null, 123, 1);
            // Mock: Current deduction has symmetryTaxId = 6 (Roth 401K - post-tax, NOT pretax)
            when(eorEmployeeDao.getSymmetryTaxIdByDeductionType(eq(100))).thenReturn(6);

            // Act - Should not throw exception related to pretax
            try {
                eorEmployeeService.validateEorEmployeeDeductions(deductionDto);
            } catch (Exception e) {
                // May throw other validation errors, but NOT pretax error
                assertFalse(e.getMessage().contains(ApplicationConstants.ZERO_NET_CHECK_PRETAX_ERROR),
                    "Should not contain pretax error message");
            }

            // Assert
            verify(eorEmployeeDao, times(1)).getSymmetryTaxIdByDeductionType(100);
        }

        @Test
        @DisplayName("Should block Zero Net Check when current deduction is Pretax 401K")
        void testValidate_WithPretax401K_ShouldBlock() {
            // Arrange
            setupCommonMocks();
            EorEmployeeDeductionDto deductionDto = createDeductionDto(null, 456, 1);
            // Mock: Current deduction has symmetryTaxId = 2 (Pretax 401K)
            when(eorEmployeeDao.getSymmetryTaxIdByDeductionType(eq(100))).thenReturn(2);

            // Act
            Exception exception = assertThrows(Exception.class, () -> {
                eorEmployeeService.validateEorEmployeeDeductions(deductionDto);
            });

            // Assert
            assertTrue(exception.getMessage().contains(ApplicationConstants.ZERO_NET_CHECK_PRETAX_ERROR),
                "Should contain pretax error message when current deduction is Pretax 401K");
            verify(eorEmployeeDao, times(1)).getSymmetryTaxIdByDeductionType(100);
        }

        @Test
        @DisplayName("Should block Zero Net Check when current deduction is S125 (Pretax Insurance)")
        void testValidate_WithS125_ShouldBlock() {
            // Arrange
            setupCommonMocks();
            EorEmployeeDeductionDto deductionDto = createDeductionDto(null, 789, 1);
            // Mock: Current deduction has symmetryTaxId = 1 (S125 - Pretax Insurance)
            when(eorEmployeeDao.getSymmetryTaxIdByDeductionType(eq(100))).thenReturn(1);

            // Act
            Exception exception = assertThrows(Exception.class, () -> {
                eorEmployeeService.validateEorEmployeeDeductions(deductionDto);
            });

            // Assert
            assertTrue(exception.getMessage().contains(ApplicationConstants.ZERO_NET_CHECK_PRETAX_ERROR),
                "Should contain pretax error message when current deduction is S125");
            verify(eorEmployeeDao, times(1)).getSymmetryTaxIdByDeductionType(100);
        }

        @Test
        @DisplayName("Should allow Zero Net Check when current deduction is Roth 401K (post-tax)")
        void testValidate_WithOnlyRoth401K_ShouldAllow() {
            // Arrange
            setupCommonMocks();
            EorEmployeeDeductionDto deductionDto = createDeductionDto(null, 999, 1);
            // Mock: Current deduction has symmetryTaxId = 6 (Roth 401K - post-tax, NOT pretax)
            when(eorEmployeeDao.getSymmetryTaxIdByDeductionType(eq(100))).thenReturn(6);

            // Act - Should not throw pretax exception
            try {
                eorEmployeeService.validateEorEmployeeDeductions(deductionDto);
            } catch (Exception e) {
                assertFalse(e.getMessage().contains(ApplicationConstants.ZERO_NET_CHECK_PRETAX_ERROR),
                    "Should allow Zero Net Check when current deduction is Roth 401K");
            }

            // Assert
            verify(eorEmployeeDao, times(1)).getSymmetryTaxIdByDeductionType(100);
        }

        @Test
        @DisplayName("Should check current deduction type when editing existing deduction")
        void testValidate_EditingExisting_ShouldExcludeCurrent() {
            // Arrange
            setupCommonMocks();
            Integer currentDeductionId = 888;
            EorEmployeeDeductionDto deductionDto = createDeductionDto(currentDeductionId, 123, 1);
            // Mock: Current deduction has symmetryTaxId = 6 (Roth - post-tax, allowed)
            when(eorEmployeeDao.getSymmetryTaxIdByDeductionType(eq(100))).thenReturn(6);

            // Act
            try {
                eorEmployeeService.validateEorEmployeeDeductions(deductionDto);
            } catch (Exception e) {
                assertFalse(e.getMessage().contains(ApplicationConstants.ZERO_NET_CHECK_PRETAX_ERROR),
                    "Should allow when current deduction is not pretax");
            }

            // Assert
            verify(eorEmployeeDao, times(1)).getSymmetryTaxIdByDeductionType(100);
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

            // Assert - Should NOT call getSymmetryTaxIdByDeductionType when isZeroNet = 0
            verify(eorEmployeeDao, never()).getSymmetryTaxIdByDeductionType(anyInt());
        }

        @Test
        @DisplayName("Should block when current deduction is Pretax 403B")
        void testValidate_MultiplePretaxDeductions_ShouldBlock() {
            // Arrange
            setupCommonMocks();
            EorEmployeeDeductionDto deductionDto = createDeductionDto(null, 555, 1);
            // Mock: Current deduction has symmetryTaxId = 3 (Pretax 403B)
            when(eorEmployeeDao.getSymmetryTaxIdByDeductionType(eq(100))).thenReturn(3);

            // Act
            Exception exception = assertThrows(Exception.class, () -> {
                eorEmployeeService.validateEorEmployeeDeductions(deductionDto);
            });

            // Assert
            assertTrue(exception.getMessage().contains(ApplicationConstants.ZERO_NET_CHECK_PRETAX_ERROR),
                "Should block when current deduction is Pretax 403B");
            verify(eorEmployeeDao, times(1)).getSymmetryTaxIdByDeductionType(100);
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
    @DisplayName("Test 1: Current deduction is NOT pretax - Zero Net Check should be ALLOWED")
    void testZeroNetCheck_NoPretaxDeductions_ShouldAllow() throws Exception {
        // Arrange
        setupCommonMocks();
        EorEmployeeDeductionDto deductionDto = createDeductionDto(null, 123, 1); // isZeroNet = 1

        // Mock: Current deduction has symmetryTaxId = null or other (not pretax)
        when(eorEmployeeDao.getSymmetryTaxIdByDeductionType(eq(100))).thenReturn(null);

        // Act - Should NOT throw exception (null means success)
        String result = eorEmployeeService.validateEorEmployeeDeductions(deductionDto);

        // Assert - Should return null (no errors) or not contain pretax error
        if (result != null && result.length() > 0) {
            assertFalse(result.contains(ApplicationConstants.ZERO_NET_CHECK_PRETAX_ERROR),
                "Should not contain pretax error when current deduction is not pretax");
        }

        verify(eorEmployeeDao, times(1)).getSymmetryTaxIdByDeductionType(100);
    }

    @Test
    @DisplayName("Test 2: Current deduction is Pretax 401K - Zero Net Check should be BLOCKED")
    void testZeroNetCheck_WithPretax401K_ShouldBlock() throws Exception {
        // Arrange
        setupCommonMocks();
        EorEmployeeDeductionDto deductionDto = createDeductionDto(null, 123, 1); // isZeroNet = 1

        // Mock: Current deduction has symmetryTaxId = 2 (Pretax 401K)
        when(eorEmployeeDao.getSymmetryTaxIdByDeductionType(eq(100))).thenReturn(2);

        // Act
        Exception exception = assertThrows(Exception.class, () -> {
            eorEmployeeService.validateEorEmployeeDeductions(deductionDto);
        });

        // Assert
        assertTrue(exception.getMessage().contains(ApplicationConstants.ZERO_NET_CHECK_PRETAX_ERROR),
            "Zero Net Check should be blocked when current deduction is Pretax 401K");
        verify(eorEmployeeDao, times(1)).getSymmetryTaxIdByDeductionType(100);
    }

    @Test
    @DisplayName("Test 3: Current deduction is S125 (Pretax Insurance) - Zero Net Check should be BLOCKED")
    void testZeroNetCheck_WithS125_ShouldBlock() throws Exception {
        // Arrange
        setupCommonMocks();
        EorEmployeeDeductionDto deductionDto = createDeductionDto(null, 456, 1); // isZeroNet = 1

        // Mock: Current deduction has symmetryTaxId = 1 (S125 - Pretax Insurance)
        when(eorEmployeeDao.getSymmetryTaxIdByDeductionType(eq(100))).thenReturn(1);

        // Act
        Exception exception = assertThrows(Exception.class, () -> {
            eorEmployeeService.validateEorEmployeeDeductions(deductionDto);
        });

        // Assert
        assertTrue(exception.getMessage().contains(ApplicationConstants.ZERO_NET_CHECK_PRETAX_ERROR),
            "Zero Net Check should be blocked when current deduction is S125");

        verify(eorEmployeeDao, times(1)).getSymmetryTaxIdByDeductionType(100);
    }

    @Test
    @DisplayName("Test 4: Current deduction is Roth 401K (post-tax) - Zero Net Check should be ALLOWED")
    void testZeroNetCheck_WithOnlyRoth401K_ShouldAllow() throws Exception {
        // Arrange
        setupCommonMocks();
        EorEmployeeDeductionDto deductionDto = createDeductionDto(null, 789, 1); // isZeroNet = 1

        // Mock: Current deduction has symmetryTaxId = 6 (Roth 401K - post-tax)
        when(eorEmployeeDao.getSymmetryTaxIdByDeductionType(eq(100))).thenReturn(6);

        // Act - Should NOT throw exception (null means success)
        String result = eorEmployeeService.validateEorEmployeeDeductions(deductionDto);

        // Assert - Should return null (no errors) or not contain pretax error
        if (result != null && result.length() > 0) {
            assertFalse(result.contains(ApplicationConstants.ZERO_NET_CHECK_PRETAX_ERROR),
                "Should not contain pretax error when current deduction is Roth 401K (post-tax)");
        }

        verify(eorEmployeeDao, times(1)).getSymmetryTaxIdByDeductionType(100);
    }

    @Test
    @DisplayName("Test 5: Editing existing deduction - Check current deduction type")
    void testZeroNetCheck_EditingExistingDeduction_ShouldExcludeCurrent() throws Exception {
        // Arrange
        setupCommonMocks();
        Integer currentDeductionId = 999;
        EorEmployeeDeductionDto deductionDto = createDeductionDto(currentDeductionId, 123, 1); // isZeroNet = 1

        // Mock: Current deduction has symmetryTaxId = 7 (Roth 403B - post-tax, allowed)
        when(eorEmployeeDao.getSymmetryTaxIdByDeductionType(eq(100))).thenReturn(7);

        // Act - Should NOT throw exception (null means success)
        String result = eorEmployeeService.validateEorEmployeeDeductions(deductionDto);

        // Assert - Should return null (no errors) or not contain pretax error
        if (result != null && result.length() > 0) {
            assertFalse(result.contains(ApplicationConstants.ZERO_NET_CHECK_PRETAX_ERROR),
                "Should not contain pretax error when current deduction is Roth 403B");
        }

        verify(eorEmployeeDao, times(1)).getSymmetryTaxIdByDeductionType(100);
    }

    @Test
    @DisplayName("Test 6: Zero Net Check = 0 (disabled) - No validation needed")
    void testZeroNetCheck_Disabled_NoValidation() throws Exception {
        // Arrange
        setupCommonMocks();
        EorEmployeeDeductionDto deductionDto = createDeductionDto(null, 123, 0); // isZeroNet = 0


        // Act & Assert - Should not call getSymmetryTaxIdByDeductionType
        try {
            eorEmployeeService.validateEorEmployeeDeductions(deductionDto);
        } catch (Exception e) {
            // May throw other validation errors, but should NOT check pretax
        }

        verify(eorEmployeeDao, never()).getSymmetryTaxIdByDeductionType(anyInt());
    }

    @Test
    @DisplayName("Test 7: Current deduction is Pretax 457 - Zero Net Check should be BLOCKED")
    void testZeroNetCheck_MultiplePretaxDeductions_ShouldBlock() throws Exception {
        // Arrange
        setupCommonMocks();
        EorEmployeeDeductionDto deductionDto = createDeductionDto(null, 999, 1); // isZeroNet = 1

        // Mock: Current deduction has symmetryTaxId = 4 (Pretax 457)
        when(eorEmployeeDao.getSymmetryTaxIdByDeductionType(eq(100))).thenReturn(4);

        // Act
        Exception exception = assertThrows(Exception.class, () -> {
            eorEmployeeService.validateEorEmployeeDeductions(deductionDto);
        });

        // Assert
        assertTrue(exception.getMessage().contains(ApplicationConstants.ZERO_NET_CHECK_PRETAX_ERROR),
            "Zero Net Check should be blocked when current deduction is Pretax 457");

        verify(eorEmployeeDao, times(1)).getSymmetryTaxIdByDeductionType(100);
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

