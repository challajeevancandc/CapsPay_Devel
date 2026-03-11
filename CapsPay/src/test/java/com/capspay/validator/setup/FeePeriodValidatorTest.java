package com.capspay.validator.setup;

import com.capspay.dao.setup.FeePeriodDao;
import com.capspay.dto.setup.FeePeriodDto;
import com.capspay.model.setup.FeePeriod;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.validation.BeanPropertyBindingResult;
import org.springframework.validation.Errors;

import java.math.BigDecimal;
import java.sql.Date;
import java.time.LocalDate;
import java.util.Collections;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.ArgumentMatchers.isNull;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

/**
 * Unit tests for FeePeriodValidator
 * Tests custom business validation rules (date ranges, overlaps)
 * Note: JSR-303 Bean Validation (@NotNull, @DecimalMin) should be tested at controller layer
 * This validator focuses only on business logic validation
 *
 * @author CAPSPay
 */
@ExtendWith(MockitoExtension.class)
public class FeePeriodValidatorTest {

    @Mock
    private FeePeriodDao feePeriodDao;

    private FeePeriodValidator validator;

    private FeePeriodDto feePeriodDto;
    private Errors errors;
    private LocalDate startDate;
    private LocalDate endDate;

    @BeforeEach
    public void setUp() {
        validator = new FeePeriodValidator(feePeriodDao);

        startDate = LocalDate.of(2024, 1, 1);
        endDate = LocalDate.of(2024, 12, 31);

        feePeriodDto = new FeePeriodDto();
        feePeriodDto.setStartDate(startDate);
        feePeriodDto.setEndDate(endDate);
        feePeriodDto.setCapAmount(new BigDecimal("10000.00"));

        errors = new BeanPropertyBindingResult(feePeriodDto, "feePeriodDto");
    }

    // ==================== SUPPORTS METHOD TESTS ====================

    @Test
    public void testSupports_FeePeriodDto_ReturnsTrue() {
        // Act
        boolean result = validator.supports(FeePeriodDto.class);

        // Assert
        assertThat(result).isTrue();
    }

    @Test
    public void testSupports_OtherClass_ReturnsFalse() {
        // Act
        boolean result = validator.supports(String.class);

        // Assert
        assertThat(result).isFalse();
    }

    // ==================== DATE RANGE VALIDATION TESTS ====================

    @Test
    public void testValidateForCreate_StartDateAfterEndDate_HasError() {
        // Arrange
        LocalDate endDateBefore = LocalDate.of(2023, 12, 31);
        LocalDate startDateAfter = LocalDate.of(2024, 1, 1);

        feePeriodDto.setStartDate(startDateAfter);
        feePeriodDto.setEndDate(endDateBefore);

        // Act
        validator.validateForCreate(feePeriodDto, errors);

        // Assert
        assertThat(errors.hasErrors()).isTrue();
        assertThat(errors.hasFieldErrors("startDate")).isTrue();
        assertThat(errors.getFieldError("startDate"))
                .isNotNull()
                .extracting("defaultMessage")
                .isEqualTo("Start date cannot be greater than end date");
    }

    @Test
    public void testValidateForCreate_StartDateEqualsEndDate_NoError() {
        // Arrange
        feePeriodDto.setStartDate(startDate);
        feePeriodDto.setEndDate(startDate);
        when(feePeriodDao.findOverlappingPeriods(any(Date.class), any(Date.class), isNull()))
                .thenReturn(Collections.emptyList());

        // Act
        validator.validateForCreate(feePeriodDto, errors);

        // Assert
        assertThat(errors.hasErrors()).isFalse();
    }

    // ==================== DATE OVERLAP VALIDATION TESTS ====================

    @Test
    public void testValidateForCreate_NoOverlappingPeriods_NoError() {
        // Arrange
        Date sqlStartDate = Date.valueOf(startDate);
        Date sqlEndDate = Date.valueOf(endDate);
        when(feePeriodDao.findOverlappingPeriods(eq(sqlStartDate), eq(sqlEndDate), isNull()))
                .thenReturn(Collections.emptyList());

        // Act
        validator.validateForCreate(feePeriodDto, errors);

        // Assert
        assertThat(errors.hasErrors()).isFalse();
        verify(feePeriodDao).findOverlappingPeriods(eq(sqlStartDate), eq(sqlEndDate), isNull());
    }

    @Test
    public void testValidateForCreate_HasOverlappingPeriod_HasError() {
        // Arrange
        Date sqlStartDate = Date.valueOf(startDate);
        Date sqlEndDate = Date.valueOf(endDate);

        FeePeriod overlappingPeriod = new FeePeriod();
        overlappingPeriod.setFeePeriodId(99);
        overlappingPeriod.setStartDate(sqlStartDate);
        overlappingPeriod.setEndDate(sqlEndDate);

        when(feePeriodDao.findOverlappingPeriods(eq(sqlStartDate), eq(sqlEndDate), isNull()))
                .thenReturn(Collections.singletonList(overlappingPeriod));

        // Act
        validator.validateForCreate(feePeriodDto, errors);

        // Assert
        assertThat(errors.hasErrors()).isTrue();
        assertThat(errors.hasGlobalErrors()).isTrue();
        assertThat(errors.getGlobalError())
                .isNotNull()
                .extracting("defaultMessage")
                .asString()
                .contains("Date range overlaps with existing fee periods")
                .contains("Fee period (ID: 99)");
    }

    // ==================== UPDATE VALIDATION TESTS ====================


    @Test
    public void testValidateForUpdate_ExcludesSelfFromOverlapCheck() {
        // Arrange
        Integer existingFeePeriodId = 1;
        Date sqlStartDate = Date.valueOf(startDate);
        Date sqlEndDate = Date.valueOf(endDate);

        // Mock returns empty list, meaning overlap check excludes the current period
        when(feePeriodDao.findOverlappingPeriods(eq(sqlStartDate), eq(sqlEndDate), eq(existingFeePeriodId)))
                .thenReturn(Collections.emptyList());

        // Act
        validator.validateForUpdate(feePeriodDto, existingFeePeriodId, errors);

        // Assert
        assertThat(errors.hasErrors()).isFalse();
        verify(feePeriodDao).findOverlappingPeriods(eq(sqlStartDate), eq(sqlEndDate), eq(existingFeePeriodId));
    }

    @Test
    public void testValidateForUpdate_OverlapsWithOtherPeriod_HasError() {
        // Arrange
        Integer existingFeePeriodId = 1;
        Date sqlStartDate = Date.valueOf(startDate);
        Date sqlEndDate = Date.valueOf(endDate);

        FeePeriod overlappingPeriod = new FeePeriod();
        overlappingPeriod.setFeePeriodId(2);
        overlappingPeriod.setStartDate(sqlStartDate);
        overlappingPeriod.setEndDate(sqlEndDate);

        when(feePeriodDao.findOverlappingPeriods(eq(sqlStartDate), eq(sqlEndDate), eq(existingFeePeriodId)))
                .thenReturn(Collections.singletonList(overlappingPeriod));

        // Act
        validator.validateForUpdate(feePeriodDto, existingFeePeriodId, errors);

        // Assert
        assertThat(errors.hasErrors()).isTrue();
        assertThat(errors.hasGlobalErrors()).isTrue();
        assertThat(errors.getGlobalError())
                .isNotNull()
                .extracting("defaultMessage")
                .asString()
                .contains("Date range overlaps with existing fee periods")
                .contains("Fee period (ID: 2)");
    }

    @Test
    public void testValidateForCreate_OneDayPeriod_NoError() {
        // Arranges
        Date sqlStartDate = Date.valueOf(startDate);
        feePeriodDto.setStartDate(startDate);
        feePeriodDto.setEndDate(startDate); // Same day
        when(feePeriodDao.findOverlappingPeriods(eq(sqlStartDate), eq(sqlStartDate), isNull()))
                .thenReturn(Collections.emptyList());

        // Act
        validator.validateForCreate(feePeriodDto, errors);

        // Assert
        assertThat(errors.hasErrors()).isFalse();
    }
}

