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
import java.util.Calendar;
import java.util.Collections;
import java.util.Date;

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
    private Date startDate;
    private Date endDate;

    @BeforeEach
    public void setUp() {
        validator = new FeePeriodValidator(feePeriodDao);

        Calendar calendar = Calendar.getInstance();
        calendar.set(2024, Calendar.JANUARY, 1, 0, 0, 0);
        calendar.set(Calendar.MILLISECOND, 0);
        startDate = calendar.getTime();

        calendar.set(2024, Calendar.DECEMBER, 31, 0, 0, 0);
        endDate = calendar.getTime();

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
        Calendar calendar = Calendar.getInstance();
        calendar.set(2024, Calendar.DECEMBER, 31, 0, 0, 0);
        feePeriodDto.setStartDate(calendar.getTime());

        calendar.set(2024, Calendar.JANUARY, 1, 0, 0, 0);
        feePeriodDto.setEndDate(calendar.getTime());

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
        when(feePeriodDao.findOverlappingPeriods(eq(startDate), eq(endDate), isNull()))
                .thenReturn(Collections.emptyList());

        // Act
        validator.validateForCreate(feePeriodDto, errors);

        // Assert
        assertThat(errors.hasErrors()).isFalse();
        verify(feePeriodDao).findOverlappingPeriods(eq(startDate), eq(endDate), isNull());
    }

    @Test
    public void testValidateForCreate_HasOverlappingPeriod_HasError() {
        // Arrange
        FeePeriod overlappingPeriod = new FeePeriod();
        overlappingPeriod.setFeePeriodId(99);
        overlappingPeriod.setStartDate(startDate);
        overlappingPeriod.setEndDate(endDate);

        when(feePeriodDao.findOverlappingPeriods(eq(startDate), eq(endDate), isNull()))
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

        // Mock returns empty list, meaning overlap check excludes the current period
        when(feePeriodDao.findOverlappingPeriods(eq(startDate), eq(endDate), eq(existingFeePeriodId)))
                .thenReturn(Collections.emptyList());

        // Act
        validator.validateForUpdate(feePeriodDto, existingFeePeriodId, errors);

        // Assert
        assertThat(errors.hasErrors()).isFalse();
        verify(feePeriodDao).findOverlappingPeriods(eq(startDate), eq(endDate), eq(existingFeePeriodId));
    }

    @Test
    public void testValidateForUpdate_OverlapsWithOtherPeriod_HasError() {
        // Arrange
        Integer existingFeePeriodId = 1;

        FeePeriod overlappingPeriod = new FeePeriod();
        overlappingPeriod.setFeePeriodId(2);
        overlappingPeriod.setStartDate(startDate);
        overlappingPeriod.setEndDate(endDate);

        when(feePeriodDao.findOverlappingPeriods(eq(startDate), eq(endDate), eq(existingFeePeriodId)))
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
        // Arrange
        feePeriodDto.setStartDate(startDate);
        feePeriodDto.setEndDate(startDate); // Same day
        when(feePeriodDao.findOverlappingPeriods(eq(startDate), eq(startDate), isNull()))
                .thenReturn(Collections.emptyList());

        // Act
        validator.validateForCreate(feePeriodDto, errors);

        // Assert
        assertThat(errors.hasErrors()).isFalse();
    }
}

