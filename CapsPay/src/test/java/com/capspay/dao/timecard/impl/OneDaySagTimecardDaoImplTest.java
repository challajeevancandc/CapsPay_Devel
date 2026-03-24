package com.capspay.dao.timecard.impl;

import com.capspay.dto.timecard.OneDaySagTotalDto;
import com.capspay.dto.timecard.TotalTrackingKeysUpdateDto;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.mybatis.spring.SqlSessionTemplate;

import javax.persistence.EntityManager;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.anyMap;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class OneDaySagTimecardDaoImplTest {

    @Mock
    private EntityManager entityManager;

    @Mock
    private SqlSessionTemplate sessionTemplate;

    @InjectMocks
    private OneDaySagTimecardDaoImpl dao;

    // ── getPayDetails ──

    @Test
    void getPayDetails_shouldReturnTotalDtoList() {
        // Arrange
        Long timecardHeaderId = 100L;
        OneDaySagTotalDto dto = new OneDaySagTotalDto();
        dto.setKeyField("Gross Pay");
        dto.setSourceType("GROSS");
        when(sessionTemplate.selectList(eq("oneDaySagTimecardSqlMap.getPayDetails"), eq(timecardHeaderId)))
                .thenReturn(Collections.singletonList(dto));

        // Act
        List<OneDaySagTotalDto> result = dao.getPayDetails(timecardHeaderId);

        // Assert
        assertThat(result).isNotNull().hasSize(1);
        assertThat(result.get(0).getSourceType()).isEqualTo("GROSS");
        verify(sessionTemplate).selectList(eq("oneDaySagTimecardSqlMap.getPayDetails"), eq(timecardHeaderId));
    }

    @Test
    void getPayDetails_shouldReturnEmptyList() {
        // Arrange
        when(sessionTemplate.selectList(eq("oneDaySagTimecardSqlMap.getPayDetails"), eq(999L)))
                .thenReturn(Collections.emptyList());

        // Act
        List<OneDaySagTotalDto> result = dao.getPayDetails(999L);

        // Assert
        assertThat(result).isNotNull().isEmpty();
    }

    @Test
    void updateGrossTrackingKeys_shouldReturnUpdatedCount() {
        // Arrange
        TotalTrackingKeysUpdateDto dto = buildUpdateDto("GROSS", 100L, 1L, 2L);
        when(sessionTemplate.update(eq("oneDaySagTimecardSqlMap.updateGrossTrackingKeys"), eq(dto)))
                .thenReturn(2);

        // Act
        Integer result = dao.updateGrossTrackingKeys(dto);

        // Assert
        assertThat(result).isEqualTo(2);
        verify(sessionTemplate).update(eq("oneDaySagTimecardSqlMap.updateGrossTrackingKeys"), eq(dto));
    }

    @Test
    void updateExpenseTrackingKeys_shouldReturnUpdatedCount() {
        // Arrange
        TotalTrackingKeysUpdateDto dto = buildUpdateDto("EXPENSE", 100L, 10L);
        when(sessionTemplate.update(eq("oneDaySagTimecardSqlMap.updateExpenseTrackingKeys"), eq(dto)))
                .thenReturn(1);

        // Act
        Integer result = dao.updateExpenseTrackingKeys(dto);

        // Assert
        assertThat(result).isEqualTo(1);
    }

    @Test
    void updateOtherPayTrackingKeys_shouldReturnUpdatedCount() {
        // Arrange
        TotalTrackingKeysUpdateDto dto = buildUpdateDto("OTHER_PAY", 100L, 20L);
        when(sessionTemplate.update(eq("oneDaySagTimecardSqlMap.updateOtherPayTrackingKeys"), eq(dto)))
                .thenReturn(1);

        // Act
        Integer result = dao.updateOtherPayTrackingKeys(dto);

        // Assert
        assertThat(result).isEqualTo(1);
    }

    // ── getEffectiveCostGroupId ──

    @Test
    void getEffectiveCostGroupId_shouldReturnCostGroupId() {
        // Arrange
        when(sessionTemplate.selectOne(eq("oneDaySagTimecardSqlMap.getEffectiveCostGroupId"), eq(100L)))
                .thenReturn(42);

        // Act
        Integer result = dao.getEffectiveCostGroupId(100L);

        // Assert
        assertThat(result).isEqualTo(42);
    }

    @Test
    void getEffectiveCostGroupId_shouldReturnNullWhenNoCostGroup() {
        // Arrange
        when(sessionTemplate.selectOne(eq("oneDaySagTimecardSqlMap.getEffectiveCostGroupId"), eq(100L)))
                .thenReturn(null);

        // Act
        Integer result = dao.getEffectiveCostGroupId(100L);

        // Assert
        assertThat(result).isNull();
    }

    // ── validateTk1InCostGroup ──

    @Test
    void validateTk1InCostGroup_shouldReturnCountWhenFound() {
        // Arrange
        when(sessionTemplate.selectOne(eq("oneDaySagTimecardSqlMap.validateTk1InCostGroup"), anyMap()))
                .thenReturn(3);

        // Act
        Integer result = dao.validateTk1InCostGroup("2103", 42);

        // Assert
        assertThat(result).isEqualTo(3);
    }

    @Test
    void validateTk1InCostGroup_shouldReturnZeroWhenNotFound() {
        // Arrange
        when(sessionTemplate.selectOne(eq("oneDaySagTimecardSqlMap.validateTk1InCostGroup"), anyMap()))
                .thenReturn(0);

        // Act
        Integer result = dao.validateTk1InCostGroup("INVALID", 42);

        // Assert
        assertThat(result).isEqualTo(0);
    }

    // ── Helper ──

    private TotalTrackingKeysUpdateDto buildUpdateDto(String sourceType, Long timecardHeaderId, Long... sourceIds) {
        TotalTrackingKeysUpdateDto dto = new TotalTrackingKeysUpdateDto();
        dto.setTimecardHeaderId(timecardHeaderId);
        dto.setSourceType(sourceType);
        dto.setSourceIds(Arrays.asList(sourceIds));
        dto.setTk1Val("2103");
        dto.setUpdatedBy("testUser");
        return dto;
    }
}
