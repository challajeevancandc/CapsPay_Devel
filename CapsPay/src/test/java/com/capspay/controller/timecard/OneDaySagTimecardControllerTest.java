package com.capspay.controller.timecard;

import com.capspay.dto.timecard.OneDaySagHeaderDto;
import com.capspay.service.timecard.OneDaySagTimecardService;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class OneDaySagTimecardControllerTest {

    @Mock
    private OneDaySagTimecardService oneDaySagTimecardService;

    @InjectMocks
    private OneDaySagTimecardController controller;

    @Test
    void saveOrUpdateOneDaySagTimecardSuccess() throws Exception {
        OneDaySagHeaderDto mockDto = new OneDaySagHeaderDto();
        mockDto.setTimecardHeaderId(1L);
        when(oneDaySagTimecardService.saveOrUpdateOneDaySagTimecard(any(OneDaySagHeaderDto.class)))
                .thenReturn(mockDto);

        OneDaySagHeaderDto result = controller.saveOrUpdateOneDaySagTimecard(mockDto);

        assertNotNull(result);
        assertEquals(1L, result.getTimecardHeaderId());
        verify(oneDaySagTimecardService, times(1)).saveOrUpdateOneDaySagTimecard(any(OneDaySagHeaderDto.class));
    }

    @Test
    void saveOrUpdateOneDaySagTimecardThrowsException() throws Exception {
        OneDaySagHeaderDto mockDto = new OneDaySagHeaderDto();
        when(oneDaySagTimecardService.saveOrUpdateOneDaySagTimecard(any(OneDaySagHeaderDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(Exception.class, () -> controller.saveOrUpdateOneDaySagTimecard(mockDto));
    }

    @Test
    void setOneDaySagTimecardServiceTest() {
        OneDaySagTimecardService newService = mock(OneDaySagTimecardService.class);
        assertDoesNotThrow(() -> controller.setOneDaySagTimecardService(newService));
    }

    @Test
    void saveOrUpdateOneDaySagTimecardWithNullDto() {
        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateOneDaySagTimecard(null));
    }
}

