package com.capspay.controller.rules;

import com.capspay.dto.rules.SickTimeAccrualRulesDto;
import com.capspay.service.rules.SickTimeAccrualRulesService;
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
class SickTimeAccrualRulesControllerTest {

    @Mock
    private SickTimeAccrualRulesService sickTimeAccrualRulesService;

    @InjectMocks
    private SickTimeAccrualRulesController controller;

    @BeforeEach
    void setUp() {
        controller = new SickTimeAccrualRulesController();
        controller.setSickTimeAccrualRulesService(sickTimeAccrualRulesService);
    }

    @Test
    void getSickTimeAccrualRulesListSuccess() throws Exception {
        List<SickTimeAccrualRulesDto> mockList = createMockSickTimeAccrualRulesList();
        when(sickTimeAccrualRulesService.getSickTimeAccrualRulesList())
                .thenReturn(mockList);

        List<SickTimeAccrualRulesDto> result = controller.getSickTimeAccrualRulesList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(sickTimeAccrualRulesService, times(1)).getSickTimeAccrualRulesList();
    }

    @Test
    void getSickTimeAccrualRulesListReturnsEmpty() throws Exception {
        when(sickTimeAccrualRulesService.getSickTimeAccrualRulesList())
                .thenReturn(Collections.emptyList());

        List<SickTimeAccrualRulesDto> result = controller.getSickTimeAccrualRulesList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getSickTimeAccrualRulesListThrowsException() throws Exception {
        when(sickTimeAccrualRulesService.getSickTimeAccrualRulesList())
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getSickTimeAccrualRulesList());
    }

    @Test
    void saveOrUpdateSickTimeAccrualRulesSuccess() throws Exception {
        SickTimeAccrualRulesDto inputDto = createMockSickTimeAccrualRulesDto();
        SickTimeAccrualRulesDto savedDto = createMockSickTimeAccrualRulesDto();
        savedDto.setSickTimeAccrualRuleId(1);

        when(sickTimeAccrualRulesService.saveOrUpdateSickTimeAccrualRules(any(SickTimeAccrualRulesDto.class)))
                .thenReturn(savedDto);

        SickTimeAccrualRulesDto result = controller.saveOrUpdateSickTimeAccrualRules(inputDto);

        assertNotNull(result);
        assertEquals(Integer.valueOf(1), result.getSickTimeAccrualRuleId());
        verify(sickTimeAccrualRulesService, times(1)).saveOrUpdateSickTimeAccrualRules(any(SickTimeAccrualRulesDto.class));
    }

    @Test
    void saveOrUpdateSickTimeAccrualRulesWithNewRecord() throws Exception {
        SickTimeAccrualRulesDto inputDto = createMockSickTimeAccrualRulesDto();
        inputDto.setSickTimeAccrualRuleId(null);

        when(sickTimeAccrualRulesService.saveOrUpdateSickTimeAccrualRules(any(SickTimeAccrualRulesDto.class)))
                .thenReturn(inputDto);

        SickTimeAccrualRulesDto result = controller.saveOrUpdateSickTimeAccrualRules(inputDto);

        assertNotNull(result);
        verify(sickTimeAccrualRulesService).saveOrUpdateSickTimeAccrualRules(any(SickTimeAccrualRulesDto.class));
    }

    @Test
    void saveOrUpdateSickTimeAccrualRulesWithExistingRecord() throws Exception {
        SickTimeAccrualRulesDto inputDto = createMockSickTimeAccrualRulesDto();
        inputDto.setSickTimeAccrualRuleId(100);

        when(sickTimeAccrualRulesService.saveOrUpdateSickTimeAccrualRules(any(SickTimeAccrualRulesDto.class)))
                .thenReturn(inputDto);

        SickTimeAccrualRulesDto result = controller.saveOrUpdateSickTimeAccrualRules(inputDto);

        assertNotNull(result);
        assertEquals(Integer.valueOf(100), result.getSickTimeAccrualRuleId());
    }

    @Test
    void saveOrUpdateSickTimeAccrualRulesThrowsException() throws Exception {
        SickTimeAccrualRulesDto inputDto = createMockSickTimeAccrualRulesDto();
        when(sickTimeAccrualRulesService.saveOrUpdateSickTimeAccrualRules(any(SickTimeAccrualRulesDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(RuntimeException.class, () ->
                controller.saveOrUpdateSickTimeAccrualRules(inputDto));
    }

    @Test
    void saveOrUpdateSickTimeAccrualRulesWithNullValues() throws Exception {
        SickTimeAccrualRulesDto inputDto = new SickTimeAccrualRulesDto();
        when(sickTimeAccrualRulesService.saveOrUpdateSickTimeAccrualRules(any(SickTimeAccrualRulesDto.class)))
                .thenReturn(inputDto);

        SickTimeAccrualRulesDto result = controller.saveOrUpdateSickTimeAccrualRules(inputDto);

        assertNotNull(result);
    }

    @Test
    void getSickTimeAccrualRulesListMultipleCalls() throws Exception {
        List<SickTimeAccrualRulesDto> mockList = createMockSickTimeAccrualRulesList();
        when(sickTimeAccrualRulesService.getSickTimeAccrualRulesList())
                .thenReturn(mockList);

        controller.getSickTimeAccrualRulesList();
        controller.getSickTimeAccrualRulesList();
        controller.getSickTimeAccrualRulesList();

        verify(sickTimeAccrualRulesService, times(3)).getSickTimeAccrualRulesList();
    }

    @Test
    void saveOrUpdateSickTimeAccrualRulesBulkOperations() throws Exception {
        SickTimeAccrualRulesDto inputDto1 = createMockSickTimeAccrualRulesDto();
        SickTimeAccrualRulesDto inputDto2 = createMockSickTimeAccrualRulesDto();
        SickTimeAccrualRulesDto inputDto3 = createMockSickTimeAccrualRulesDto();

        when(sickTimeAccrualRulesService.saveOrUpdateSickTimeAccrualRules(any(SickTimeAccrualRulesDto.class)))
                .thenReturn(inputDto1, inputDto2, inputDto3);

        controller.saveOrUpdateSickTimeAccrualRules(inputDto1);
        controller.saveOrUpdateSickTimeAccrualRules(inputDto2);
        controller.saveOrUpdateSickTimeAccrualRules(inputDto3);

        verify(sickTimeAccrualRulesService, times(3)).saveOrUpdateSickTimeAccrualRules(any(SickTimeAccrualRulesDto.class));
    }

    @Test
    void getSickTimeAccrualRulesListWithLargeResultSet() throws Exception {
        List<SickTimeAccrualRulesDto> largeList = new ArrayList<>();
        for (int i = 0; i < 1000; i++) {
            SickTimeAccrualRulesDto dto = new SickTimeAccrualRulesDto();
            dto.setSickTimeAccrualRuleId(i);
            largeList.add(dto);
        }
        when(sickTimeAccrualRulesService.getSickTimeAccrualRulesList())
                .thenReturn(largeList);

        List<SickTimeAccrualRulesDto> result = controller.getSickTimeAccrualRulesList();

        assertNotNull(result);
        assertEquals(1000, result.size());
    }

    @Test
    void saveOrUpdateSickTimeAccrualRulesServiceReturnsNull() throws Exception {
        SickTimeAccrualRulesDto inputDto = createMockSickTimeAccrualRulesDto();
        when(sickTimeAccrualRulesService.saveOrUpdateSickTimeAccrualRules(any(SickTimeAccrualRulesDto.class)))
                .thenReturn(null);

        SickTimeAccrualRulesDto result = controller.saveOrUpdateSickTimeAccrualRules(inputDto);

        assertNull(result);
    }

    @Test
    void getSickTimeAccrualRulesListServiceReturnsNull() throws Exception {
        when(sickTimeAccrualRulesService.getSickTimeAccrualRulesList())
                .thenReturn(null);

        List<SickTimeAccrualRulesDto> result = controller.getSickTimeAccrualRulesList();

        assertNull(result);
    }

    @Test
    void setSickTimeAccrualRulesServiceTest() {
        SickTimeAccrualRulesService newService = mock(SickTimeAccrualRulesService.class);
        controller.setSickTimeAccrualRulesService(newService);
        assertDoesNotThrow(() -> controller.setSickTimeAccrualRulesService(newService));
    }

    @Test
    void saveOrUpdateSickTimeAccrualRulesVerifyEncoding() throws Exception {
        SickTimeAccrualRulesDto inputDto = createMockSickTimeAccrualRulesDto();
        when(sickTimeAccrualRulesService.saveOrUpdateSickTimeAccrualRules(any(SickTimeAccrualRulesDto.class)))
                .thenReturn(inputDto);

        controller.saveOrUpdateSickTimeAccrualRules(inputDto);

        verify(sickTimeAccrualRulesService).saveOrUpdateSickTimeAccrualRules(any(SickTimeAccrualRulesDto.class));
    }

    @Test
    void getSickTimeAccrualRulesListConsecutiveCalls() throws Exception {
        List<SickTimeAccrualRulesDto> mockList1 = createMockSickTimeAccrualRulesList();
        List<SickTimeAccrualRulesDto> mockList2 = Collections.emptyList();
        List<SickTimeAccrualRulesDto> mockList3 = createMockSickTimeAccrualRulesList();

        when(sickTimeAccrualRulesService.getSickTimeAccrualRulesList())
                .thenReturn(mockList1, mockList2, mockList3);

        List<SickTimeAccrualRulesDto> result1 = controller.getSickTimeAccrualRulesList();
        List<SickTimeAccrualRulesDto> result2 = controller.getSickTimeAccrualRulesList();
        List<SickTimeAccrualRulesDto> result3 = controller.getSickTimeAccrualRulesList();

        assertEquals(2, result1.size());
        assertEquals(0, result2.size());
        assertEquals(2, result3.size());
    }

    @Test
    void saveOrUpdateSickTimeAccrualRulesWithDifferentIds() throws Exception {
        for (int i = 0; i < 5; i++) {
            SickTimeAccrualRulesDto inputDto = createMockSickTimeAccrualRulesDto();
            inputDto.setSickTimeAccrualRuleId(i);
            when(sickTimeAccrualRulesService.saveOrUpdateSickTimeAccrualRules(any(SickTimeAccrualRulesDto.class)))
                    .thenReturn(inputDto);

            SickTimeAccrualRulesDto result = controller.saveOrUpdateSickTimeAccrualRules(inputDto);
            assertEquals(Integer.valueOf(i), result.getSickTimeAccrualRuleId());
        }

        verify(sickTimeAccrualRulesService, times(5)).saveOrUpdateSickTimeAccrualRules(any(SickTimeAccrualRulesDto.class));
    }

    @Test
    void getSickTimeAccrualRulesListVerifyMultipleInvocations() throws Exception {
        List<SickTimeAccrualRulesDto> mockList = createMockSickTimeAccrualRulesList();
        when(sickTimeAccrualRulesService.getSickTimeAccrualRulesList()).thenReturn(mockList);

        for (int i = 0; i < 10; i++) {
            List<SickTimeAccrualRulesDto> result = controller.getSickTimeAccrualRulesList();
            assertNotNull(result);
            assertEquals(2, result.size());
        }

        verify(sickTimeAccrualRulesService, times(10)).getSickTimeAccrualRulesList();
    }

    @Test
    void saveOrUpdateSickTimeAccrualRulesWithNegativeId() throws Exception {
        SickTimeAccrualRulesDto inputDto = createMockSickTimeAccrualRulesDto();
        inputDto.setSickTimeAccrualRuleId(-1);

        when(sickTimeAccrualRulesService.saveOrUpdateSickTimeAccrualRules(any(SickTimeAccrualRulesDto.class)))
                .thenReturn(inputDto);

        SickTimeAccrualRulesDto result = controller.saveOrUpdateSickTimeAccrualRules(inputDto);

        assertNotNull(result);
        assertEquals(Integer.valueOf(-1), result.getSickTimeAccrualRuleId());
    }

    @Test
    void getSickTimeAccrualRulesListVeryLargeDataSet() throws Exception {
        List<SickTimeAccrualRulesDto> largeList = new ArrayList<>();
        for (int i = 0; i < 10000; i++) {
            SickTimeAccrualRulesDto dto = new SickTimeAccrualRulesDto();
            dto.setSickTimeAccrualRuleId(i);
            largeList.add(dto);
        }
        when(sickTimeAccrualRulesService.getSickTimeAccrualRulesList())
                .thenReturn(largeList);

        List<SickTimeAccrualRulesDto> result = controller.getSickTimeAccrualRulesList();

        assertNotNull(result);
        assertEquals(10000, result.size());
    }

    private List<SickTimeAccrualRulesDto> createMockSickTimeAccrualRulesList() {
        List<SickTimeAccrualRulesDto> list = new ArrayList<>();
        list.add(createMockSickTimeAccrualRulesDto());

        SickTimeAccrualRulesDto dto2 = createMockSickTimeAccrualRulesDto();
        dto2.setSickTimeAccrualRuleId(2);
        list.add(dto2);

        return list;
    }

    private SickTimeAccrualRulesDto createMockSickTimeAccrualRulesDto() {
        SickTimeAccrualRulesDto dto = new SickTimeAccrualRulesDto();
        dto.setSickTimeAccrualRuleId(1);
        return dto;
    }
}

