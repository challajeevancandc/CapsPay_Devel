package com.capspay.controller.timecard;

import com.capspay.dto.batch.TimecardDeductionDto;
import com.capspay.dto.combo.DeductionTypeComboDto;
import com.capspay.dto.combo.W2CodeTypeDto;
import com.capspay.service.timecard.DeductionService;
import org.json.simple.JSONObject;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class DeductionControllerTest {

    @Mock
    private DeductionService deductionService;

    @InjectMocks
    private DeductionController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getTimecardDeductionListSuccess() throws Exception {
        List<TimecardDeductionDto> mockList = createMockDeductionList();
        when(deductionService.getTimecardDeductionList(anyLong()))
                .thenReturn(mockList);

        List<TimecardDeductionDto> result = controller.getTimecardDeductionList(1L);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(deductionService, times(1)).getTimecardDeductionList(anyLong());
    }

    @Test
    void getTimecardDeductionListEmptyResult() throws Exception {
        when(deductionService.getTimecardDeductionList(anyLong()))
                .thenReturn(Collections.emptyList());

        List<TimecardDeductionDto> result = controller.getTimecardDeductionList(999L);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getTimecardDeductionListThrowsException() throws Exception {
        when(deductionService.getTimecardDeductionList(anyLong()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getTimecardDeductionList(1L));
    }

    @Test
    void getTimecardDeductionTypeComboListSuccess() throws Exception {
        List<DeductionTypeComboDto> mockList = createMockDeductionTypeComboList();
        when(deductionService.getTimecardDeductionTypeComboList(anyString(), anyInt()))
                .thenReturn(mockList);

        List<DeductionTypeComboDto> result = controller.getTimecardDeductionTypeComboList("ALL", 0);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(deductionService, times(1)).getTimecardDeductionTypeComboList(anyString(), anyInt());
    }

    @Test
    void getTimecardDeductionTypeComboListThrowsException() throws Exception {
        when(deductionService.getTimecardDeductionTypeComboList(anyString(), anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getTimecardDeductionTypeComboList("ALL", 0));
    }

    @Test
    void saveOrUpdateTimecardDeductionSuccess() throws Exception {
        TimecardDeductionDto mockDto = new TimecardDeductionDto();
        mockDto.setTimecardDeductionId(1L);
        when(deductionService.saveOrUpdateTimecardDeduction(any(TimecardDeductionDto.class)))
                .thenReturn(mockDto);

        TimecardDeductionDto result = controller.saveOrUpdateTimecardDeduction(mockDto);

        assertNotNull(result);
        assertEquals(1L, result.getTimecardDeductionId());
        verify(deductionService, times(1)).saveOrUpdateTimecardDeduction(any(TimecardDeductionDto.class));
    }

    @Test
    void getW2CodeTypeDtoListSuccess() throws Exception {
        List<W2CodeTypeDto> mockList = createMockW2CodeTypeList();
        when(deductionService.getW2CodeTypeDtoList())
                .thenReturn(mockList);

        List<W2CodeTypeDto> result = controller.getW2CodeTypeDtoList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(deductionService, times(1)).getW2CodeTypeDtoList();
    }

    @Test
    void saveModifiedTkValuesSuccess() throws Exception {
        when(deductionService.saveModifiedTkValues(anyString()))
                .thenReturn("Success");

        JSONObject result = controller.saveModifiedTkValues("test params");

        assertNotNull(result);
        assertEquals("Success", result.get("status"));
        assertEquals("Cost Codes tracking keys updated Successfully", result.get("msg"));
        verify(deductionService, times(1)).saveModifiedTkValues(anyString());
    }

    @Test
    void saveModifiedTkValuesFails() throws Exception {
        when(deductionService.saveModifiedTkValues(anyString()))
                .thenReturn("Failed");

        JSONObject result = controller.saveModifiedTkValues("test params");

        assertNotNull(result);
        assertEquals("Fail", result.get("status"));
        assertEquals("Cost Codes tracking keys failed to updated", result.get("msg"));
    }

    @Test
    void saveModifiedTkValuesThrowsException() throws Exception {
        when(deductionService.saveModifiedTkValues(anyString()))
                .thenThrow(new RuntimeException("Database error"));

        JSONObject result = controller.saveModifiedTkValues("test params");

        assertNotNull(result);
        assertEquals("Fail", result.get("status"));
        assertEquals("Failed to update Cost codes tracking keys", result.get("msg"));
    }

    @Test
    void setDeductionServiceTest() {
        DeductionService newService = mock(DeductionService.class);
        assertDoesNotThrow(() -> controller.setDeductionService(newService));
    }

    private List<TimecardDeductionDto> createMockDeductionList() {
        List<TimecardDeductionDto> list = new ArrayList<>();
        TimecardDeductionDto dto1 = new TimecardDeductionDto();
        dto1.setTimecardDeductionId(1L);
        list.add(dto1);

        TimecardDeductionDto dto2 = new TimecardDeductionDto();
        dto2.setTimecardDeductionId(2L);
        list.add(dto2);

        return list;
    }

    private List<DeductionTypeComboDto> createMockDeductionTypeComboList() {
        List<DeductionTypeComboDto> list = new ArrayList<>();
        list.add(new DeductionTypeComboDto());
        list.add(new DeductionTypeComboDto());
        return list;
    }

    private List<W2CodeTypeDto> createMockW2CodeTypeList() {
        List<W2CodeTypeDto> list = new ArrayList<>();
        list.add(new W2CodeTypeDto());
        list.add(new W2CodeTypeDto());
        return list;
    }
}
