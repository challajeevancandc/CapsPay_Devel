package com.capspay.controller.eor;

import com.capspay.dto.eor.AgentMaintenanceDto;
import com.capspay.service.eor.AgentMaintenanceService;
import com.capspay.utils.ResponseList;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.ArrayList;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class AgentMaintenanceControllerTest {

    @Mock
    private AgentMaintenanceService agentMaintenanceService;

    @InjectMocks
    private AgentMaintenanceController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getAgentMaintenanceListSuccess() throws Exception {
        List<AgentMaintenanceDto> mockList = createMockAgentMaintenanceList();
        when(agentMaintenanceService.getAgentMaintenanceList(anyInt(), anyInt(), anyInt(), anyString(),
                anyString(), anyString()))
                .thenReturn(mockList);
        when(agentMaintenanceService.getTotalAgentMaintenance(anyString()))
                .thenReturn(100);

        ResponseList<List<AgentMaintenanceDto>> result = controller.getAgentMaintenanceList(1, 0, 10,
                "agentName", "ASC", "filter");

        assertNotNull(result);
        assertEquals(2, result.getData().size());
        assertTrue(result.getSuccess());
        assertEquals(100, result.getTotal());
    }

    @Test
    void getAgentMaintenanceListThrowsException() throws Exception {
        when(agentMaintenanceService.getAgentMaintenanceList(anyInt(), anyInt(), anyInt(), anyString(),
                anyString(), anyString()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getAgentMaintenanceList(1, 0, 10,
                "agentName", "ASC", "filter"));
    }

    @Test
    void saveOrUpdateAgentMaintenanceSuccess() throws Exception {
        AgentMaintenanceDto dto = new AgentMaintenanceDto();
        when(agentMaintenanceService.saveOrUpdateAgentMaintenance(any(AgentMaintenanceDto.class)))
                .thenReturn(dto);

        AgentMaintenanceDto result = controller.saveOrUpdateAgentMaintenance(dto);

        assertNotNull(result);
        verify(agentMaintenanceService, times(1)).saveOrUpdateAgentMaintenance(any(AgentMaintenanceDto.class));
    }

    @Test
    void saveOrUpdateAgentMaintenanceThrowsException() throws Exception {
        AgentMaintenanceDto dto = new AgentMaintenanceDto();
        when(agentMaintenanceService.saveOrUpdateAgentMaintenance(any(AgentMaintenanceDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateAgentMaintenance(dto));
    }

    @Test
    void checkEmployeeByAgentIdSuccess() throws Exception {
        when(agentMaintenanceService.checkEmployeeByAgentId(anyInt()))
                .thenReturn(5);

        Integer result = controller.CheckEmployeeByAgentId(1);

        assertNotNull(result);
        assertEquals(5, result);
        verify(agentMaintenanceService, times(1)).checkEmployeeByAgentId(anyInt());
    }

    @Test
    void checkEmployeeByAgentIdThrowsException() throws Exception {
        when(agentMaintenanceService.checkEmployeeByAgentId(anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.CheckEmployeeByAgentId(1));
    }

    @Test
    void setAgentMaintenanceServiceTest() {
        AgentMaintenanceService newService = mock(AgentMaintenanceService.class);
        controller.setAgentMaintenanceService(newService);
        assertDoesNotThrow(() -> controller.setAgentMaintenanceService(newService));
    }

    private List<AgentMaintenanceDto> createMockAgentMaintenanceList() {
        List<AgentMaintenanceDto> list = new ArrayList<>();
        list.add(new AgentMaintenanceDto());
        list.add(new AgentMaintenanceDto());
        return list;
    }
}
