package com.capspay.controller.rules;

import com.capspay.dto.rules.SickTimeZipCodesDto;
import com.capspay.service.rules.SickTimeZipCodesService;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.ArrayList;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class SickTimeZipCodesControllerTest {

    @Mock
    private SickTimeZipCodesService sickTimeZipCodesService;

    @InjectMocks
    private SickTimeZipCodesController controller;

    @Test
    void controllerNotNull() {
        assertNotNull(controller);
    }

    @Test
    void getSickTimeAccrualRulesListSuccess() throws Exception {
        List<SickTimeZipCodesDto> mockList = new ArrayList<>();
        SickTimeZipCodesDto dto = new SickTimeZipCodesDto();
        dto.setSickTimeZipCodeId(1);
        dto.setZipCodeFrom("10001");
        dto.setZipCodeTo("10010");
        mockList.add(dto);

        when(sickTimeZipCodesService.getSickTimeZipCodesList(1)).thenReturn(mockList);

        List<SickTimeZipCodesDto> result = controller.getSickTimeAccrualRulesList(1);

        assertNotNull(result);
        assertEquals(1, result.size());
        verify(sickTimeZipCodesService, times(1)).getSickTimeZipCodesList(1);
    }

    @Test
    void getSickTimeAccrualRulesListEmptyList() throws Exception {
        when(sickTimeZipCodesService.getSickTimeZipCodesList(1)).thenReturn(new ArrayList<>());

        List<SickTimeZipCodesDto> result = controller.getSickTimeAccrualRulesList(1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getSickTimeAccrualRulesListThrowsException() throws Exception {
        when(sickTimeZipCodesService.getSickTimeZipCodesList(1))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.getSickTimeAccrualRulesList(1));
    }

    @Test
    void saveOrUpdateSicktimeZipCodesWithInvalidZipCodeFrom() {
        SickTimeZipCodesDto dto = new SickTimeZipCodesDto();
        dto.setZipCodeFrom("INVALID");
        dto.setZipCodeTo("10010");
        dto.setSickTimeAccrualRuleId(1);

        Exception exception = assertThrows(Exception.class,
            () -> controller.saveOrUpdateSicktimeZipCodes(dto));

        assertTrue(exception.getMessage().contains("Invalid Zipcode"));
    }

    @Test
    void saveOrUpdateSicktimeZipCodesWithInvalidZipCodeTo() {
        SickTimeZipCodesDto dto = new SickTimeZipCodesDto();
        dto.setZipCodeFrom("10001");
        dto.setZipCodeTo("INVALID");
        dto.setSickTimeAccrualRuleId(1);

        Exception exception = assertThrows(Exception.class,
            () -> controller.saveOrUpdateSicktimeZipCodes(dto));

        assertTrue(exception.getMessage().contains("Invalid Zipcode"));
    }

    @Test
    void saveOrUpdateSicktimeZipCodesWithNullRuleId() throws Exception {
        SickTimeZipCodesDto dto = new SickTimeZipCodesDto();
        dto.setZipCodeFrom("10001");
        dto.setZipCodeTo("10010");
        dto.setSickTimeAccrualRuleId(null);

        SickTimeZipCodesDto result = controller.saveOrUpdateSicktimeZipCodes(dto);

        assertNotNull(result);
        verifyNoInteractions(sickTimeZipCodesService);
    }

    @Test
    void testServiceInjection() {
        assertNotNull(sickTimeZipCodesService);
        verifyNoInteractions(sickTimeZipCodesService);
    }

    @Test
    void testControllerHashCode() {
        assertNotEquals(0, controller.hashCode());
    }

    @Test
    void testControllerToString() {
        assertNotNull(controller.toString());
    }
}

