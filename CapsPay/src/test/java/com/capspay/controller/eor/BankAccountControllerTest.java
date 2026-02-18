package com.capspay.controller.eor;

import com.capspay.dto.combo.BankAccountComboDto;
import com.capspay.dto.eor.BankAccountDto;
import com.capspay.service.eor.BankAccountService;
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
class BankAccountControllerTest {

    @Mock
    private BankAccountService bankAccountService;

    @InjectMocks
    private BankAccountController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getBankAccountListSuccess() throws Exception {
        List<BankAccountDto> mockList = createMockBankAccountList();
        when(bankAccountService.getBankAccountList(anyInt()))
                .thenReturn(mockList);

        List<BankAccountDto> result = controller.getBankAccountList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(bankAccountService, times(1)).getBankAccountList(anyInt());
    }

    @Test
    void getBankAccountListEmptyResult() throws Exception {
        when(bankAccountService.getBankAccountList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<BankAccountDto> result = controller.getBankAccountList(1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getBankAccountListThrowsException() throws Exception {
        when(bankAccountService.getBankAccountList(anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getBankAccountList(1));
    }

    @Test
    void getBankAccountComboListAPSuccess() throws Exception {
        List<BankAccountComboDto> mockList = createMockBankAccountComboList();
        when(bankAccountService.getBankAccountComboListAP(anyInt(), anyString()))
                .thenReturn(mockList);

        List<BankAccountComboDto> result = controller.getBankAccountComboListAP(1, "123");

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(bankAccountService, times(1)).getBankAccountComboListAP(anyInt(), anyString());
    }

    @Test
    void getBankAccountComboListAPEmptyResult() throws Exception {
        when(bankAccountService.getBankAccountComboListAP(anyInt(), anyString()))
                .thenReturn(Collections.emptyList());

        List<BankAccountComboDto> result = controller.getBankAccountComboListAP(1, "123");

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getBankAccountComboListAPThrowsException() throws Exception {
        when(bankAccountService.getBankAccountComboListAP(anyInt(), anyString()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getBankAccountComboListAP(1, "123"));
    }

    @Test
    void getBankAccountComboListSuccess() throws Exception {
        List<BankAccountComboDto> mockList = createMockBankAccountComboList();
        when(bankAccountService.getBankAccountComboList(anyInt(), anyString()))
                .thenReturn(mockList);

        List<BankAccountComboDto> result = controller.getBankAccountComboList(1, "123");

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(bankAccountService, times(1)).getBankAccountComboList(anyInt(), anyString());
    }

    @Test
    void getBankAccountComboListEmptyResult() throws Exception {
        when(bankAccountService.getBankAccountComboList(anyInt(), anyString()))
                .thenReturn(Collections.emptyList());

        List<BankAccountComboDto> result = controller.getBankAccountComboList(1, "123");

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getBankAccountComboListThrowsException() throws Exception {
        when(bankAccountService.getBankAccountComboList(anyInt(), anyString()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getBankAccountComboList(1, "123"));
    }

    @Test
    void getBankAccountListReturnsNull() throws Exception {
        when(bankAccountService.getBankAccountList(anyInt()))
                .thenReturn(null);

        List<BankAccountDto> result = controller.getBankAccountList(1);

        assertNull(result);
    }

    @Test
    void getBankAccountComboListAPReturnsNull() throws Exception {
        when(bankAccountService.getBankAccountComboListAP(anyInt(), anyString()))
                .thenReturn(null);

        List<BankAccountComboDto> result = controller.getBankAccountComboListAP(1, "123");

        assertNull(result);
    }

    @Test
    void getBankAccountComboListReturnsNull() throws Exception {
        when(bankAccountService.getBankAccountComboList(anyInt(), anyString()))
                .thenReturn(null);

        List<BankAccountComboDto> result = controller.getBankAccountComboList(1, "123");

        assertNull(result);
    }

    @Test
    void getBankAccountComboListWithNullBankNumber() throws Exception {
        List<BankAccountComboDto> mockList = createMockBankAccountComboList();
        when(bankAccountService.getBankAccountComboList(anyInt(), isNull()))
                .thenReturn(mockList);

        List<BankAccountComboDto> result = controller.getBankAccountComboList(1, null);

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    private List<BankAccountDto> createMockBankAccountList() {
        List<BankAccountDto> list = new ArrayList<>();
        BankAccountDto dto1 = new BankAccountDto();
        list.add(dto1);

        BankAccountDto dto2 = new BankAccountDto();
        list.add(dto2);

        return list;
    }

    private List<BankAccountComboDto> createMockBankAccountComboList() {
        List<BankAccountComboDto> list = new ArrayList<>();
        BankAccountComboDto dto1 = new BankAccountComboDto();
        list.add(dto1);

        BankAccountComboDto dto2 = new BankAccountComboDto();
        list.add(dto2);

        return list;
    }
}
