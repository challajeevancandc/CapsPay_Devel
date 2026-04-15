package com.capspay.service.timecard.impl;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.TimecardMessageDao;
import com.capspay.dto.timecard.ImportTimecardMessageDto;
import com.capspay.model.common.ImportErrors;
import com.capspay.model.eor.TimecardMessage;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.Arrays;
import java.util.Collections;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.contains;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
@DisplayName("HourTimecardServiceImpl Tests")
class HourTimecardServiceImplTest {

    @Mock
    private CommonDao commonDao;

    @Mock
    private TimecardMessageDao timecardMsgDao;

    @InjectMocks
    private HourTimecardServiceImpl hourTimecardService;

    // ==================== Test Data Factory Methods ====================

    private ImportTimecardMessageDto createTestErrorDto(Long importErrorId, Integer isImportError, Integer isCapsValidation) {
        ImportTimecardMessageDto dto = new ImportTimecardMessageDto();
        dto.setImportErrorId(importErrorId);
        dto.setIsImportError(isImportError);
        dto.setIsCapsValidation(isCapsValidation);
        dto.setSeverity("E");
        dto.setIsResolved(1);
        dto.setUpdateUser(999);
        return dto;
    }

    private ImportErrors createTestImportErrors() {
        ImportErrors importError = new ImportErrors();
        importError.setIsResolved(0);
        return importError;
    }

    // ==================== resolveHourtimecardErrors Tests ====================

    @Test
    @DisplayName("Should resolve import errors via resolveHourtimecardErrors")
    void shouldResolveImportErrors_ViaResolveHourtimecardErrors() throws Exception {
        // Arrange
        ImportTimecardMessageDto dto = createTestErrorDto(100L, 1, 0);
        ImportErrors importError = createTestImportErrors();
        when(commonDao.getEntityById(ImportErrors.class, 100L)).thenReturn(importError);

        // Act
        hourTimecardService.resolveHourtimecardErrors(Collections.singletonList(dto));

        // Assert
        verify(commonDao).saveOrUpdateImportErrors(importError);
        assertThat(importError.getIsResolved()).isEqualTo(1);
        assertThat(importError.getUpdatedBy()).isEqualTo(999);
    }

    // ==================== resolveHourtimecardErrorsAndWarnings Tests ====================

    @Test
    @DisplayName("Should resolve import errors when isImportError is 1")
    void shouldResolveImportErrors_WhenIsImportErrorIsOne() throws Exception {
        // Arrange
        ImportTimecardMessageDto dto = createTestErrorDto(100L, 1, 0);
        ImportErrors importError = createTestImportErrors();
        when(commonDao.getEntityById(ImportErrors.class, 100L)).thenReturn(importError);

        // Act
        hourTimecardService.resolveHourtimecardErrorsAndWarnings(Collections.singletonList(dto));

        // Assert
        verify(commonDao).saveOrUpdateImportErrors(importError);
        assertThat(importError.getIsResolved()).isEqualTo(1);
        assertThat(importError.getUpdatedBy()).isEqualTo(999);
    }

    @Test
    @DisplayName("Should resolve CAPS validation errors when isImportError is 0 and isCapsValidation is 1")
    void shouldResolveCapsValidationErrors_WhenIsCapsValidationIsOne() throws Exception {
        // Arrange
        ImportTimecardMessageDto dto = createTestErrorDto(200L, 0, 1);
        ImportErrors importError = createTestImportErrors();
        when(commonDao.getEntityById(ImportErrors.class, 200L)).thenReturn(importError);

        // Act
        hourTimecardService.resolveHourtimecardErrorsAndWarnings(Collections.singletonList(dto));

        // Assert
        verify(commonDao).saveOrUpdateImportErrors(importError);
        assertThat(importError.getIsResolved()).isEqualTo(1);
    }

    @Test
    @DisplayName("Should resolve timecard messages when isImportError is 0 and isCapsValidation is 0")
    void shouldResolveTimecardMessages_WhenNotImportErrorOrCapsValidation() throws Exception {
        // Arrange
        ImportTimecardMessageDto dto = createTestErrorDto(300L, 0, 0);
        TimecardMessage tcMsg = new TimecardMessage();
        when(commonDao.getEntityById(TimecardMessage.class, 300L)).thenReturn(tcMsg);

        // Act
        hourTimecardService.resolveHourtimecardErrorsAndWarnings(Collections.singletonList(dto));

        // Assert
        verify(timecardMsgDao).insertTimecardMessageData(tcMsg);
        assertThat(tcMsg.getIsResolved()).isEqualTo(1);
        assertThat(tcMsg.getUpdateUser()).isEqualTo(999);
    }

    @Test
    @DisplayName("Should resolve multiple errors in bulk")
    void shouldResolveMultipleErrors_WhenBulkListProvided() throws Exception {
        // Arrange
        ImportTimecardMessageDto dto1 = createTestErrorDto(100L, 1, 0);
        ImportTimecardMessageDto dto2 = createTestErrorDto(200L, 1, 0);

        ImportErrors err1 = createTestImportErrors();
        ImportErrors err2 = createTestImportErrors();
        when(commonDao.getEntityById(ImportErrors.class, 100L)).thenReturn(err1);
        when(commonDao.getEntityById(ImportErrors.class, 200L)).thenReturn(err2);

        // Act
        hourTimecardService.resolveHourtimecardErrorsAndWarnings(Arrays.asList(dto1, dto2));

        // Assert
        verify(commonDao, times(2)).saveOrUpdateImportErrors(any(ImportErrors.class));
        assertThat(err1.getIsResolved()).isEqualTo(1);
        assertThat(err2.getIsResolved()).isEqualTo(1);
    }

    @Test
    @DisplayName("Should log when import error ID is not found")
    void shouldLogApiError_WhenImportErrorNotFound() throws Exception {
        // Arrange
        ImportTimecardMessageDto dto = createTestErrorDto(999L, 1, 0);
        when(commonDao.getEntityById(ImportErrors.class, 999L)).thenReturn(null);

        // Act
        hourTimecardService.resolveHourtimecardErrorsAndWarnings(Collections.singletonList(dto));

        // Assert
        verify(commonDao).saveAPILog(eq("resolveHourtimecardWarnings"),
                anyString(), contains("999"), anyString());
        verify(commonDao, never()).saveOrUpdateImportErrors(any());
    }

    @Test
    @DisplayName("Should skip DTOs with null importErrorId")
    void shouldSkipDto_WhenImportErrorIdIsNull() throws Exception {
        // Arrange
        ImportTimecardMessageDto dto = createTestErrorDto(null, 1, 0);

        // Act
        hourTimecardService.resolveHourtimecardErrorsAndWarnings(Collections.singletonList(dto));

        // Assert
        verify(commonDao, never()).getEntityById(any(), anyLong());
        verify(commonDao, never()).saveOrUpdateImportErrors(any());
    }
}
