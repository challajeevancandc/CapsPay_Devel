package com.capspay.service.setup.impl;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.setup.FeePeriodDao;
import com.capspay.dto.setup.FeePeriodDto;
import com.capspay.mapper.setup.FeePeriodMapper;
import com.capspay.model.setup.FeePeriod;
import com.capspay.validator.setup.FeePeriodValidator;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.validation.Errors;

import java.math.BigDecimal;
import java.sql.Date;
import java.time.LocalDate;
import java.util.Arrays;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.doAnswer;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

/**
 * Unit tests for FeePeriodServiceImpl
 * Tests all CRUD operations and validation scenarios
 *
 * @author CAPSPay
 */
@ExtendWith(MockitoExtension.class)
public class FeePeriodServiceImplTest {

    @Mock
    private FeePeriodDao feePeriodDao;

    @Mock
    private FeePeriodMapper feePeriodMapper;

    @Mock
    private FeePeriodValidator feePeriodValidator;

    @Mock
    private CommonDao commonDao;

    @InjectMocks
    private FeePeriodServiceImpl feePeriodService;

    private FeePeriodDto feePeriodDto;
    private FeePeriod feePeriod;
    private LocalDate startDate;
    private LocalDate endDate;

    @BeforeEach
    public void setUp() {
        startDate = LocalDate.of(2024, 1, 1);
        endDate = LocalDate.of(2024, 12, 31);

        feePeriodDto = new FeePeriodDto();
        feePeriodDto.setStartDate(startDate);
        feePeriodDto.setEndDate(endDate);
        feePeriodDto.setCapAmount(new BigDecimal("10000.00"));
        feePeriodDto.setDeleted(0);
        feePeriodDto.setUpdateCount(0);

        feePeriod = new FeePeriod();
        feePeriod.setFeePeriodId(1);
        feePeriod.setStartDate(Date.valueOf(startDate));
        feePeriod.setEndDate(Date.valueOf(endDate));
        feePeriod.setCapAmount(new BigDecimal("10000.00"));
        feePeriod.setDeleted(0);
        feePeriod.setUpdateCount(0);
    }

    // ==================== CREATE TESTS ====================

    @Test
    public void testCreateFeePeriod_Success() {
        // Arrange
        when(feePeriodMapper.toEntity(feePeriodDto)).thenReturn(feePeriod);
        when(feePeriodDao.saveOrUpdateFeePeriod(feePeriod)).thenReturn(feePeriod);
        when(feePeriodMapper.toDto(feePeriod)).thenReturn(feePeriodDto);

        // Act
        FeePeriodDto result = feePeriodService.createFeePeriod(feePeriodDto);

        // Assert
        assertThat(result).isNotNull();
        assertThat(result.getStartDate()).isEqualTo(startDate);
        assertThat(result.getEndDate()).isEqualTo(endDate);
        assertThat(result.getCapAmount()).isEqualByComparingTo(new BigDecimal("10000.00"));

        verify(feePeriodValidator).validateForCreate(eq(feePeriodDto), any(Errors.class));
        verify(feePeriodMapper).toEntity(feePeriodDto);
        verify(feePeriodDao).saveOrUpdateFeePeriod(feePeriod);
        verify(feePeriodMapper).toDto(feePeriod);
    }

    @Test
    public void testCreateFeePeriod_ValidationFailure() {
        // Arrange
        doAnswer(invocation -> {
            Errors errors = invocation.getArgument(1);
            errors.rejectValue("startDate", "", "Start date is required");
            return null;
        }).when(feePeriodValidator).validateForCreate(eq(feePeriodDto), any(Errors.class));

        // Act & Assert
        assertThatThrownBy(() -> feePeriodService.createFeePeriod(feePeriodDto))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("Start date is required");

        verify(feePeriodValidator).validateForCreate(eq(feePeriodDto), any(Errors.class));
        verify(feePeriodMapper, never()).toEntity(any());
        verify(feePeriodDao, never()).saveOrUpdateFeePeriod(any());
    }

    @Test
    public void testCreateFeePeriod_MultipleValidationErrors() {
        // Arrange
        doAnswer(invocation -> {
            Errors errors = invocation.getArgument(1);
            errors.rejectValue("startDate", "", "Start date is required");
            errors.rejectValue("endDate", "", "End date is required");
            errors.rejectValue("capAmount", "", "Cap amount must be non-negative");
            return null;
        }).when(feePeriodValidator).validateForCreate(eq(feePeriodDto), any(Errors.class));

        // Act & Assert
        assertThatThrownBy(() -> feePeriodService.createFeePeriod(feePeriodDto))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("Start date is required")
                .hasMessageContaining("End date is required")
                .hasMessageContaining("Cap amount must be non-negative");

        verify(feePeriodValidator).validateForCreate(eq(feePeriodDto), any(Errors.class));
        verify(feePeriodDao, never()).saveOrUpdateFeePeriod(any());
    }

    // ==================== UPDATE TESTS ====================

    @Test
    public void testUpdateFeePeriod_Success() {
        // Arrange
        feePeriodDto.setFeePeriodId(1);

        FeePeriod existingFeePeriod = new FeePeriod();
        existingFeePeriod.setFeePeriodId(1);
        existingFeePeriod.setStartDate(Date.valueOf(startDate));
        existingFeePeriod.setEndDate(Date.valueOf(endDate));
        existingFeePeriod.setCapAmount(new BigDecimal("10000.00"));
        existingFeePeriod.setDeleted(0);
        existingFeePeriod.setUpdateCount(0);

        FeePeriod updatedFeePeriod = new FeePeriod();
        updatedFeePeriod.setFeePeriodId(1);
        updatedFeePeriod.setStartDate(Date.valueOf(startDate));
        updatedFeePeriod.setEndDate(Date.valueOf(endDate));
        updatedFeePeriod.setCapAmount(new BigDecimal("15000.00"));
        updatedFeePeriod.setDeleted(0);
        updatedFeePeriod.setUpdateCount(1);

        FeePeriodDto updatedDto = new FeePeriodDto();
        updatedDto.setFeePeriodId(1);
        updatedDto.setCapAmount(new BigDecimal("15000.00"));
        updatedDto.setUpdateCount(1);

        when(feePeriodDao.findById(1)).thenReturn(existingFeePeriod);
        when(feePeriodDao.saveOrUpdateFeePeriod(existingFeePeriod)).thenReturn(updatedFeePeriod);
        when(feePeriodMapper.toDto(updatedFeePeriod)).thenReturn(updatedDto);

        // Act
        FeePeriodDto result = feePeriodService.updateFeePeriod(feePeriodDto);

        // Assert
        assertThat(result).isNotNull();
        assertThat(result.getFeePeriodId()).isEqualTo(1);
        assertThat(result.getCapAmount()).isEqualByComparingTo(new BigDecimal("15000.00"));

        verify(feePeriodDao).findById(1);
        verify(feePeriodValidator).validateForUpdate(eq(feePeriodDto), eq(1), any(Errors.class));
        verify(feePeriodMapper).updateEntityFromDto(feePeriodDto, existingFeePeriod);
        verify(feePeriodDao).saveOrUpdateFeePeriod(existingFeePeriod);
        verify(feePeriodMapper).toDto(updatedFeePeriod);
    }

    @Test
    public void testUpdateFeePeriod_NotFound() {
        // Arrange
        feePeriodDto.setFeePeriodId(999);
        when(feePeriodDao.findById(999)).thenReturn(null);

        // Act & Assert
        assertThatThrownBy(() -> feePeriodService.updateFeePeriod(feePeriodDto))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("Fee period not found with ID: 999");

        verify(feePeriodDao).findById(999);
        verify(feePeriodValidator, never()).validateForUpdate(any(), anyInt(), any());
        verify(feePeriodDao, never()).saveOrUpdateFeePeriod(any());
    }

    @Test
    public void testUpdateFeePeriod_AlreadyDeleted() {
        // Arrange
        feePeriodDto.setFeePeriodId(1);

        FeePeriod deletedFeePeriod = new FeePeriod();
        deletedFeePeriod.setFeePeriodId(1);
        deletedFeePeriod.setDeleted(1);

        when(feePeriodDao.findById(1)).thenReturn(deletedFeePeriod);

        // Act & Assert
        assertThatThrownBy(() -> feePeriodService.updateFeePeriod(feePeriodDto))
                .isInstanceOf(IllegalStateException.class)
                .hasMessageContaining("Cannot update a deleted fee period");

        verify(feePeriodDao).findById(1);
        verify(feePeriodValidator, never()).validateForUpdate(any(), anyInt(), any());
        verify(feePeriodDao, never()).saveOrUpdateFeePeriod(any());
    }

    @Test
    public void testUpdateFeePeriod_ValidationFailure() {
        // Arrange
        feePeriodDto.setFeePeriodId(1);

        FeePeriod existingFeePeriod = new FeePeriod();
        existingFeePeriod.setFeePeriodId(1);
        existingFeePeriod.setDeleted(0);
        existingFeePeriod.setUpdateCount(0);

        when(feePeriodDao.findById(1)).thenReturn(existingFeePeriod);

        doAnswer(invocation -> {
            Errors errors = invocation.getArgument(2);
            errors.rejectValue("endDate", "", "End date must be after start date");
            return null;
        }).when(feePeriodValidator).validateForUpdate(eq(feePeriodDto), eq(1), any(Errors.class));

        // Act & Assert
        assertThatThrownBy(() -> feePeriodService.updateFeePeriod(feePeriodDto))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("End date must be after start date");

        verify(feePeriodDao).findById(1);
        verify(feePeriodValidator).validateForUpdate(eq(feePeriodDto), eq(1), any(Errors.class));
        verify(feePeriodDao, never()).saveOrUpdateFeePeriod(any());
    }

    @Test
    public void testUpdateFeePeriod_ConcurrencyConflict() {
        // Arrange
        feePeriodDto.setFeePeriodId(1);
        feePeriodDto.setUpdateCount(0);

        FeePeriod existingFeePeriod = new FeePeriod();
        existingFeePeriod.setFeePeriodId(1);
        existingFeePeriod.setDeleted(0);
        existingFeePeriod.setUpdateCount(5); // Different update count

        when(feePeriodDao.findById(1)).thenReturn(existingFeePeriod);

        // Act & Assert
        assertThatThrownBy(() -> feePeriodService.updateFeePeriod(feePeriodDto))
                .isInstanceOf(IllegalStateException.class)
                .hasMessageContaining("Fee period has been modified by another user");

        verify(feePeriodDao).findById(1);
        verify(feePeriodValidator).validateForUpdate(eq(feePeriodDto), eq(1), any(Errors.class));
        verify(feePeriodMapper, never()).updateEntityFromDto(any(), any());
        verify(feePeriodDao, never()).saveOrUpdateFeePeriod(any());
    }

    // ==================== DELETE TESTS ====================

    @Test
    public void testDeleteFeePeriod_Success() {
        // Arrange
        Integer feePeriodId = 1;

        FeePeriod existingFeePeriod = new FeePeriod();
        existingFeePeriod.setFeePeriodId(feePeriodId);
        existingFeePeriod.setDeleted(0);

        when(feePeriodDao.findById(feePeriodId)).thenReturn(existingFeePeriod);

        // Act
        feePeriodService.deleteFeePeriod(feePeriodId);

        // Assert
        verify(feePeriodDao).findById(feePeriodId);
        verify(feePeriodDao).deleteFeePeriod(feePeriodId);
    }

    @Test
    public void testDeleteFeePeriod_NotFound() {
        // Arrange
        Integer feePeriodId = 999;
        when(feePeriodDao.findById(feePeriodId)).thenReturn(null);

        // Act & Assert
        assertThatThrownBy(() -> feePeriodService.deleteFeePeriod(feePeriodId))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("Fee period not found with ID: 999");

        verify(feePeriodDao).findById(feePeriodId);
        verify(feePeriodDao, never()).deleteFeePeriod(anyInt());
    }

    @Test
    public void testDeleteFeePeriod_AlreadyDeleted() {
        // Arrange
        Integer feePeriodId = 1;

        FeePeriod deletedFeePeriod = new FeePeriod();
        deletedFeePeriod.setFeePeriodId(feePeriodId);
        deletedFeePeriod.setDeleted(1);

        when(feePeriodDao.findById(feePeriodId)).thenReturn(deletedFeePeriod);

        // Act & Assert
        assertThatThrownBy(() -> feePeriodService.deleteFeePeriod(feePeriodId))
                .isInstanceOf(IllegalStateException.class)
                .hasMessageContaining("Fee period is already deleted");

        verify(feePeriodDao).findById(feePeriodId);
        verify(feePeriodDao, never()).deleteFeePeriod(anyInt());
    }

    // ==================== GET TESTS ====================

    @Test
    public void testGetFeePeriodList_AllActive() {
        // Arrange
        FeePeriod feePeriod1 = new FeePeriod();
        feePeriod1.setFeePeriodId(1);
        feePeriod1.setStartDate(Date.valueOf(startDate));
        feePeriod1.setEndDate(Date.valueOf(endDate));

        LocalDate startDate2025 = LocalDate.of(2025, 1, 1);
        LocalDate endDate2025 = LocalDate.of(2025, 12, 31);

        FeePeriod feePeriod2 = new FeePeriod();
        feePeriod2.setFeePeriodId(2);
        feePeriod2.setStartDate(Date.valueOf(startDate2025));
        feePeriod2.setEndDate(Date.valueOf(endDate2025));

        List<FeePeriod> feePeriods = Arrays.asList(feePeriod1, feePeriod2);

        FeePeriodDto dto1 = new FeePeriodDto();
        dto1.setFeePeriodId(1);

        FeePeriodDto dto2 = new FeePeriodDto();
        dto2.setFeePeriodId(2);

        when(feePeriodDao.findAllActive()).thenReturn(feePeriods);
        when(feePeriodMapper.toDto(feePeriod1)).thenReturn(dto1);
        when(feePeriodMapper.toDto(feePeriod2)).thenReturn(dto2);

        // Act
        List<FeePeriodDto> result = feePeriodService.getFeePeriodList(null);

        // Assert
        assertThat(result).isNotNull();
        assertThat(result).hasSize(2);
        assertThat(result.get(0).getFeePeriodId()).isEqualTo(1);
        assertThat(result.get(1).getFeePeriodId()).isEqualTo(2);

        verify(feePeriodDao).findAllActive();
        verify(feePeriodDao, never()).findAllActiveByYear(anyInt());
        verify(feePeriodMapper).toDto(feePeriod1);
        verify(feePeriodMapper).toDto(feePeriod2);
    }

    @Test
    public void testGetFeePeriodList_FilteredByYear() {
        // Arrange
        Integer year = 2024;

        FeePeriod feePeriod1 = new FeePeriod();
        feePeriod1.setFeePeriodId(1);
        feePeriod1.setStartDate(Date.valueOf(startDate));
        feePeriod1.setEndDate(Date.valueOf(endDate));

        List<FeePeriod> feePeriods = java.util.Collections.singletonList(feePeriod1);

        FeePeriodDto dto1 = new FeePeriodDto();
        dto1.setFeePeriodId(1);

        when(feePeriodDao.findAllActiveByYear(year)).thenReturn(feePeriods);
        when(feePeriodMapper.toDto(feePeriod1)).thenReturn(dto1);

        // Act
        List<FeePeriodDto> result = feePeriodService.getFeePeriodList(year);

        // Assert
        assertThat(result).isNotNull();
        assertThat(result).hasSize(1);
        assertThat(result.get(0).getFeePeriodId()).isEqualTo(1);

        verify(feePeriodDao).findAllActiveByYear(year);
        verify(feePeriodDao, never()).findAllActive();
        verify(feePeriodMapper).toDto(feePeriod1);
    }

    @Test
    public void testGetFeePeriodList_EmptyList() {
        // Arrange
        when(feePeriodDao.findAllActive()).thenReturn(java.util.Collections.emptyList());

        // Act
        List<FeePeriodDto> result = feePeriodService.getFeePeriodList(null);

        // Assert
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();

        verify(feePeriodDao).findAllActive();
    }

    @Test
    public void testGetDistinctYears_Success() {
        // Arrange
        List<Integer> expectedYears = Arrays.asList(2025, 2024, 2023);
        when(feePeriodDao.findDistinctYears()).thenReturn(expectedYears);

        // Act
        List<Integer> result = feePeriodService.getDistinctYears();

        // Assert
        assertThat(result).isNotNull();
        assertThat(result).hasSize(3);
        assertThat(result).containsExactly(2025, 2024, 2023);

        verify(feePeriodDao).findDistinctYears();
    }

    @Test
    public void testGetDistinctYears_EmptyList() {
        // Arrange
        when(feePeriodDao.findDistinctYears()).thenReturn(java.util.Collections.emptyList());

        // Act
        List<Integer> result = feePeriodService.getDistinctYears();

        // Assert
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();

        verify(feePeriodDao).findDistinctYears();
    }

    // ==================== EDGE CASE TESTS ====================

    @Test
    public void testUpdateFeePeriod_BothUpdateCountsNull() {
        // Arrange - when both updateCounts are null, no concurrency check should fail
        feePeriodDto.setFeePeriodId(1);
        feePeriodDto.setUpdateCount(null);

        FeePeriod existingFeePeriod = new FeePeriod();
        existingFeePeriod.setFeePeriodId(1);
        existingFeePeriod.setDeleted(0);
        existingFeePeriod.setUpdateCount(null);

        FeePeriod updatedFeePeriod = new FeePeriod();
        updatedFeePeriod.setFeePeriodId(1);
        updatedFeePeriod.setUpdateCount(1);

        FeePeriodDto updatedDto = new FeePeriodDto();
        updatedDto.setFeePeriodId(1);

        when(feePeriodDao.findById(1)).thenReturn(existingFeePeriod);
        when(feePeriodDao.saveOrUpdateFeePeriod(existingFeePeriod)).thenReturn(updatedFeePeriod);
        when(feePeriodMapper.toDto(updatedFeePeriod)).thenReturn(updatedDto);

        // Act
        FeePeriodDto result = feePeriodService.updateFeePeriod(feePeriodDto);

        // Assert
        assertThat(result).isNotNull();

        verify(feePeriodDao).findById(1);
        verify(feePeriodValidator).validateForUpdate(eq(feePeriodDto), eq(1), any(Errors.class));
        verify(feePeriodMapper).updateEntityFromDto(feePeriodDto, existingFeePeriod);
        verify(feePeriodDao).saveOrUpdateFeePeriod(existingFeePeriod);
    }

    @Test
    public void testUpdateFeePeriod_DtoUpdateCountNull() {
        // Arrange - when DTO updateCount is null, no concurrency exception should be thrown
        feePeriodDto.setFeePeriodId(1);
        feePeriodDto.setUpdateCount(null);

        FeePeriod existingFeePeriod = new FeePeriod();
        existingFeePeriod.setFeePeriodId(1);
        existingFeePeriod.setDeleted(0);
        existingFeePeriod.setUpdateCount(5);

        FeePeriod updatedFeePeriod = new FeePeriod();
        updatedFeePeriod.setFeePeriodId(1);

        FeePeriodDto updatedDto = new FeePeriodDto();
        updatedDto.setFeePeriodId(1);

        when(feePeriodDao.findById(1)).thenReturn(existingFeePeriod);
        when(feePeriodDao.saveOrUpdateFeePeriod(existingFeePeriod)).thenReturn(updatedFeePeriod);
        when(feePeriodMapper.toDto(updatedFeePeriod)).thenReturn(updatedDto);

        // Act
        FeePeriodDto result = feePeriodService.updateFeePeriod(feePeriodDto);

        // Assert
        assertThat(result).isNotNull();

        verify(feePeriodDao).findById(1);
        verify(feePeriodValidator).validateForUpdate(eq(feePeriodDto), eq(1), any(Errors.class));
        verify(feePeriodMapper).updateEntityFromDto(feePeriodDto, existingFeePeriod);
        verify(feePeriodDao).saveOrUpdateFeePeriod(existingFeePeriod);
    }

    @Test
    public void testUpdateFeePeriod_ExistingUpdateCountNull() {
        // Arrange - when existing updateCount is null, no concurrency exception should be thrown
        feePeriodDto.setFeePeriodId(1);
        feePeriodDto.setUpdateCount(0);

        FeePeriod existingFeePeriod = new FeePeriod();
        existingFeePeriod.setFeePeriodId(1);
        existingFeePeriod.setDeleted(0);
        existingFeePeriod.setUpdateCount(null);

        FeePeriod updatedFeePeriod = new FeePeriod();
        updatedFeePeriod.setFeePeriodId(1);

        FeePeriodDto updatedDto = new FeePeriodDto();
        updatedDto.setFeePeriodId(1);

        when(feePeriodDao.findById(1)).thenReturn(existingFeePeriod);
        when(feePeriodDao.saveOrUpdateFeePeriod(existingFeePeriod)).thenReturn(updatedFeePeriod);
        when(feePeriodMapper.toDto(updatedFeePeriod)).thenReturn(updatedDto);

        // Act
        FeePeriodDto result = feePeriodService.updateFeePeriod(feePeriodDto);

        // Assert
        assertThat(result).isNotNull();

        verify(feePeriodDao).findById(1);
        verify(feePeriodValidator).validateForUpdate(eq(feePeriodDto), eq(1), any(Errors.class));
        verify(feePeriodMapper).updateEntityFromDto(feePeriodDto, existingFeePeriod);
        verify(feePeriodDao).saveOrUpdateFeePeriod(existingFeePeriod);
    }

    @Test
    public void testCreateFeePeriod_NullDto() {
        // Arrange
        FeePeriodDto nullDto = null;

        // Mock the validator to throw exception for null DTO (realistic behavior)
        doAnswer(invocation -> {
            Errors errors = invocation.getArgument(1);
            errors.reject("", "Fee period cannot be null");
            return null;
        }).when(feePeriodValidator).validateForCreate(eq(null), any(Errors.class));

        // Act & Assert
        assertThatThrownBy(() -> feePeriodService.createFeePeriod(nullDto))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("Fee period cannot be null");

        verify(feePeriodValidator).validateForCreate(eq(null), any(Errors.class));
        verify(feePeriodMapper, never()).toEntity(any());
        verify(feePeriodDao, never()).saveOrUpdateFeePeriod(any());
    }

    @Test
    public void testUpdateFeePeriod_NullFeePeriodId() {
        // Arrange
        feePeriodDto.setFeePeriodId(null);
        when(feePeriodDao.findById(null)).thenReturn(null);

        // Act & Assert
        assertThatThrownBy(() -> feePeriodService.updateFeePeriod(feePeriodDto))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("Fee period not found with ID: null");

        verify(feePeriodDao).findById(null);
    }

    @Test
    public void testDeleteFeePeriod_NullId() {
        // Arrange
        when(feePeriodDao.findById(null)).thenReturn(null);

        // Act & Assert
        assertThatThrownBy(() -> feePeriodService.deleteFeePeriod(null))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("Fee period not found with ID: null");

        verify(feePeriodDao).findById(null);
    }

    // ==================== GET FEE PERIOD BY DATE TESTS ====================

    @Test
    public void testGetFeePeriodByDate_Success() {
        // Arrange
        java.util.Date testDate = new java.util.Date();
        BigDecimal expectedCapAmount = new BigDecimal("15000.00");

        FeePeriod feePeriodEntity = new FeePeriod();
        feePeriodEntity.setFeePeriodId(1);
        feePeriodEntity.setCapAmount(expectedCapAmount);
        feePeriodEntity.setStartDate(Date.valueOf(startDate));
        feePeriodEntity.setEndDate(Date.valueOf(endDate));

        FeePeriodDto expectedDto = new FeePeriodDto();
        expectedDto.setFeePeriodId(1);
        expectedDto.setCapAmount(expectedCapAmount);
        expectedDto.setStartDate(startDate);
        expectedDto.setEndDate(endDate);

        when(feePeriodDao.findByDate(testDate)).thenReturn(feePeriodEntity);
        when(feePeriodMapper.toDto(feePeriodEntity)).thenReturn(expectedDto);

        // Act
        java.util.Optional<FeePeriodDto> result = feePeriodService.getFeePeriodByDate(testDate);

        // Assert
        assertThat(result).isPresent();
        assertThat(result.get().getFeePeriodId()).isEqualTo(1);
        assertThat(result.get().getCapAmount()).isEqualByComparingTo(expectedCapAmount);
        assertThat(result.get().getStartDate()).isEqualTo(startDate);
        assertThat(result.get().getEndDate()).isEqualTo(endDate);

        verify(feePeriodDao).findByDate(testDate);
        verify(feePeriodMapper).toDto(feePeriodEntity);
    }

    @Test
    public void testGetFeePeriodByDate_NoFeePeriodFound() {
        // Arrange
        java.util.Date testDate = new java.util.Date();
        when(feePeriodDao.findByDate(testDate)).thenReturn(null);

        // Act
        java.util.Optional<FeePeriodDto> result = feePeriodService.getFeePeriodByDate(testDate);

        // Assert
        assertThat(result).isEmpty();

        verify(feePeriodDao).findByDate(testDate);
        verify(feePeriodMapper, never()).toDto(any());
    }

    @Test
    public void testGetFeePeriodByDate_NullDate() {
        // Arrange
        java.util.Date nullDate = null;

        // Act & Assert
        assertThatThrownBy(() -> feePeriodService.getFeePeriodByDate(nullDate))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("Date cannot be null");

        verify(feePeriodDao, never()).findByDate(any());
    }

    @Test
    public void testGetFeePeriodByDate_MapperReturnsNull() {
        // Arrange - edge case where mapper might return null
        java.util.Date testDate = new java.util.Date();

        FeePeriod feePeriodEntity = new FeePeriod();
        feePeriodEntity.setFeePeriodId(1);

        when(feePeriodDao.findByDate(testDate)).thenReturn(feePeriodEntity);
        when(feePeriodMapper.toDto(feePeriodEntity)).thenReturn(null);

        // Act
        java.util.Optional<FeePeriodDto> result = feePeriodService.getFeePeriodByDate(testDate);

        // Assert
        assertThat(result).isEmpty();

        verify(feePeriodDao).findByDate(testDate);
        verify(feePeriodMapper).toDto(feePeriodEntity);
    }

    @Test
    public void testGetFeePeriodByDate_AllFieldsPopulated() {
        // Arrange
        java.util.Date testDate = new java.util.Date();
        BigDecimal capAmount = new BigDecimal("20000.00");

        FeePeriod feePeriodEntity = new FeePeriod();
        feePeriodEntity.setFeePeriodId(5);
        feePeriodEntity.setCapAmount(capAmount);
        feePeriodEntity.setStartDate(Date.valueOf(startDate));
        feePeriodEntity.setEndDate(Date.valueOf(endDate));
        feePeriodEntity.setDeleted(0);
        feePeriodEntity.setUpdateCount(3);

        FeePeriodDto expectedDto = new FeePeriodDto();
        expectedDto.setFeePeriodId(5);
        expectedDto.setCapAmount(capAmount);
        expectedDto.setStartDate(startDate);
        expectedDto.setEndDate(endDate);
        expectedDto.setDeleted(0);
        expectedDto.setUpdateCount(3);

        when(feePeriodDao.findByDate(testDate)).thenReturn(feePeriodEntity);
        when(feePeriodMapper.toDto(feePeriodEntity)).thenReturn(expectedDto);

        // Act
        java.util.Optional<FeePeriodDto> result = feePeriodService.getFeePeriodByDate(testDate);

        // Assert
        assertThat(result).isPresent();
        FeePeriodDto dto = result.get();
        assertThat(dto.getFeePeriodId()).isEqualTo(5);
        assertThat(dto.getCapAmount()).isEqualByComparingTo(capAmount);
        assertThat(dto.getStartDate()).isEqualTo(startDate);
        assertThat(dto.getEndDate()).isEqualTo(endDate);
        assertThat(dto.getDeleted()).isEqualTo(0);
        assertThat(dto.getUpdateCount()).isEqualTo(3);

        verify(feePeriodDao).findByDate(testDate);
        verify(feePeriodMapper).toDto(feePeriodEntity);
    }
}

