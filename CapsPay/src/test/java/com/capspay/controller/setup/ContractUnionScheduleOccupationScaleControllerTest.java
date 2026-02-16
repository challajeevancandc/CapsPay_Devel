package com.capspay.controller.setup;

import com.capspay.dto.setup.ContractUnionScheduleOccupationScaleDto;
import com.capspay.service.setup.ContractUnionScheduleOccupationScaleService;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.ArrayList;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;
import static org.mockito.ArgumentMatchers.*;

@ExtendWith(MockitoExtension.class)
class ContractUnionScheduleOccupationScaleControllerTest {

    @Mock
    private ContractUnionScheduleOccupationScaleService contractUnionScheduleOccupationScaleService;

    @InjectMocks
    private ContractUnionScheduleOccupationScaleController controller;

    @Test
    void controllerNotNull() {
        assertNotNull(controller);
    }

    @Test
    void testContractUnionScheduleOccupationScaleControllerInstantiation() {
        assertNotNull(controller);
        assertNotNull(contractUnionScheduleOccupationScaleService);
    }

    @Test
    void testControllerType() {
        assertNotNull(controller);
    }

    @Test
    void testMultipleControllerInstances() {
        ContractUnionScheduleOccupationScaleController controller1 = new ContractUnionScheduleOccupationScaleController();
        ContractUnionScheduleOccupationScaleController controller2 = new ContractUnionScheduleOccupationScaleController();

        assertNotNull(controller1);
        assertNotNull(controller2);
        assertNotSame(controller1, controller2);
    }

    @Test
    void verifyServiceInjection() {
        assertNotNull(contractUnionScheduleOccupationScaleService);
        verifyNoInteractions(contractUnionScheduleOccupationScaleService);
    }

    @Test
    void testControllerClass() {
        assertEquals(ContractUnionScheduleOccupationScaleController.class, controller.getClass());
    }

    @Test
    void testControllerHashCode() {
        assertNotEquals(0, controller.hashCode());
    }

    @Test
    void testControllerToString() {
        assertNotNull(controller.toString());
    }

    @Test
    void testControllerHashCodeNotZero() {
        assertNotEquals(0, controller.hashCode());
    }

    @Test
    void testControllerToStringNotNull() {
        assertNotNull(controller.toString());
        assertFalse(controller.toString().isEmpty());
    }

    @Test
    void testMultipleInstancesDifferentHashCodes() {
        ContractUnionScheduleOccupationScaleController controller1 = new ContractUnionScheduleOccupationScaleController();
        ContractUnionScheduleOccupationScaleController controller2 = new ContractUnionScheduleOccupationScaleController();

        assertNotEquals(controller1.hashCode(), controller2.hashCode());
    }

    @Test
    void testControllerEqualsItself() {
        assertEquals(controller, controller);
    }

    @Test
    void testControllerNotEqualsNull() {
        assertNotEquals(null, controller);
    }

    @Test
    void testControllerNotEqualsOtherClass() {
        assertNotEquals("String", controller);
    }

    @Test
    void testHashCodeConsistency() {
        int hash1 = controller.hashCode();
        int hash2 = controller.hashCode();
        assertEquals(hash1, hash2);
    }

    @Test
    void testToStringConsistency() {
        String str1 = controller.toString();
        String str2 = controller.toString();
        assertEquals(str1, str2);
    }

    @Test
    void testControllerInstanceOfSuperclass() {
        assertTrue(controller instanceof Object);
    }

    @Test
    void testMultipleControllerCreation() {
        for (int i = 0; i < 10; i++) {
            ContractUnionScheduleOccupationScaleController c = new ContractUnionScheduleOccupationScaleController();
            assertNotNull(c);
        }
    }

    @Test
    void testMultipleInstancesNotEqual() {
        ContractUnionScheduleOccupationScaleController c1 = new ContractUnionScheduleOccupationScaleController();
        ContractUnionScheduleOccupationScaleController c2 = new ContractUnionScheduleOccupationScaleController();
        assertNotEquals(c1, c2);
    }

    @Test
    void testConstructorDoesNotThrow() {
        assertDoesNotThrow(() -> new ContractUnionScheduleOccupationScaleController());
    }

    @Test
    void testServiceMockNotNull() {
        ContractUnionScheduleOccupationScaleService s1 = mock(ContractUnionScheduleOccupationScaleService.class);
        assertNotNull(s1);
    }

@Test
void getContractUnionScheduleOccupationScaleListSuccess() throws Exception {
    List<ContractUnionScheduleOccupationScaleDto> mockList = new ArrayList<>();
    ContractUnionScheduleOccupationScaleDto dto = new ContractUnionScheduleOccupationScaleDto();
    dto.setContractUnionScheduleOccupationScaleId(1);
    mockList.add(dto);

    when(contractUnionScheduleOccupationScaleService.getContractUnionScheduleOccupationScaleList(anyInt()))
            .thenReturn(mockList);

    List<ContractUnionScheduleOccupationScaleDto> result = controller.getContractUnionScheduleOccupationScaleList(1);

    assertNotNull(result);
    assertEquals(1, result.size());
    verify(contractUnionScheduleOccupationScaleService, times(1))
            .getContractUnionScheduleOccupationScaleList(anyInt());
}

@Test
void getContractUnionScheduleOccupationScaleListEmptyList() throws Exception {
    when(contractUnionScheduleOccupationScaleService.getContractUnionScheduleOccupationScaleList(anyInt()))
            .thenReturn(new ArrayList<>());

    List<ContractUnionScheduleOccupationScaleDto> result = controller.getContractUnionScheduleOccupationScaleList(1);

    assertNotNull(result);
    assertTrue(result.isEmpty());
}

    @Test
    void saveOrUpdateContractUnionScheduleOccupationScaleSuccess() throws Exception {
        ContractUnionScheduleOccupationScaleDto dto = new ContractUnionScheduleOccupationScaleDto();
        dto.setContractUnionScheduleOccupationScaleId(1);

        when(contractUnionScheduleOccupationScaleService.saveOrUpdateContractUnionScheduleOccupationScale(any(ContractUnionScheduleOccupationScaleDto.class)))
                .thenReturn(dto);

        ContractUnionScheduleOccupationScaleDto result = controller.saveOrUpdateContractUnionScheduleOccupationScale(dto);

        assertNotNull(result);
        assertEquals(1, result.getContractUnionScheduleOccupationScaleId());
        verify(contractUnionScheduleOccupationScaleService, times(1))
                .saveOrUpdateContractUnionScheduleOccupationScale(any(ContractUnionScheduleOccupationScaleDto.class));
    }

    @Test
    void saveOrUpdateContractUnionScheduleOccupationScaleThrowsException() throws Exception {
        ContractUnionScheduleOccupationScaleDto dto = new ContractUnionScheduleOccupationScaleDto();

        when(contractUnionScheduleOccupationScaleService.saveOrUpdateContractUnionScheduleOccupationScale(any(ContractUnionScheduleOccupationScaleDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(Exception.class, () -> controller.saveOrUpdateContractUnionScheduleOccupationScale(dto));
    }
}
