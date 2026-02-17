package com.capspay.controller.eor;

import com.capspay.dto.combo.GLAccountComboDto;
import com.capspay.dto.eor.GLAccountDto;
import com.capspay.service.eor.GLAccountService;
import com.capspay.utils.ResponseList;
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
class GLAccountControllerTest {

    @Mock
    private GLAccountService glAccountService;

    @InjectMocks
    private GLAccountController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getGLAccountListSuccess() throws Exception {
        List<GLAccountDto> mockList = createMockGLAccountList();
        when(glAccountService.getGLAccountList(anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyString()))
                .thenReturn(mockList);
        when(glAccountService.getTotalGLAccount(anyString()))
                .thenReturn(100);

        ResponseList<List<GLAccountDto>> result = controller.getGLAccountList(1, 0, 10, "glAccountName", "ASC", "filter");

        assertNotNull(result);
        assertEquals(2, result.getData().size());
        assertTrue(result.getSuccess());
        assertEquals(100, result.getTotal());
    }

    @Test
    void getGLAccountListThrowsException() throws Exception {
        when(glAccountService.getGLAccountList(anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyString()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getGLAccountList(1, 0, 10, "glAccountName", "ASC", "filter"));
    }

    @Test
    void saveOrUpdateGLAccountSuccess() throws Exception {
        GLAccountDto dto = new GLAccountDto();
        when(glAccountService.saveOrUpdateGLAccount(any(GLAccountDto.class)))
                .thenReturn(dto);

        GLAccountDto result = controller.saveOrUpdateGLAccount(dto);

        assertNotNull(result);
        verify(glAccountService, times(1)).saveOrUpdateGLAccount(any(GLAccountDto.class));
    }

    @Test
    void saveOrUpdateGLAccountThrowsException() throws Exception {
        GLAccountDto dto = new GLAccountDto();
        when(glAccountService.saveOrUpdateGLAccount(any(GLAccountDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateGLAccount(dto));
    }

    @Test
    void getGLAccountComboListSuccess() throws Exception {
        List<GLAccountComboDto> mockList = createMockGLAccountComboList();
        when(glAccountService.getGLAccountComboList(anyString()))
                .thenReturn(mockList);

        List<GLAccountComboDto> result = controller.getGLAccountComboList("filter");

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(glAccountService, times(1)).getGLAccountComboList(anyString());
    }

    @Test
    void getGLAccountComboListEmptyResult() throws Exception {
        when(glAccountService.getGLAccountComboList(anyString()))
                .thenReturn(Collections.emptyList());

        List<GLAccountComboDto> result = controller.getGLAccountComboList("filter");

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    private List<GLAccountDto> createMockGLAccountList() {
        List<GLAccountDto> list = new ArrayList<>();
        list.add(new GLAccountDto());
        list.add(new GLAccountDto());
        return list;
    }

    private List<GLAccountComboDto> createMockGLAccountComboList() {
        List<GLAccountComboDto> list = new ArrayList<>();
        list.add(new GLAccountComboDto());
        list.add(new GLAccountComboDto());
        return list;
    }
}
