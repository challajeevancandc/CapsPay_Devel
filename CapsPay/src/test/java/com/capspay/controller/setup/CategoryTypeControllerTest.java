package com.capspay.controller.setup;

import com.capspay.dto.combo.CategoryTypeComboDto;
import com.capspay.dto.setup.CategoryTypeDto;
import com.capspay.service.setup.CategoryTypeService;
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
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class CategoryTypeControllerTest {

    @Mock
    private CategoryTypeService categoryTypeService;

    @InjectMocks
    private CategoryTypeController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getCategoryTypeListSuccess() throws Exception {
        List<CategoryTypeDto> mockList = createMockCategoryTypeList();
        when(categoryTypeService.getCategoryTypeList(anyInt()))
                .thenReturn(mockList);

        List<CategoryTypeDto> result = controller.getCategoryTypeList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(categoryTypeService, times(1)).getCategoryTypeList(anyInt());
    }

    @Test
    void getCategoryTypeListEmptyResult() throws Exception {
        when(categoryTypeService.getCategoryTypeList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<CategoryTypeDto> result = controller.getCategoryTypeList(1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getCategoryTypeListThrowsException() throws Exception {
        when(categoryTypeService.getCategoryTypeList(anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getCategoryTypeList(1));
    }

    @Test
    void saveOrUpdateCategoryTypeSuccess() throws Exception {
        CategoryTypeDto dto = createMockCategoryTypeDto();
        when(categoryTypeService.saveOrUpdateCategoryType(any(CategoryTypeDto.class)))
                .thenReturn(dto);

        CategoryTypeDto result = controller.saveOrUpdateCategoryType(dto);

        assertNotNull(result);
        verify(categoryTypeService, times(1)).saveOrUpdateCategoryType(any(CategoryTypeDto.class));
    }

    @Test
    void saveOrUpdateCategoryTypeThrowsException() throws Exception {
        CategoryTypeDto dto = createMockCategoryTypeDto();
        when(categoryTypeService.saveOrUpdateCategoryType(any(CategoryTypeDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateCategoryType(dto));
    }

    @Test
    void getCategoryTypeComboListSuccess() throws Exception {
        List<CategoryTypeComboDto> mockList = createMockCategoryTypeComboList();
        when(categoryTypeService.getCategoryTypeComboList(anyInt()))
                .thenReturn(mockList);

        List<CategoryTypeComboDto> result = controller.getCategoryTypeComboList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(categoryTypeService, times(1)).getCategoryTypeComboList(anyInt());
    }

    @Test
    void getCategoryTypeComboListByCostGroupSuccess() throws Exception {
        List<CategoryTypeComboDto> mockList = createMockCategoryTypeComboList();
        when(categoryTypeService.getCategoryTypeComboListByCostGroup(anyInt(), anyInt()))
                .thenReturn(mockList);

        List<CategoryTypeComboDto> result = controller.getCategoryTypeComboListByCostGroup(1, 1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(categoryTypeService, times(1)).getCategoryTypeComboListByCostGroup(anyInt(), anyInt());
    }

    @Test
    void getCategoryTypeComboListThrowsException() throws Exception {
        when(categoryTypeService.getCategoryTypeComboList(anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getCategoryTypeComboList(1));
    }

    @Test
    void getCategoryTypeListWithDifferentEorId() throws Exception {
        List<CategoryTypeDto> mockList = createMockCategoryTypeList();
        when(categoryTypeService.getCategoryTypeList(eq(5)))
                .thenReturn(mockList);

        List<CategoryTypeDto> result = controller.getCategoryTypeList(5);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(categoryTypeService, times(1)).getCategoryTypeList(eq(5));
    }

    @Test
    void saveOrUpdateCategoryTypeWithNewRecord() throws Exception {
        CategoryTypeDto dto = createMockCategoryTypeDto();
        dto.setCategoryTypeId(null);
        when(categoryTypeService.saveOrUpdateCategoryType(any(CategoryTypeDto.class)))
                .thenReturn(dto);

        CategoryTypeDto result = controller.saveOrUpdateCategoryType(dto);

        assertNotNull(result);
        verify(categoryTypeService, times(1)).saveOrUpdateCategoryType(any(CategoryTypeDto.class));
    }

    @Test
    void getCategoryTypeComboListByNullEorId() throws Exception {
        List<CategoryTypeComboDto> mockList = createMockCategoryTypeComboList();
        when(categoryTypeService.getCategoryTypeComboList(isNull()))
                .thenReturn(mockList);

        List<CategoryTypeComboDto> result = controller.getCategoryTypeComboList(null);

        assertNotNull(result);
    }

    private List<CategoryTypeDto> createMockCategoryTypeList() {
        List<CategoryTypeDto> list = new ArrayList<>();

        CategoryTypeDto dto1 = new CategoryTypeDto();
        dto1.setCategoryTypeId(1);
        list.add(dto1);

        CategoryTypeDto dto2 = new CategoryTypeDto();
        dto2.setCategoryTypeId(2);
        list.add(dto2);

        return list;
    }

    private CategoryTypeDto createMockCategoryTypeDto() {
        CategoryTypeDto dto = new CategoryTypeDto();
        dto.setCategoryTypeId(1);
        dto.setEorId(1);
        return dto;
    }

    private List<CategoryTypeComboDto> createMockCategoryTypeComboList() {
        List<CategoryTypeComboDto> list = new ArrayList<>();
        list.add(new CategoryTypeComboDto());
        list.add(new CategoryTypeComboDto());
        return list;
    }
}
