package com.capspay.controller.eor;

import com.capspay.dto.eor.BatchUpdateRequest;
import com.capspay.dto.eor.ConsolidateDto;
import com.capspay.service.eor.ConsolidateService;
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
class ConsolidateControllerTest {

    @Mock
    private ConsolidateService consolidateService;

    @InjectMocks
    private ConsolidateController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getConsolidateListSuccess() throws Exception {
        List<ConsolidateDto> mockList = createMockConsolidateListWithTotal();
        when(consolidateService.getConsolidateList(anyInt(), anyInt(), anyInt(), anyInt(), anyInt(),
                anyInt(), anyInt(), anyString(), anyString(), anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);

        ResponseList<List<ConsolidateDto>> result = controller.getConsolidateList(1, 1, 1, 1, 1,
                1, 1, "2024-01-01", "2024-12-31", 0, "batchId", "ASC", 10);

        assertNotNull(result);
        assertEquals(2, result.getData().size());
        assertTrue(result.getSuccess());
        assertEquals(100, result.getTotal());
    }

    @Test
    void updateCheckPrintDatesSuccess() throws Exception {
        BatchUpdateRequest request = new BatchUpdateRequest();
        request.batchIds = new ArrayList<>();
        request.batchIds.add("1");
        request.batchIds.add("2");
        request.checkPrintDate = "2024-06-01";

        doNothing().when(consolidateService).updateCheckPrintDates(anyList(), anyString());

        assertDoesNotThrow(() -> controller.updateCheckPrintDates(request));

        verify(consolidateService, times(1)).updateCheckPrintDates(anyList(), anyString());
    }

    private List<ConsolidateDto> createMockConsolidateListWithTotal() {
        List<ConsolidateDto> list = new ArrayList<>();
        list.add(new ConsolidateDto());
        list.add(new ConsolidateDto());

        ConsolidateDto totalDto = new ConsolidateDto();
        totalDto.setOffsetRecordCount(100);
        list.add(totalDto);

        return list;
    }
}
