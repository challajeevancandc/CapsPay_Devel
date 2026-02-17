package com.capspay.controller.common;

import com.capspay.dto.common.AgentDto;
import com.capspay.service.common.AgentService;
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
class AgentControllerTest {

    @Mock
    private AgentService agentService;

    @InjectMocks
    private AgentController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getAgentListSuccess() throws Exception {
        List<AgentDto> mockList = createMockAgentList();
        when(agentService.getAgentList(anyString(), anyString()))
                .thenReturn(mockList);

        List<AgentDto> result = controller.getAgentList("param", "value");

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(agentService, times(1)).getAgentList("param", "value");
    }

    @Test
    void getAgentListEmptyResult() throws Exception {
        when(agentService.getAgentList(anyString(), anyString()))
                .thenReturn(Collections.emptyList());

        List<AgentDto> result = controller.getAgentList("param", "value");

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getAgentListWithNullParam() throws Exception {
        List<AgentDto> mockList = createMockAgentList();
        when(agentService.getAgentList(isNull(), anyString()))
                .thenReturn(mockList);

        List<AgentDto> result = controller.getAgentList(null, "value");

        assertNotNull(result);
    }

    @Test
    void setAgentServiceTest() {
        AgentService newService = mock(AgentService.class);
        controller.setAgentService(newService);
        assertDoesNotThrow(() -> controller.setAgentService(newService));
    }

    @Test
    void getAgentListThrowsRuntimeException() throws Exception {
        when(agentService.getAgentList(anyString(), anyString()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getAgentList("param", "value"));
    }

    @Test
    void getAgentListThrowsException() throws Exception {
        when(agentService.getAgentList(anyString(), anyString()))
                .thenThrow(new Exception("Database connection failed"));

        assertThrows(Exception.class, () -> controller.getAgentList("param", "value"));
    }

    @Test
    void getAgentListServiceReturnsNull() throws Exception {
        when(agentService.getAgentList(anyString(), anyString()))
                .thenReturn(null);

        List<AgentDto> result = controller.getAgentList("param", "value");

        assertNull(result);
    }

    @Test
    void getAgentListWithBothNullParameters() throws Exception {
        List<AgentDto> mockList = createMockAgentList();
        when(agentService.getAgentList(isNull(), isNull()))
                .thenReturn(mockList);

        List<AgentDto> result = controller.getAgentList(null, null);

        assertNotNull(result);
    }

    @Test
    void getAgentListWithEmptyParamValue() throws Exception {
        List<AgentDto> mockList = createMockAgentList();
        when(agentService.getAgentList(anyString(), eq("")))
                .thenReturn(mockList);

        List<AgentDto> result = controller.getAgentList("param", "");

        assertNotNull(result);
    }

    @Test
    void getAgentListWithSpecialCharacters() throws Exception {
        List<AgentDto> mockList = createMockAgentList();
        when(agentService.getAgentList(anyString(), anyString()))
                .thenReturn(mockList);

        List<AgentDto> result = controller.getAgentList("param", "<script>alert('xss')</script>");

        assertNotNull(result);
    }

    @Test
    void getAgentListWithVeryLongParamValue() throws Exception {
        String longValue = repeatString("a", 10000);
        when(agentService.getAgentList(anyString(), eq(longValue)))
                .thenReturn(Collections.emptyList());

        List<AgentDto> result = controller.getAgentList("param", longValue);

        assertNotNull(result);
    }

    @Test
    void getAgentListThrowsNullPointerException() throws Exception {
        when(agentService.getAgentList(anyString(), anyString()))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getAgentList("param", "value"));
    }

    @Test
    void getAgentListThrowsIllegalArgumentException() throws Exception {
        when(agentService.getAgentList(anyString(), anyString()))
                .thenThrow(new IllegalArgumentException("Invalid parameter"));

        assertThrows(IllegalArgumentException.class, () -> controller.getAgentList("param", "value"));
    }

    @Test
    void getAgentListWithNullParamValue() throws Exception {
        List<AgentDto> mockList = createMockAgentList();
        when(agentService.getAgentList(anyString(), isNull()))
                .thenReturn(mockList);

        List<AgentDto> result = controller.getAgentList("param", null);

        assertNotNull(result);
    }

    @Test
    void getAgentListWithSQLInjectionAttempt() throws Exception {
        String sqlInjection = "'; DROP TABLE agents; --";
        List<AgentDto> mockList = createMockAgentList();
        when(agentService.getAgentList(anyString(), eq(sqlInjection)))
                .thenReturn(mockList);

        List<AgentDto> result = controller.getAgentList("param", sqlInjection);

        assertNotNull(result);
    }

    @Test
    void getAgentListWithUnicodeCharacters() throws Exception {
        String unicode = "测试数据";
        List<AgentDto> mockList = createMockAgentList();
        when(agentService.getAgentList(anyString(), eq(unicode)))
                .thenReturn(mockList);

        List<AgentDto> result = controller.getAgentList("param", unicode);

        assertNotNull(result);
    }

    @Test
    void getAgentListMultipleCalls() throws Exception {
        List<AgentDto> mockList = createMockAgentList();
        when(agentService.getAgentList(anyString(), anyString()))
                .thenReturn(mockList);

        controller.getAgentList("param", "value");
        controller.getAgentList("param", "value");
        controller.getAgentList("param", "value");

        verify(agentService, times(3)).getAgentList("param", "value");
    }

    @Test
    void getAgentListWithDifferentParams() throws Exception {
        List<AgentDto> mockList = createMockAgentList();
        when(agentService.getAgentList(eq("id"), anyString()))
                .thenReturn(mockList);

        List<AgentDto> result = controller.getAgentList("id", "123");

        assertNotNull(result);
        verify(agentService).getAgentList("id", "123");
    }

    @Test
    void setAgentServiceWithNull() {
        assertDoesNotThrow(() -> controller.setAgentService(null));
    }

    private List<AgentDto> createMockAgentList() {
        List<AgentDto> list = new ArrayList<>();
        AgentDto dto1 = new AgentDto();
        dto1.setAgentName("Agent One");
        list.add(dto1);

        AgentDto dto2 = new AgentDto();
        dto2.setAgentName("Agent Two");
        list.add(dto2);

        return list;
    }

    private String repeatString(String s, int times) {
        StringBuilder sb = new StringBuilder(s.length() * Math.max(times, 0));
        for (int i = 0; i < times; i++) sb.append(s);
        return sb.toString();
    }

    @Test
    void agentControllerRepeatStringTest() {
        String base = "x";
        String repeated = repeatString(base, 50);
        assertEquals(50, repeated.length());
    }
}
