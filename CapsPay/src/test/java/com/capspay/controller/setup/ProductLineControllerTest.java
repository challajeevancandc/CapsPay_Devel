package com.capspay.controller.setup;

import com.capspay.dto.combo.ProductLineComboDto;
import com.capspay.dto.setup.ProductLineDto;
import com.capspay.service.setup.ProductLineService;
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
class ProductLineControllerTest {

    @Mock
    private ProductLineService productLineService;

    @InjectMocks
    private ProductLineController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getProductLineListSuccess() throws Exception {
        List<ProductLineDto> mockList = createMockProductLineList();
        when(productLineService.getProductLineList())
                .thenReturn(mockList);

        List<ProductLineDto> result = controller.getProductLineList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(productLineService, times(1)).getProductLineList();
    }

    @Test
    void getProductLineListEmptyResult() throws Exception {
        when(productLineService.getProductLineList())
                .thenReturn(Collections.emptyList());

        List<ProductLineDto> result = controller.getProductLineList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getProductLineListThrowsException() throws Exception {
        when(productLineService.getProductLineList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getProductLineList());
    }

    @Test
    void saveOrUpdateProductLineSuccess() throws Exception {
        ProductLineDto dto = createMockProductLineDto();
        when(productLineService.saveOrUpdateProductLine(any(ProductLineDto.class)))
                .thenReturn(dto);

        ProductLineDto result = controller.saveOrUpdateProductLine(dto);

        assertNotNull(result);
        verify(productLineService, times(1)).saveOrUpdateProductLine(any(ProductLineDto.class));
    }

    @Test
    void saveOrUpdateProductLineThrowsException() throws Exception {
        ProductLineDto dto = createMockProductLineDto();
        when(productLineService.saveOrUpdateProductLine(any(ProductLineDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateProductLine(dto));
    }

    @Test
    void getProductLineComboListSuccess() throws Exception {
        List<ProductLineComboDto> mockList = createMockProductLineComboList();
        when(productLineService.getProductLineComboList())
                .thenReturn(mockList);

        List<ProductLineComboDto> result = controller.getProductLineComboList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(productLineService, times(1)).getProductLineComboList();
    }

    @Test
    void getProductLineComboListEmptyResult() throws Exception {
        when(productLineService.getProductLineComboList())
                .thenReturn(Collections.emptyList());

        List<ProductLineComboDto> result = controller.getProductLineComboList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getProductLineComboListThrowsException() throws Exception {
        when(productLineService.getProductLineComboList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getProductLineComboList());
    }

    @Test
    void setProductLineServiceTest() {
        ProductLineService newService = mock(ProductLineService.class);
        controller.setProductLineService(newService);
        assertDoesNotThrow(() -> controller.setProductLineService(newService));
    }

    @Test
    void getProductLineListReturnsNull() throws Exception {
        when(productLineService.getProductLineList())
                .thenReturn(null);

        List<ProductLineDto> result = controller.getProductLineList();

        assertNull(result);
    }

    @Test
    void getProductLineComboListReturnsNull() throws Exception {
        when(productLineService.getProductLineComboList())
                .thenReturn(null);

        List<ProductLineComboDto> result = controller.getProductLineComboList();

        assertNull(result);
    }

    @Test
    void saveOrUpdateProductLineWithNullDto() throws Exception {
        when(productLineService.saveOrUpdateProductLine(null))
                .thenThrow(new NullPointerException("Cannot invoke method on null object"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateProductLine(null));
    }

    @Test
    void getProductLineListThrowsNullPointerException() throws Exception {
        when(productLineService.getProductLineList())
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getProductLineList());
    }

    private List<ProductLineDto> createMockProductLineList() {
        List<ProductLineDto> list = new ArrayList<>();
        ProductLineDto dto1 = new ProductLineDto();
        list.add(dto1);

        ProductLineDto dto2 = new ProductLineDto();
        list.add(dto2);

        return list;
    }

    private List<ProductLineComboDto> createMockProductLineComboList() {
        List<ProductLineComboDto> list = new ArrayList<>();
        ProductLineComboDto dto1 = new ProductLineComboDto();
        list.add(dto1);

        ProductLineComboDto dto2 = new ProductLineComboDto();
        list.add(dto2);

        return list;
    }

    private ProductLineDto createMockProductLineDto() {
        ProductLineDto dto = new ProductLineDto();
        return dto;
    }
}
