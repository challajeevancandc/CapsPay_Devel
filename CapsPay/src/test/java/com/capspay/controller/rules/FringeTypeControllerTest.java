package com.capspay.controller.rules;

import com.capspay.dto.rules.FringeTypeDto;
import com.capspay.service.rules.FringeTypeService;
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
class FringeTypeControllerTest {

    @Mock
    private FringeTypeService fringeTypeService;

    @InjectMocks
    private FringeTypeController controller;

    @BeforeEach
    void setUp() {
        controller = new FringeTypeController();
        controller.setFringeTypeService(fringeTypeService);
    }

    @Test
    void getFringeTypeListSuccess() throws Exception {
        List<FringeTypeDto> mockList = createMockFringeTypeList();
        when(fringeTypeService.getFringeTypeList())
                .thenReturn(mockList);

        List<FringeTypeDto> result = controller.getFringeTypeList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(fringeTypeService, times(1)).getFringeTypeList();
    }

    @Test
    void getFringeTypeListReturnsEmpty() throws Exception {
        when(fringeTypeService.getFringeTypeList())
                .thenReturn(Collections.emptyList());

        List<FringeTypeDto> result = controller.getFringeTypeList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getFringeTypeListThrowsException() throws Exception {
        when(fringeTypeService.getFringeTypeList())
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getFringeTypeList());
    }

    @Test
    void saveOrUpdateFringeTypeSuccess() throws Exception {
        FringeTypeDto inputDto = createMockFringeTypeDto();
        FringeTypeDto savedDto = createMockFringeTypeDto();
        savedDto.setFringeTypeId(1);

        when(fringeTypeService.saveOrUpdateFringeType(any(FringeTypeDto.class)))
                .thenReturn(savedDto);

        FringeTypeDto result = controller.saveOrUpdateFringeType(inputDto);

        assertNotNull(result);
        assertEquals(Integer.valueOf(1), result.getFringeTypeId());
        verify(fringeTypeService, times(1)).saveOrUpdateFringeType(any(FringeTypeDto.class));
    }

    @Test
    void saveOrUpdateFringeTypeWithNewRecord() throws Exception {
        FringeTypeDto inputDto = createMockFringeTypeDto();
        inputDto.setFringeTypeId(null);

        when(fringeTypeService.saveOrUpdateFringeType(any(FringeTypeDto.class)))
                .thenReturn(inputDto);

        FringeTypeDto result = controller.saveOrUpdateFringeType(inputDto);

        assertNotNull(result);
        verify(fringeTypeService).saveOrUpdateFringeType(any(FringeTypeDto.class));
    }

    @Test
    void saveOrUpdateFringeTypeWithExistingRecord() throws Exception {
        FringeTypeDto inputDto = createMockFringeTypeDto();
        inputDto.setFringeTypeId(100);

        when(fringeTypeService.saveOrUpdateFringeType(any(FringeTypeDto.class)))
                .thenReturn(inputDto);

        FringeTypeDto result = controller.saveOrUpdateFringeType(inputDto);

        assertNotNull(result);
        assertEquals(Integer.valueOf(100), result.getFringeTypeId());
    }

    @Test
    void saveOrUpdateFringeTypeThrowsException() throws Exception {
        FringeTypeDto inputDto = createMockFringeTypeDto();
        when(fringeTypeService.saveOrUpdateFringeType(any(FringeTypeDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(RuntimeException.class, () ->
                controller.saveOrUpdateFringeType(inputDto));
    }

    @Test
    void saveOrUpdateFringeTypeWithNullValues() throws Exception {
        FringeTypeDto inputDto = new FringeTypeDto();
        when(fringeTypeService.saveOrUpdateFringeType(any(FringeTypeDto.class)))
                .thenReturn(inputDto);

        FringeTypeDto result = controller.saveOrUpdateFringeType(inputDto);

        assertNotNull(result);
    }

    @Test
    void getFringeTypeListMultipleCalls() throws Exception {
        List<FringeTypeDto> mockList = createMockFringeTypeList();
        when(fringeTypeService.getFringeTypeList())
                .thenReturn(mockList);

        controller.getFringeTypeList();
        controller.getFringeTypeList();
        controller.getFringeTypeList();

        verify(fringeTypeService, times(3)).getFringeTypeList();
    }

    @Test
    void saveOrUpdateFringeTypeBulkOperations() throws Exception {
        FringeTypeDto inputDto1 = createMockFringeTypeDto();
        FringeTypeDto inputDto2 = createMockFringeTypeDto();
        FringeTypeDto inputDto3 = createMockFringeTypeDto();

        when(fringeTypeService.saveOrUpdateFringeType(any(FringeTypeDto.class)))
                .thenReturn(inputDto1, inputDto2, inputDto3);

        controller.saveOrUpdateFringeType(inputDto1);
        controller.saveOrUpdateFringeType(inputDto2);
        controller.saveOrUpdateFringeType(inputDto3);

        verify(fringeTypeService, times(3)).saveOrUpdateFringeType(any(FringeTypeDto.class));
    }

    @Test
    void getFringeTypeListWithLargeResultSet() throws Exception {
        List<FringeTypeDto> largeList = new ArrayList<>();
        for (int i = 0; i < 1000; i++) {
            FringeTypeDto dto = new FringeTypeDto();
            dto.setFringeTypeId(i);
            largeList.add(dto);
        }
        when(fringeTypeService.getFringeTypeList())
                .thenReturn(largeList);

        List<FringeTypeDto> result = controller.getFringeTypeList();

        assertNotNull(result);
        assertEquals(1000, result.size());
    }

    @Test
    void saveOrUpdateFringeTypeServiceReturnsNull() throws Exception {
        FringeTypeDto inputDto = createMockFringeTypeDto();
        when(fringeTypeService.saveOrUpdateFringeType(any(FringeTypeDto.class)))
                .thenReturn(null);

        FringeTypeDto result = controller.saveOrUpdateFringeType(inputDto);

        assertNull(result);
    }

    @Test
    void getFringeTypeListServiceReturnsNull() throws Exception {
        when(fringeTypeService.getFringeTypeList())
                .thenReturn(null);

        List<FringeTypeDto> result = controller.getFringeTypeList();

        assertNull(result);
    }

    @Test
    void setFringeTypeServiceTest() {
        FringeTypeService newService = mock(FringeTypeService.class);
        controller.setFringeTypeService(newService);
        assertDoesNotThrow(() -> controller.setFringeTypeService(newService));
    }

    @Test
    void saveOrUpdateFringeTypeVerifyEncoding() throws Exception {
        FringeTypeDto inputDto = createMockFringeTypeDto();
        when(fringeTypeService.saveOrUpdateFringeType(any(FringeTypeDto.class)))
                .thenReturn(inputDto);

        controller.saveOrUpdateFringeType(inputDto);

        verify(fringeTypeService).saveOrUpdateFringeType(any(FringeTypeDto.class));
    }

    @Test
    void getFringeTypeListConsecutiveCalls() throws Exception {
        List<FringeTypeDto> mockList1 = createMockFringeTypeList();
        List<FringeTypeDto> mockList2 = Collections.emptyList();
        List<FringeTypeDto> mockList3 = createMockFringeTypeList();

        when(fringeTypeService.getFringeTypeList())
                .thenReturn(mockList1, mockList2, mockList3);

        List<FringeTypeDto> result1 = controller.getFringeTypeList();
        List<FringeTypeDto> result2 = controller.getFringeTypeList();
        List<FringeTypeDto> result3 = controller.getFringeTypeList();

        assertEquals(2, result1.size());
        assertEquals(0, result2.size());
        assertEquals(2, result3.size());
    }

    @Test
    void saveOrUpdateFringeTypeWithDifferentIds() throws Exception {
        for (int i = 0; i < 5; i++) {
            FringeTypeDto inputDto = createMockFringeTypeDto();
            inputDto.setFringeTypeId(i);
            when(fringeTypeService.saveOrUpdateFringeType(any(FringeTypeDto.class)))
                    .thenReturn(inputDto);

            FringeTypeDto result = controller.saveOrUpdateFringeType(inputDto);
            assertEquals(Integer.valueOf(i), result.getFringeTypeId());
        }

        verify(fringeTypeService, times(5)).saveOrUpdateFringeType(any(FringeTypeDto.class));
    }

    @Test
    void getFringeTypeListVerifyMultipleInvocations() throws Exception {
        List<FringeTypeDto> mockList = createMockFringeTypeList();
        when(fringeTypeService.getFringeTypeList()).thenReturn(mockList);

        for (int i = 0; i < 10; i++) {
            List<FringeTypeDto> result = controller.getFringeTypeList();
            assertNotNull(result);
            assertEquals(2, result.size());
        }

        verify(fringeTypeService, times(10)).getFringeTypeList();
    }

    @Test
    void saveOrUpdateFringeTypeWithNegativeId() throws Exception {
        FringeTypeDto inputDto = createMockFringeTypeDto();
        inputDto.setFringeTypeId(-1);

        when(fringeTypeService.saveOrUpdateFringeType(any(FringeTypeDto.class)))
                .thenReturn(inputDto);

        FringeTypeDto result = controller.saveOrUpdateFringeType(inputDto);

        assertNotNull(result);
        assertEquals(Integer.valueOf(-1), result.getFringeTypeId());
    }

    @Test
    void getFringeTypeListVeryLargeDataSet() throws Exception {
        List<FringeTypeDto> largeList = new ArrayList<>();
        for (int i = 0; i < 10000; i++) {
            FringeTypeDto dto = new FringeTypeDto();
            dto.setFringeTypeId(i);
            largeList.add(dto);
        }
        when(fringeTypeService.getFringeTypeList())
                .thenReturn(largeList);

        List<FringeTypeDto> result = controller.getFringeTypeList();

        assertNotNull(result);
        assertEquals(10000, result.size());
    }

    private List<FringeTypeDto> createMockFringeTypeList() {
        List<FringeTypeDto> list = new ArrayList<>();
        list.add(createMockFringeTypeDto());

        FringeTypeDto dto2 = createMockFringeTypeDto();
        dto2.setFringeTypeId(2);
        list.add(dto2);

        return list;
    }

    private FringeTypeDto createMockFringeTypeDto() {
        FringeTypeDto dto = new FringeTypeDto();
        dto.setFringeTypeId(1);
        return dto;
    }
}

