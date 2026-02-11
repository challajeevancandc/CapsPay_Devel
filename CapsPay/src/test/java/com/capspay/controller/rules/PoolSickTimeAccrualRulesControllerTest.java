package com.capspay.controller.rules;

import com.capspay.dto.rules.PoolSickTimeAccrualRulesDto;
import com.capspay.service.rules.PoolSickTimeAccrualRulesService;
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
class PoolSickTimeAccrualRulesControllerTest {

    @Mock
    private PoolSickTimeAccrualRulesService poolSickTimeAccrualRulesService;

    @InjectMocks
    private PoolSickTimeAccrualRulesController controller;

    @BeforeEach
    void setUp() {
        controller = new PoolSickTimeAccrualRulesController();
        controller.setPoolSickTimeAccrualRulesService(poolSickTimeAccrualRulesService);
    }

    @Test
    void getPoolSickTimeAccrualRulesListSuccess() throws Exception {
        List<PoolSickTimeAccrualRulesDto> mockList = createMockPoolSickTimeAccrualRulesList();
        when(poolSickTimeAccrualRulesService.getPoolSickTimeAccrualRulesList(anyInt()))
                .thenReturn(mockList);

        List<PoolSickTimeAccrualRulesDto> result = controller.getPoolSickTimeAccrualRulesList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(poolSickTimeAccrualRulesService, times(1)).getPoolSickTimeAccrualRulesList(1);
    }

    @Test
    void getPoolSickTimeAccrualRulesListWithZeroEorId() throws Exception {
        List<PoolSickTimeAccrualRulesDto> mockList = Collections.emptyList();
        when(poolSickTimeAccrualRulesService.getPoolSickTimeAccrualRulesList(eq(0)))
                .thenReturn(mockList);

        List<PoolSickTimeAccrualRulesDto> result = controller.getPoolSickTimeAccrualRulesList(0);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getPoolSickTimeAccrualRulesListWithNegativeEorId() throws Exception {
        List<PoolSickTimeAccrualRulesDto> mockList = createMockPoolSickTimeAccrualRulesList();
        when(poolSickTimeAccrualRulesService.getPoolSickTimeAccrualRulesList(eq(-1)))
                .thenReturn(mockList);

        List<PoolSickTimeAccrualRulesDto> result = controller.getPoolSickTimeAccrualRulesList(-1);

        assertNotNull(result);
        verify(poolSickTimeAccrualRulesService).getPoolSickTimeAccrualRulesList(-1);
    }

    @Test
    void getPoolSickTimeAccrualRulesListWithNullEorId() throws Exception {
        List<PoolSickTimeAccrualRulesDto> mockList = createMockPoolSickTimeAccrualRulesList();
        when(poolSickTimeAccrualRulesService.getPoolSickTimeAccrualRulesList(isNull()))
                .thenReturn(mockList);

        List<PoolSickTimeAccrualRulesDto> result = controller.getPoolSickTimeAccrualRulesList(null);

        assertNotNull(result);
        verify(poolSickTimeAccrualRulesService).getPoolSickTimeAccrualRulesList(isNull());
    }

    @Test
    void getPoolSickTimeAccrualRulesListReturnsEmpty() throws Exception {
        when(poolSickTimeAccrualRulesService.getPoolSickTimeAccrualRulesList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<PoolSickTimeAccrualRulesDto> result = controller.getPoolSickTimeAccrualRulesList(999);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getPoolSickTimeAccrualRulesListThrowsException() throws Exception {
        when(poolSickTimeAccrualRulesService.getPoolSickTimeAccrualRulesList(anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getPoolSickTimeAccrualRulesList(1));
    }

    @Test
    void saveOrUpdatePoolSickTimeAccrualRulesSuccess() throws Exception {
        PoolSickTimeAccrualRulesDto inputDto = createMockPoolSickTimeAccrualRulesDto();
        PoolSickTimeAccrualRulesDto savedDto = createMockPoolSickTimeAccrualRulesDto();
        savedDto.setPoolSickTimeAccrualRuleId(1);

        when(poolSickTimeAccrualRulesService.saveOrUpdatePoolSickTimeAccrualRules(any(PoolSickTimeAccrualRulesDto.class)))
                .thenReturn(savedDto);

        PoolSickTimeAccrualRulesDto result = controller.saveOrUpdatePoolSickTimeAccrualRules(inputDto);

        assertNotNull(result);
        assertEquals(Integer.valueOf(1), result.getPoolSickTimeAccrualRuleId());
        verify(poolSickTimeAccrualRulesService, times(1)).saveOrUpdatePoolSickTimeAccrualRules(any(PoolSickTimeAccrualRulesDto.class));
    }

    @Test
    void saveOrUpdatePoolSickTimeAccrualRulesWithNewRecord() throws Exception {
        PoolSickTimeAccrualRulesDto inputDto = createMockPoolSickTimeAccrualRulesDto();
        inputDto.setPoolSickTimeAccrualRuleId(null);

        when(poolSickTimeAccrualRulesService.saveOrUpdatePoolSickTimeAccrualRules(any(PoolSickTimeAccrualRulesDto.class)))
                .thenReturn(inputDto);

        PoolSickTimeAccrualRulesDto result = controller.saveOrUpdatePoolSickTimeAccrualRules(inputDto);

        assertNotNull(result);
        verify(poolSickTimeAccrualRulesService).saveOrUpdatePoolSickTimeAccrualRules(any(PoolSickTimeAccrualRulesDto.class));
    }

    @Test
    void saveOrUpdatePoolSickTimeAccrualRulesWithExistingRecord() throws Exception {
        PoolSickTimeAccrualRulesDto inputDto = createMockPoolSickTimeAccrualRulesDto();
        inputDto.setPoolSickTimeAccrualRuleId(100);

        when(poolSickTimeAccrualRulesService.saveOrUpdatePoolSickTimeAccrualRules(any(PoolSickTimeAccrualRulesDto.class)))
                .thenReturn(inputDto);

        PoolSickTimeAccrualRulesDto result = controller.saveOrUpdatePoolSickTimeAccrualRules(inputDto);

        assertNotNull(result);
        assertEquals(Integer.valueOf(100), result.getPoolSickTimeAccrualRuleId());
    }

    @Test
    void saveOrUpdatePoolSickTimeAccrualRulesThrowsException() throws Exception {
        PoolSickTimeAccrualRulesDto inputDto = createMockPoolSickTimeAccrualRulesDto();
        when(poolSickTimeAccrualRulesService.saveOrUpdatePoolSickTimeAccrualRules(any(PoolSickTimeAccrualRulesDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(RuntimeException.class, () ->
                controller.saveOrUpdatePoolSickTimeAccrualRules(inputDto));
    }

    @Test
    void saveOrUpdatePoolSickTimeAccrualRulesWithNullValues() throws Exception {
        PoolSickTimeAccrualRulesDto inputDto = new PoolSickTimeAccrualRulesDto();
        when(poolSickTimeAccrualRulesService.saveOrUpdatePoolSickTimeAccrualRules(any(PoolSickTimeAccrualRulesDto.class)))
                .thenReturn(inputDto);

        PoolSickTimeAccrualRulesDto result = controller.saveOrUpdatePoolSickTimeAccrualRules(inputDto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdatePoolSickTimeAccrualRulesVerifyEncoding() throws Exception {
        PoolSickTimeAccrualRulesDto inputDto = createMockPoolSickTimeAccrualRulesDto();
        when(poolSickTimeAccrualRulesService.saveOrUpdatePoolSickTimeAccrualRules(any(PoolSickTimeAccrualRulesDto.class)))
                .thenReturn(inputDto);

        controller.saveOrUpdatePoolSickTimeAccrualRules(inputDto);

        verify(poolSickTimeAccrualRulesService).saveOrUpdatePoolSickTimeAccrualRules(any(PoolSickTimeAccrualRulesDto.class));
    }

    @Test
    void getPoolSickTimeAccrualRulesListMultipleCalls() throws Exception {
        List<PoolSickTimeAccrualRulesDto> mockList = createMockPoolSickTimeAccrualRulesList();
        when(poolSickTimeAccrualRulesService.getPoolSickTimeAccrualRulesList(anyInt()))
                .thenReturn(mockList);

        controller.getPoolSickTimeAccrualRulesList(1);
        controller.getPoolSickTimeAccrualRulesList(2);
        controller.getPoolSickTimeAccrualRulesList(3);

        verify(poolSickTimeAccrualRulesService, times(3)).getPoolSickTimeAccrualRulesList(anyInt());
    }

    @Test
    void getPoolSickTimeAccrualRulesListWithLargeEorId() throws Exception {
        List<PoolSickTimeAccrualRulesDto> mockList = createMockPoolSickTimeAccrualRulesList();
        when(poolSickTimeAccrualRulesService.getPoolSickTimeAccrualRulesList(eq(Integer.MAX_VALUE)))
                .thenReturn(mockList);

        List<PoolSickTimeAccrualRulesDto> result = controller.getPoolSickTimeAccrualRulesList(Integer.MAX_VALUE);

        assertNotNull(result);
        verify(poolSickTimeAccrualRulesService).getPoolSickTimeAccrualRulesList(Integer.MAX_VALUE);
    }

    @Test
    void saveOrUpdatePoolSickTimeAccrualRulesBulkOperations() throws Exception {
        PoolSickTimeAccrualRulesDto inputDto1 = createMockPoolSickTimeAccrualRulesDto();
        PoolSickTimeAccrualRulesDto inputDto2 = createMockPoolSickTimeAccrualRulesDto();
        PoolSickTimeAccrualRulesDto inputDto3 = createMockPoolSickTimeAccrualRulesDto();

        when(poolSickTimeAccrualRulesService.saveOrUpdatePoolSickTimeAccrualRules(any(PoolSickTimeAccrualRulesDto.class)))
                .thenReturn(inputDto1, inputDto2, inputDto3);

        controller.saveOrUpdatePoolSickTimeAccrualRules(inputDto1);
        controller.saveOrUpdatePoolSickTimeAccrualRules(inputDto2);
        controller.saveOrUpdatePoolSickTimeAccrualRules(inputDto3);

        verify(poolSickTimeAccrualRulesService, times(3)).saveOrUpdatePoolSickTimeAccrualRules(any(PoolSickTimeAccrualRulesDto.class));
    }

    @Test
    void setPoolSickTimeAccrualRulesServiceTest() {
        PoolSickTimeAccrualRulesService newService = mock(PoolSickTimeAccrualRulesService.class);
        controller.setPoolSickTimeAccrualRulesService(newService);
        assertDoesNotThrow(() -> controller.setPoolSickTimeAccrualRulesService(newService));
    }

    @Test
    void getPoolSickTimeAccrualRulesListWithLargeResultSet() throws Exception {
        List<PoolSickTimeAccrualRulesDto> largeList = new ArrayList<>();
        for (int i = 0; i < 1000; i++) {
            PoolSickTimeAccrualRulesDto dto = new PoolSickTimeAccrualRulesDto();
            dto.setPoolSickTimeAccrualRuleId(i);
            largeList.add(dto);
        }
        when(poolSickTimeAccrualRulesService.getPoolSickTimeAccrualRulesList(anyInt()))
                .thenReturn(largeList);

        List<PoolSickTimeAccrualRulesDto> result = controller.getPoolSickTimeAccrualRulesList(1);

        assertNotNull(result);
        assertEquals(1000, result.size());
    }

    @Test
    void saveOrUpdatePoolSickTimeAccrualRulesServiceReturnsNull() throws Exception {
        PoolSickTimeAccrualRulesDto inputDto = createMockPoolSickTimeAccrualRulesDto();
        when(poolSickTimeAccrualRulesService.saveOrUpdatePoolSickTimeAccrualRules(any(PoolSickTimeAccrualRulesDto.class)))
                .thenReturn(null);

        PoolSickTimeAccrualRulesDto result = controller.saveOrUpdatePoolSickTimeAccrualRules(inputDto);

        assertNull(result);
    }

    @Test
    void getPoolSickTimeAccrualRulesListServiceReturnsNull() throws Exception {
        when(poolSickTimeAccrualRulesService.getPoolSickTimeAccrualRulesList(anyInt()))
                .thenReturn(null);

        List<PoolSickTimeAccrualRulesDto> result = controller.getPoolSickTimeAccrualRulesList(1);

        assertNull(result);
    }

    private List<PoolSickTimeAccrualRulesDto> createMockPoolSickTimeAccrualRulesList() {
        List<PoolSickTimeAccrualRulesDto> list = new ArrayList<>();
        list.add(createMockPoolSickTimeAccrualRulesDto());

        PoolSickTimeAccrualRulesDto dto2 = createMockPoolSickTimeAccrualRulesDto();
        dto2.setPoolSickTimeAccrualRuleId(2);
        list.add(dto2);

        return list;
    }

    private PoolSickTimeAccrualRulesDto createMockPoolSickTimeAccrualRulesDto() {
        PoolSickTimeAccrualRulesDto dto = new PoolSickTimeAccrualRulesDto();
        dto.setPoolSickTimeAccrualRuleId(1);
        dto.setEorId(100);
        return dto;
    }
}

