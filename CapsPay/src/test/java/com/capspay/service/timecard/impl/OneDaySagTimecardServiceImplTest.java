package com.capspay.service.timecard.impl;

import com.capspay.dao.timecard.OneDaySagTimecardDao;
import com.capspay.dto.timecard.TotalTrackingKeysUpdateDto;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.NullSource;
import org.junit.jupiter.params.provider.ValueSource;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.Arrays;
import java.util.Collections;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class OneDaySagTimecardServiceImplTest {

    @Mock
    private OneDaySagTimecardDao oneDaySagTimecardDao;

    @InjectMocks
    private OneDaySagTimecardServiceImpl service;

    // ── updateBulkTotalTrackingKeys — validation ──

    @Test
    void updateBulk_shouldThrowWhenListIsNull() {
        assertThatThrownBy(() -> service.updateBulkTotalTrackingKeys(null))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("Update list cannot be null or empty");
    }

    @Test
    void updateBulk_shouldThrowWhenListIsEmpty() {
        assertThatThrownBy(() -> service.updateBulkTotalTrackingKeys(Collections.emptyList()))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("Update list cannot be null or empty");
    }

    @Test
    void updateBulk_shouldThrowWhenTimecardHeaderIdIsNull() {
        TotalTrackingKeysUpdateDto dto = buildDto(null, "GROSS", 1L);
        when(oneDaySagTimecardDao.getEffectiveCostGroupId(any())).thenReturn(null);

        assertThatThrownBy(() -> service.updateBulkTotalTrackingKeys(Collections.singletonList(dto)))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("Timecard Header ID cannot be null");
    }

    @Test
    void updateBulk_shouldThrowWhenSourceIdsIsEmpty() {
        TotalTrackingKeysUpdateDto dto = buildDto(100L, "GROSS");
        dto.setSourceIds(Collections.emptyList());
        when(oneDaySagTimecardDao.getEffectiveCostGroupId(100L)).thenReturn(null);

        assertThatThrownBy(() -> service.updateBulkTotalTrackingKeys(Collections.singletonList(dto)))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("Source IDs cannot be null or empty");
    }

    @Test
    void updateBulk_shouldThrowWhenSourceTypeIsBlank() {
        TotalTrackingKeysUpdateDto dto = buildDto(100L, "  ", 1L);
        when(oneDaySagTimecardDao.getEffectiveCostGroupId(100L)).thenReturn(null);

        assertThatThrownBy(() -> service.updateBulkTotalTrackingKeys(Collections.singletonList(dto)))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("Source Type cannot be null or empty");
    }

    @Test
    void updateBulk_shouldThrowWhenSourceTypeIsInvalid() {
        TotalTrackingKeysUpdateDto dto = buildDto(100L, "FRINGE", 1L);
        when(oneDaySagTimecardDao.getEffectiveCostGroupId(100L)).thenReturn(null);

        assertThatThrownBy(() -> service.updateBulkTotalTrackingKeys(Collections.singletonList(dto)))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("Invalid source type: FRINGE");
    }

    // ── updateBulkTotalTrackingKeys — TK1 cost group validation ──

    @Test
    void updateBulk_shouldThrowWhenTk1NotInCostGroup() {
        TotalTrackingKeysUpdateDto dto = buildDto(100L, "GROSS", 1L);
        dto.setTk1Val("INVALID");

        when(oneDaySagTimecardDao.getEffectiveCostGroupId(100L)).thenReturn(42);
        when(oneDaySagTimecardDao.validateTk1InCostGroup("INVALID", 42)).thenReturn(0);

        assertThatThrownBy(() -> service.updateBulkTotalTrackingKeys(Collections.singletonList(dto)))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("Account value(s) not found in Cost Group Details")
                .hasMessageContaining("INVALID");

        // Should NOT reach the update
        verify(oneDaySagTimecardDao, never()).updateGrossTrackingKeys(any());
    }

    @Test
    void updateBulk_shouldThrowWithMultipleInvalidTk1Values() {
        TotalTrackingKeysUpdateDto dto1 = buildDto(100L, "GROSS", 1L);
        dto1.setTk1Val("BAD1");
        TotalTrackingKeysUpdateDto dto2 = buildDto(100L, "EXPENSE", 2L);
        dto2.setTk1Val("BAD2");

        when(oneDaySagTimecardDao.getEffectiveCostGroupId(100L)).thenReturn(42);
        when(oneDaySagTimecardDao.validateTk1InCostGroup("BAD1", 42)).thenReturn(0);
        when(oneDaySagTimecardDao.validateTk1InCostGroup("BAD2", 42)).thenReturn(0);

        assertThatThrownBy(() -> service.updateBulkTotalTrackingKeys(Arrays.asList(dto1, dto2)))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("BAD1")
                .hasMessageContaining("BAD2");
    }

    @ParameterizedTest
    @NullSource
    @ValueSource(ints = {0})
    void updateBulk_shouldSkipValidationWhenCostGroupIsInvalid(Integer costGroupId) throws Exception {
        TotalTrackingKeysUpdateDto dto = buildDto(100L, "GROSS", 1L);
        dto.setTk1Val("2103");

        when(oneDaySagTimecardDao.getEffectiveCostGroupId(100L)).thenReturn(costGroupId);
        when(oneDaySagTimecardDao.updateGrossTrackingKeys(dto)).thenReturn(1);

        Integer result = service.updateBulkTotalTrackingKeys(Collections.singletonList(dto));

        assertThat(result).isEqualTo(1);
        verify(oneDaySagTimecardDao, never()).validateTk1InCostGroup(any(), any());
    }

    @Test
    void updateBulk_shouldSkipValidationWhenTk1IsBlank() throws Exception {
        TotalTrackingKeysUpdateDto dto = buildDto(100L, "GROSS", 1L);
        dto.setTk1Val("  ");

        when(oneDaySagTimecardDao.getEffectiveCostGroupId(100L)).thenReturn(42);
        when(oneDaySagTimecardDao.updateGrossTrackingKeys(dto)).thenReturn(1);

        Integer result = service.updateBulkTotalTrackingKeys(Collections.singletonList(dto));

        assertThat(result).isEqualTo(1);
        verify(oneDaySagTimecardDao, never()).validateTk1InCostGroup(any(), any());
    }

    @Test
    void updateBulk_shouldValidateDistinctTk1ValuesOnly() throws Exception {
        TotalTrackingKeysUpdateDto dto1 = buildDto(100L, "GROSS", 1L);
        dto1.setTk1Val("2103");
        TotalTrackingKeysUpdateDto dto2 = buildDto(100L, "GROSS", 2L);
        dto2.setTk1Val("2103"); // duplicate

        when(oneDaySagTimecardDao.getEffectiveCostGroupId(100L)).thenReturn(42);
        when(oneDaySagTimecardDao.validateTk1InCostGroup("2103", 42)).thenReturn(1);
        when(oneDaySagTimecardDao.updateGrossTrackingKeys(any())).thenReturn(1);

        service.updateBulkTotalTrackingKeys(Arrays.asList(dto1, dto2));

        // validateTk1 should only be called once for distinct "2103"
        verify(oneDaySagTimecardDao).validateTk1InCostGroup("2103", 42);
    }

    // ── updateBulkTotalTrackingKeys — happy path ──

    @Test
    void updateBulk_shouldRouteGrossToCorrectDao() throws Exception {
        TotalTrackingKeysUpdateDto dto = buildDto(100L, "GROSS", 1L);
        when(oneDaySagTimecardDao.getEffectiveCostGroupId(100L)).thenReturn(null);
        when(oneDaySagTimecardDao.updateGrossTrackingKeys(dto)).thenReturn(1);

        Integer result = service.updateBulkTotalTrackingKeys(Collections.singletonList(dto));

        assertThat(result).isEqualTo(1);
        verify(oneDaySagTimecardDao).updateGrossTrackingKeys(dto);
        verify(oneDaySagTimecardDao, never()).updateExpenseTrackingKeys(any());
        verify(oneDaySagTimecardDao, never()).updateOtherPayTrackingKeys(any());
    }

    @Test
    void updateBulk_shouldRouteExpenseToCorrectDao() throws Exception {
        TotalTrackingKeysUpdateDto dto = buildDto(100L, "EXPENSE", 10L);
        when(oneDaySagTimecardDao.getEffectiveCostGroupId(100L)).thenReturn(null);
        when(oneDaySagTimecardDao.updateExpenseTrackingKeys(dto)).thenReturn(1);

        Integer result = service.updateBulkTotalTrackingKeys(Collections.singletonList(dto));

        assertThat(result).isEqualTo(1);
        verify(oneDaySagTimecardDao).updateExpenseTrackingKeys(dto);
    }

    @Test
    void updateBulk_shouldRouteOtherPayToCorrectDao() throws Exception {
        TotalTrackingKeysUpdateDto dto = buildDto(100L, "OTHER_PAY", 20L);
        when(oneDaySagTimecardDao.getEffectiveCostGroupId(100L)).thenReturn(null);
        when(oneDaySagTimecardDao.updateOtherPayTrackingKeys(dto)).thenReturn(1);

        Integer result = service.updateBulkTotalTrackingKeys(Collections.singletonList(dto));

        assertThat(result).isEqualTo(1);
        verify(oneDaySagTimecardDao).updateOtherPayTrackingKeys(dto);
    }

    @Test
    void updateBulk_shouldSumResultsAcrossMultipleRows() throws Exception {
        TotalTrackingKeysUpdateDto grossDto = buildDto(100L, "GROSS", 1L, 2L);
        TotalTrackingKeysUpdateDto expenseDto = buildDto(100L, "EXPENSE", 10L);

        when(oneDaySagTimecardDao.getEffectiveCostGroupId(100L)).thenReturn(null);
        when(oneDaySagTimecardDao.updateGrossTrackingKeys(grossDto)).thenReturn(2);
        when(oneDaySagTimecardDao.updateExpenseTrackingKeys(expenseDto)).thenReturn(1);

        Integer result = service.updateBulkTotalTrackingKeys(Arrays.asList(grossDto, expenseDto));

        assertThat(result).isEqualTo(3);
    }

    @Test
    void updateBulk_shouldHandleNullDaoResult() throws Exception {
        TotalTrackingKeysUpdateDto dto = buildDto(100L, "GROSS", 1L);
        when(oneDaySagTimecardDao.getEffectiveCostGroupId(100L)).thenReturn(null);
        when(oneDaySagTimecardDao.updateGrossTrackingKeys(dto)).thenReturn(null);

        Integer result = service.updateBulkTotalTrackingKeys(Collections.singletonList(dto));

        assertThat(result).isEqualTo(0);
    }

    // ── Helper ──

    private TotalTrackingKeysUpdateDto buildDto(Long timecardHeaderId, String sourceType, Long... sourceIds) {
        TotalTrackingKeysUpdateDto dto = new TotalTrackingKeysUpdateDto();
        dto.setTimecardHeaderId(timecardHeaderId);
        dto.setSourceType(sourceType);
        dto.setSourceIds(Arrays.asList(sourceIds));
        dto.setUpdatedBy("testUser");
        return dto;
    }
}
