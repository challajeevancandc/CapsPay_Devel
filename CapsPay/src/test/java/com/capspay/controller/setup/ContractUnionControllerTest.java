package com.capspay.controller.setup;

import com.capspay.dto.combo.ContractUnionComboDto;
import com.capspay.dto.setup.ContractUnionDto;
import com.capspay.service.setup.ContractUnionService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import javax.servlet.http.Cookie;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class ContractUnionControllerTest {

    @Mock
    private ContractUnionService contractUnionService;

    @Mock
    private HttpServletRequest request;

    @Mock
    private HttpServletResponse response;

    @Mock
    private HttpSession session;

    @InjectMocks
    private ContractUnionController controller;

    @Test
    void getContractUnionListSuccess() throws Exception {
        when(request.getSession()).thenReturn(session);
        List<ContractUnionDto> mockList = createMockContractUnionList();
        when(contractUnionService.getContractUnionList(anyInt())).thenReturn(mockList);

        List<ContractUnionDto> result = controller.getContractUnionList(1, request, response);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(contractUnionService, times(1)).getContractUnionList(anyInt());
        verify(session, times(1)).setAttribute(eq("XSRF-TOKEN"), anyString());
    }

    @Test
    void getContractUnionListEmptyResult() throws Exception {
        when(request.getSession()).thenReturn(session);
        when(contractUnionService.getContractUnionList(anyInt())).thenReturn(Collections.emptyList());

        List<ContractUnionDto> result = controller.getContractUnionList(1, request, response);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getContractUnionListThrowsException() throws Exception {
        when(contractUnionService.getContractUnionList(anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getContractUnionList(1, request, response));
    }

    @Test
    void saveOrUpdateContractUnionCreateSuccess() throws Exception {
        ContractUnionDto inputDto = createMockContractUnionDto();
        inputDto.setContractUnionId(null);

        ContractUnionDto savedDto = createMockContractUnionDto();
        savedDto.setContractUnionId(100);
        savedDto.setUpdateCount(1);

        setupCsrfToken();
        when(contractUnionService.saveOrUpdateContractUnion(any(ContractUnionDto.class)))
                .thenReturn(savedDto);

        ContractUnionDto result = controller.saveOrUpdateContractUnion(inputDto, request);

        assertNotNull(result);
        assertEquals(100, result.getContractUnionId());
        assertEquals("", result.getMessage());
        verify(contractUnionService, times(1)).saveOrUpdateContractUnion(any(ContractUnionDto.class));
    }

    @Test
    void saveOrUpdateContractUnionUpdateSuccess() throws Exception {
        ContractUnionDto inputDto = createMockContractUnionDto();
        inputDto.setContractUnionId(100);

        ContractUnionDto savedDto = createMockContractUnionDto();
        savedDto.setContractUnionId(100);
        savedDto.setUpdateCount(2);

        setupCsrfToken();
        when(contractUnionService.saveOrUpdateContractUnion(any(ContractUnionDto.class)))
                .thenReturn(savedDto);

        ContractUnionDto result = controller.saveOrUpdateContractUnion(inputDto, request);

        assertNotNull(result);
        assertEquals(100, result.getContractUnionId());
    }

    @Test
    void saveOrUpdateContractUnionDuplicateError() throws Exception {
        ContractUnionDto inputDto = createMockContractUnionDto();
        ContractUnionDto savedDto = createMockContractUnionDto();
        savedDto.setUpdateCount(-1);

        setupCsrfToken();
        when(contractUnionService.saveOrUpdateContractUnion(any(ContractUnionDto.class)))
                .thenReturn(savedDto);

        ContractUnionDto result = controller.saveOrUpdateContractUnion(inputDto, request);

        assertNotNull(result);
        assertEquals("The union already exists in the contract - can not add.", result.getMessage());
    }

    @Test
    void saveOrUpdateContractUnionDeleteWithAssignmentError() throws Exception {
        ContractUnionDto inputDto = createMockContractUnionDto();
        ContractUnionDto savedDto = createMockContractUnionDto();
        savedDto.setUpdateCount(-2);

        setupCsrfToken();
        when(contractUnionService.saveOrUpdateContractUnion(any(ContractUnionDto.class)))
                .thenReturn(savedDto);

        ContractUnionDto result = controller.saveOrUpdateContractUnion(inputDto, request);

        assertNotNull(result);
        assertEquals("Can not delete-union it is assigned to some employee.", result.getMessage());
    }

    @Test
    void saveOrUpdateContractUnionConcurrencyError() throws Exception {
        ContractUnionDto inputDto = createMockContractUnionDto();
        ContractUnionDto savedDto = createMockContractUnionDto();
        savedDto.setUpdateCount(-3);

        setupCsrfToken();
        when(contractUnionService.saveOrUpdateContractUnion(any(ContractUnionDto.class)))
                .thenReturn(savedDto);

        ContractUnionDto result = controller.saveOrUpdateContractUnion(inputDto, request);

        assertNotNull(result);
        assertEquals("Someone updated the record, Please refresh before doing anything.", result.getMessage());
    }

    @Test
    void saveOrUpdateContractUnionCsrfTokenMismatch() {
        ContractUnionDto inputDto = createMockContractUnionDto();

        when(request.getSession()).thenReturn(session);
        when(session.getAttribute("XSRF-TOKEN")).thenReturn("token1");
        Cookie cookie = new Cookie("XSRF-TOKEN", "token2");
        when(request.getCookies()).thenReturn(new Cookie[]{cookie});

        assertThrows(Exception.class, () -> controller.saveOrUpdateContractUnion(inputDto, request));
    }

    @Test
    void saveOrUpdateContractUnionNullCsrfToken() {
        ContractUnionDto inputDto = createMockContractUnionDto();

        when(request.getSession()).thenReturn(session);
        when(session.getAttribute("XSRF-TOKEN")).thenReturn("token1");
        Cookie cookie = new Cookie("XSRF-TOKEN", null);
        when(request.getCookies()).thenReturn(new Cookie[]{cookie});

        assertThrows(Exception.class, () -> controller.saveOrUpdateContractUnion(inputDto, request));
    }

    @Test
    void getMissingContractUnionComboListByContractIdSuccess() throws Exception {
        List<ContractUnionComboDto> mockList = createMockContractUnionComboList();
        when(contractUnionService.getMissingContractUnionComboListByContractId(anyInt()))
                .thenReturn(mockList);

        List<ContractUnionComboDto> result = controller.getMissingContractUnionComboListByContractId(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(contractUnionService, times(1)).getMissingContractUnionComboListByContractId(anyInt());
    }

    @Test
    void getMissingContractUnionComboListEmptyResult() throws Exception {
        when(contractUnionService.getMissingContractUnionComboListByContractId(anyInt()))
                .thenReturn(Collections.emptyList());

        List<ContractUnionComboDto> result = controller.getMissingContractUnionComboListByContractId(1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getMissingContractUnionComboListThrowsException() throws Exception {
        when(contractUnionService.getMissingContractUnionComboListByContractId(anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getMissingContractUnionComboListByContractId(1));
    }

    @Test
    void copyUnionSuccess() throws Exception {
        ContractUnionDto mockDto = createMockContractUnionDto();
        setupCsrfToken();
        when(contractUnionService.copyUnion(anyInt(), anyInt(), anyInt(), anyInt(), anyInt()))
                .thenReturn(mockDto);

        ContractUnionDto result = controller.copyUnion(1, 2, 3, 4, 5, request);

        assertNotNull(result);
        verify(contractUnionService, times(1)).copyUnion(anyInt(), anyInt(), anyInt(), anyInt(), anyInt());
    }

    @Test
    void copyUnionNullContractId() throws Exception {
        setupCsrfToken();

        ContractUnionDto result = controller.copyUnion(null, 2, 3, 4, 5, request);

        assertNull(result);
        verify(contractUnionService, never()).copyUnion(anyInt(), anyInt(), anyInt(), anyInt(), anyInt());
    }

    @Test
    void copyUnionNullUnionLocalId() throws Exception {
        setupCsrfToken();

        ContractUnionDto result = controller.copyUnion(1, null, 3, 4, 5, request);

        assertNull(result);
        verify(contractUnionService, never()).copyUnion(anyInt(), anyInt(), anyInt(), anyInt(), anyInt());
    }

    @Test
    void copyUnionCsrfTokenMismatch() {
        when(request.getSession()).thenReturn(session);
        when(session.getAttribute("XSRF-TOKEN")).thenReturn("token1");
        Cookie cookie = new Cookie("XSRF-TOKEN", "token2");
        when(request.getCookies()).thenReturn(new Cookie[]{cookie});

        assertThrows(Exception.class, () -> controller.copyUnion(1, 2, 3, 4, 5, request));
    }

    @Test
    void getContractUnionComboListByContractIdSuccess() throws Exception {
        List<ContractUnionComboDto> mockList = createMockContractUnionComboList();
        when(contractUnionService.getContractUnionComboListByContractId(anyInt()))
                .thenReturn(mockList);

        List<ContractUnionComboDto> result = controller.getContractUnionComboListByContractId(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(contractUnionService, times(1)).getContractUnionComboListByContractId(anyInt());
    }

    @Test
    void getContractUnionComboListByContractIdEmptyResult() throws Exception {
        when(contractUnionService.getContractUnionComboListByContractId(anyInt()))
                .thenReturn(Collections.emptyList());

        List<ContractUnionComboDto> result = controller.getContractUnionComboListByContractId(1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getContractUnionComboListByContractIdThrowsException() throws Exception {
        when(contractUnionService.getContractUnionComboListByContractId(anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getContractUnionComboListByContractId(1));
    }

    @Test
    void deleteContractUnionSuccess() throws Exception {
        List<ContractUnionDto> inputList = createMockContractUnionList();
        when(contractUnionService.deleteContractUnion(anyList())).thenReturn("Success");

        String result = controller.deleteContractUnion(inputList);

        assertNotNull(result);
        verify(contractUnionService, times(1)).checkContractUnionInUse(anyList());
        verify(contractUnionService, times(1)).deleteContractUnion(anyList());
    }

    @Test
    void deleteContractUnionEmptyList() throws Exception {
        List<ContractUnionDto> inputList = Collections.emptyList();
        when(contractUnionService.deleteContractUnion(anyList())).thenReturn("Success");

        String result = controller.deleteContractUnion(inputList);

        assertNotNull(result);
    }

    @Test
    void deleteContractUnionThrowsException() throws Exception {
        List<ContractUnionDto> inputList = createMockContractUnionList();
        doThrow(new RuntimeException("Delete failed"))
                .when(contractUnionService).checkContractUnionInUse(anyList());

        assertThrows(RuntimeException.class, () -> controller.deleteContractUnion(inputList));
    }

    @Test
    void setContractUnionServiceWorks() {
        ContractUnionService newService = mock(ContractUnionService.class);
        controller.setContractUnionService(newService);
        assertNotNull(controller);
    }

    @Test
    void getContractUnionListWithNullContractId() throws Exception {
        when(request.getSession()).thenReturn(session);
        List<ContractUnionDto> mockList = createMockContractUnionList();
        when(contractUnionService.getContractUnionList(isNull())).thenReturn(mockList);

        List<ContractUnionDto> result = controller.getContractUnionList(null, request, response);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateContractUnionThrowsException() throws Exception {
        ContractUnionDto inputDto = createMockContractUnionDto();
        setupCsrfToken();
        when(contractUnionService.saveOrUpdateContractUnion(any(ContractUnionDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(RuntimeException.class, () ->
                controller.saveOrUpdateContractUnion(inputDto, request));
    }

    @Test
    void copyUnionWithAllNullParameters() throws Exception {
        setupCsrfToken();

        ContractUnionDto result = controller.copyUnion(null, null, null, null, null, request);

        assertNull(result);
    }

    @Test
    void getContractUnionListMultipleCalls() throws Exception {
        when(request.getSession()).thenReturn(session);
        List<ContractUnionDto> mockList = createMockContractUnionList();
        when(contractUnionService.getContractUnionList(anyInt())).thenReturn(mockList);

        controller.getContractUnionList(1, request, response);
        controller.getContractUnionList(1, request, response);

        verify(contractUnionService, times(2)).getContractUnionList(anyInt());
    }

    @Test
    void getContractUnionComboListByContractIdWithZeroId() throws Exception {
        List<ContractUnionComboDto> mockList = createMockContractUnionComboList();
        when(contractUnionService.getContractUnionComboListByContractId(eq(0)))
                .thenReturn(mockList);

        List<ContractUnionComboDto> result = controller.getContractUnionComboListByContractId(0);

        assertNotNull(result);
    }

    private void setupCsrfToken() {
        String token = "valid-token";
        when(request.getSession()).thenReturn(session);
        when(session.getAttribute("XSRF-TOKEN")).thenReturn(token);
        Cookie cookie = new Cookie("XSRF-TOKEN", token);
        when(request.getCookies()).thenReturn(new Cookie[]{cookie});
    }

    private List<ContractUnionDto> createMockContractUnionList() {
        List<ContractUnionDto> list = new ArrayList<>();

        ContractUnionDto dto1 = createMockContractUnionDto();
        dto1.setContractUnionId(1);

        ContractUnionDto dto2 = createMockContractUnionDto();
        dto2.setContractUnionId(2);

        list.add(dto1);
        list.add(dto2);

        return list;
    }

    private ContractUnionDto createMockContractUnionDto() {
        ContractUnionDto dto = new ContractUnionDto();
        dto.setContractUnionId(1);
        dto.setContractId(100);
        dto.setUnionLocalId(50);
        dto.setUpdateCount(0);
        return dto;
    }

    private List<ContractUnionComboDto> createMockContractUnionComboList() {
        List<ContractUnionComboDto> list = new ArrayList<>();

        ContractUnionComboDto dto1 = new ContractUnionComboDto();
        dto1.setContractUnionId(1);
        dto1.setUnionLocalId(50);

        ContractUnionComboDto dto2 = new ContractUnionComboDto();
        dto2.setContractUnionId(2);
        dto2.setUnionLocalId(51);

        list.add(dto1);
        list.add(dto2);

        return list;
    }
}

