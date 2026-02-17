package com.capspay.controller.setup;

import com.capspay.dto.combo.BenefitGroupComboDto;
import com.capspay.dto.setup.BenefitGroupDto;
import com.capspay.service.setup.BenefitGroupService;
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
class BenefitGroupControllerTest {

    @Mock
    private BenefitGroupService benefitGroupService;

    @InjectMocks
    private BenefitGroupController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getBenefitGroupListSuccess() throws Exception {
        List<BenefitGroupDto> mockList = createMockBenefitGroupList();
        when(benefitGroupService.getBenefitGroupList())
                .thenReturn(mockList);

        List<BenefitGroupDto> result = controller.getBenefitGroupList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(benefitGroupService, times(1)).getBenefitGroupList();
    }

    @Test
    void getBenefitGroupListEmptyResult() throws Exception {
        when(benefitGroupService.getBenefitGroupList())
                .thenReturn(Collections.emptyList());

        List<BenefitGroupDto> result = controller.getBenefitGroupList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getBenefitGroupListThrowsException() throws Exception {
        when(benefitGroupService.getBenefitGroupList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getBenefitGroupList());
    }

    @Test
    void saveOrUpdateBenefitGroupSuccess() throws Exception {
        BenefitGroupDto dto = createMockBenefitGroupDto();
        when(benefitGroupService.saveOrUpdateBenefitGroup(any(BenefitGroupDto.class)))
                .thenReturn(dto);

        BenefitGroupDto result = controller.saveOrUpdateBenefitGroup(dto);

        assertNotNull(result);
        assertTrue(result.getSuccess());
        verify(benefitGroupService, times(1)).saveOrUpdateBenefitGroup(any(BenefitGroupDto.class));
    }

    @Test
    void saveOrUpdateBenefitGroupThrowsException() throws Exception {
        BenefitGroupDto dto = createMockBenefitGroupDto();
        when(benefitGroupService.saveOrUpdateBenefitGroup(any(BenefitGroupDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateBenefitGroup(dto));
    }

    @Test
    void getBenefitGroupComboListSuccess() throws Exception {
        List<BenefitGroupComboDto> mockList = createMockBenefitGroupComboList();
        when(benefitGroupService.getBenefitGroupComboList(anyString()))
                .thenReturn(mockList);

        List<BenefitGroupComboDto> result = controller.getBenefitGroupComboList("filter");

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(benefitGroupService, times(1)).getBenefitGroupComboList(anyString());
    }

    @Test
    void getBenefitGroupComboListEmptyResult() throws Exception {
        when(benefitGroupService.getBenefitGroupComboList(anyString()))
                .thenReturn(Collections.emptyList());

        List<BenefitGroupComboDto> result = controller.getBenefitGroupComboList("filter");

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getBenefitGroupComboListThrowsException() throws Exception {
        when(benefitGroupService.getBenefitGroupComboList(anyString()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getBenefitGroupComboList("filter"));
    }

    @Test
    void setBenefitGroupServiceTest() {
        BenefitGroupService newService = mock(BenefitGroupService.class);
        controller.setBenefitGroupService(newService);
        assertDoesNotThrow(() -> controller.setBenefitGroupService(newService));
    }

    @Test
    void getBenefitGroupListReturnsNull() throws Exception {
        when(benefitGroupService.getBenefitGroupList())
                .thenReturn(null);

        List<BenefitGroupDto> result = controller.getBenefitGroupList();

        assertNull(result);
    }

    @Test
    void getBenefitGroupComboListReturnsNull() throws Exception {
        when(benefitGroupService.getBenefitGroupComboList(anyString()))
                .thenReturn(null);

        List<BenefitGroupComboDto> result = controller.getBenefitGroupComboList("filter");

        assertNull(result);
    }

    @Test
    void saveOrUpdateBenefitGroupWithNullDto() throws Exception {
        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateBenefitGroup(null));
    }

    @Test
    void getBenefitGroupComboListWithNullFilter() throws Exception {
        List<BenefitGroupComboDto> mockList = createMockBenefitGroupComboList();
        when(benefitGroupService.getBenefitGroupComboList(null))
                .thenReturn(mockList);

        List<BenefitGroupComboDto> result = controller.getBenefitGroupComboList(null);

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    private List<BenefitGroupDto> createMockBenefitGroupList() {
        List<BenefitGroupDto> list = new ArrayList<>();
        BenefitGroupDto dto1 = new BenefitGroupDto();
        list.add(dto1);

        BenefitGroupDto dto2 = new BenefitGroupDto();
        list.add(dto2);

        return list;
    }

    private List<BenefitGroupComboDto> createMockBenefitGroupComboList() {
        List<BenefitGroupComboDto> list = new ArrayList<>();
        BenefitGroupComboDto dto1 = new BenefitGroupComboDto();
        list.add(dto1);

        BenefitGroupComboDto dto2 = new BenefitGroupComboDto();
        list.add(dto2);

        return list;
    }

    private BenefitGroupDto createMockBenefitGroupDto() {
        BenefitGroupDto dto = new BenefitGroupDto();
        return dto;
    }
}
