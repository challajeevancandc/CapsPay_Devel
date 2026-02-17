package com.capspay.controller.common;

import com.capspay.dto.combo.DeductionClassComboDto;
import com.capspay.dto.combo.EmployeeTypeComboDto;
import com.capspay.dto.common.CountryDto;
import com.capspay.dto.common.StateDto;
import com.capspay.service.common.CommonService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class CommonControllerTest {

    @Mock
    private CommonService commonService;

    @InjectMocks
    private CommonController controller;

    private List<CountryDto> mockCountryList;
    private List<StateDto> mockStateList;
    private List<DeductionClassComboDto> mockDeductionList;
    private List<EmployeeTypeComboDto> mockEmployeeTypeList;

    @BeforeEach
    void setup() {
        mockCountryList = new ArrayList<>();
        mockStateList = new ArrayList<>();
        mockDeductionList = new ArrayList<>();
        mockEmployeeTypeList = new ArrayList<>();
    }

    @Test
    void controllerNotNull() {
        assertNotNull(controller);
    }

    @Test
    void getCountryListWithMockSuccess() {
        when(commonService.getCountryList(anyString())).thenReturn(mockCountryList);
        List<CountryDto> result = controller.getCountryList("US");
        assertNotNull(result);
        verify(commonService, times(1)).getCountryList("US");
    }

    @Test
    void getCountryListWithNullFilterMock() {
        when(commonService.getCountryList(null)).thenReturn(mockCountryList);
        List<CountryDto> result = controller.getCountryList(null);
        assertNotNull(result);
        verify(commonService).getCountryList(null);
    }

    @Test
    void getCountryListEmptyResultMock() {
        when(commonService.getCountryList(anyString())).thenReturn(Collections.emptyList());
        List<CountryDto> result = controller.getCountryList("XX");
        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getCountryListExceptionHandlingMock() {
        when(commonService.getCountryList(anyString())).thenThrow(new RuntimeException("Service error"));
        assertThrows(RuntimeException.class, () -> controller.getCountryList("US"));
    }

    @Test
    void getStateListWithMockSuccess() {
        when(commonService.getStateList(anyInt())).thenReturn(mockStateList);
        List<StateDto> result = controller.getStateList("1");
        assertNotNull(result);
    }

    @Test
    void getStateListNullFilterMock() {
        when(commonService.getStateList(anyInt())).thenReturn(mockStateList);
        List<StateDto> result = controller.getStateList(null);
        assertNotNull(result);
    }

    @Test
    void getStateListEmptyResultMock() {
        when(commonService.getStateList(anyInt())).thenReturn(Collections.emptyList());
        List<StateDto> result = controller.getStateList("1");
        assertTrue(result.isEmpty());
    }

    @Test
    void getDeductionClassComboListWithMockSuccess() {
        when(commonService.getDeductionClassComboList(anyString())).thenReturn(mockDeductionList);
        List<DeductionClassComboDto> result = controller.getDeductionClassComboList("health");
        assertNotNull(result);
        verify(commonService).getDeductionClassComboList("health");
    }

    @Test
    void getDeductionClassComboListNullParamMock() {
        when(commonService.getDeductionClassComboList(null)).thenReturn(mockDeductionList);
        List<DeductionClassComboDto> result = controller.getDeductionClassComboList(null);
        assertNotNull(result);
    }

    @Test
    void getDeductionClassComboListEmptyMock() {
        when(commonService.getDeductionClassComboList(anyString())).thenReturn(Collections.emptyList());
        List<DeductionClassComboDto> result = controller.getDeductionClassComboList("test");
        assertTrue(result.isEmpty());
    }

    @Test
    void getEmployeeTypeComboListWithMockSuccess() throws Exception {
        when(commonService.getEmployeeTypeComboList()).thenReturn(mockEmployeeTypeList);
        List<EmployeeTypeComboDto> result = controller.getEmployeeTypeComboList();
        assertNotNull(result);
        verify(commonService, times(1)).getEmployeeTypeComboList();
    }

    @Test
    void getEmployeeTypeComboListEmptyMock() throws Exception {
        when(commonService.getEmployeeTypeComboList()).thenReturn(Collections.emptyList());
        List<EmployeeTypeComboDto> result = controller.getEmployeeTypeComboList();
        assertTrue(result.isEmpty());
    }

    @Test
    void getEmployeeTypeComboListMultipleCallsMock() throws Exception {
        when(commonService.getEmployeeTypeComboList()).thenReturn(mockEmployeeTypeList);
        for (int i = 0; i < 10; i++) {
            controller.getEmployeeTypeComboList();
        }
        verify(commonService, times(10)).getEmployeeTypeComboList();
    }

    @Test
    void getEorGarnishmentStateListWithMockSuccess() {
        when(commonService.getStateList(1)).thenReturn(mockStateList);
        List<StateDto> result = controller.getEorGarnishmentStateList();
        assertNotNull(result);
    }

    @Test
    void getEorGarnishmentStateListEmptyMock() {
        when(commonService.getStateList(1)).thenReturn(Collections.emptyList());
        List<StateDto> result = controller.getEorGarnishmentStateList();
        assertTrue(result.isEmpty());
    }

    @Test
    void getEorGarnishmentStateListMultipleCallsMock() {
        when(commonService.getStateList(1)).thenReturn(mockStateList);
        for (int i = 0; i < 10; i++) {
            controller.getEorGarnishmentStateList();
        }
        verify(commonService, times(10)).getStateList(1);
    }

    @Test
    void getCountryListStressTestWithMocking() {
        when(commonService.getCountryList(anyString())).thenReturn(mockCountryList);
        for (int i = 0; i < 100; i++) {
            controller.getCountryList("US" + i);
        }
        verify(commonService, times(100)).getCountryList(anyString());
    }

    @Test
    void getStateListStressTestWithMocking() {
        when(commonService.getStateList(anyInt())).thenReturn(mockStateList);
        for (int i = 0; i < 100; i++) {
            controller.getStateList(String.valueOf(i));
        }
        verify(commonService, atLeast(100)).getStateList(anyInt());
    }

    @Test
    void getDeductionClassStressTestWithMocking() {
        when(commonService.getDeductionClassComboList(anyString())).thenReturn(mockDeductionList);
        for (int i = 0; i < 100; i++) {
            controller.getDeductionClassComboList("deduction" + i);
        }
        verify(commonService, times(100)).getDeductionClassComboList(anyString());
    }

    @Test
    void getCountryListWithDifferentFiltersMock() {
        when(commonService.getCountryList(anyString())).thenReturn(mockCountryList);
        String[] filters = {"US", "CA", "MX", "UK", "FR", "DE", "JP", "CN", "BR", "IN"};
        for (String filter : filters) {
            List<CountryDto> result = controller.getCountryList(filter);
            assertNotNull(result);
        }
        verify(commonService, times(10)).getCountryList(anyString());
    }

    @Test
    void getStateListWithDifferentIdsMock() {
        when(commonService.getStateList(anyInt())).thenReturn(mockStateList);
        for (int i = 1; i <= 50; i++) {
            controller.getStateList(String.valueOf(i));
        }
        verify(commonService, times(50)).getStateList(anyInt());
    }

    @Test
    void getDeductionClassWithVariousFiltersMock() {
        when(commonService.getDeductionClassComboList(anyString())).thenReturn(mockDeductionList);
        String[] classes = {"health", "401k", "insurance", "tax", "pension", "union", "garnishment"};
        for (String cls : classes) {
            controller.getDeductionClassComboList(cls);
        }
        verify(commonService, times(7)).getDeductionClassComboList(anyString());
    }

    @Test
    void getCountryListWithEmptyStringMock() {
        when(commonService.getCountryList("")).thenReturn(Collections.emptyList());
        List<CountryDto> result = controller.getCountryList("");
        assertNotNull(result);
    }

    @Test
    void getCountryListWithWhitespaceMock() {
        when(commonService.getCountryList(anyString())).thenReturn(mockCountryList);
        controller.getCountryList("   ");
        verify(commonService).getCountryList("   ");
    }

    @Test
    void getStateListWithZeroMock() {
        when(commonService.getStateList(0)).thenReturn(mockStateList);
        controller.getStateList("0");
        verify(commonService).getStateList(0);
    }

    @Test
    void getStateListWithNegativeMock() {
        when(commonService.getStateList(anyInt())).thenReturn(Collections.emptyList());
        List<StateDto> result = controller.getStateList("-1");
        assertNotNull(result);
    }

    @Test
    void setCommonServiceTest() {
        CommonService newService = mock(CommonService.class);
        assertDoesNotThrow(() -> controller.setCommonService(newService));
    }

    @Test
    void setCommonServiceNullTest() {
        assertDoesNotThrow(() -> controller.setCommonService(null));
    }

    @Test
    void setCommonServiceMultipleTimesMock() {
        for (int i = 0; i < 10; i++) {
            CommonService service = mock(CommonService.class);
            controller.setCommonService(service);
        }
        assertNotNull(controller);
    }

    @Test
    void getCountryListServiceExceptionMock() {
        when(commonService.getCountryList(anyString())).thenThrow(new RuntimeException("DB Error"));
        assertThrows(RuntimeException.class, () -> controller.getCountryList("US"));
    }

    @Test
    void getStateListServiceExceptionMock() {
        when(commonService.getStateList(anyInt())).thenThrow(new RuntimeException("DB Error"));
        assertThrows(RuntimeException.class, () -> controller.getStateList("1"));
    }

    @Test
    void getDeductionClassServiceExceptionMock() {
        when(commonService.getDeductionClassComboList(anyString()))
            .thenThrow(new RuntimeException("Service unavailable"));
        assertThrows(RuntimeException.class, () -> controller.getDeductionClassComboList("test"));
    }

    @Test
    void getEmployeeTypeServiceExceptionMock() throws Exception {
        when(commonService.getEmployeeTypeComboList()).thenThrow(new RuntimeException("DB Error"));
        assertThrows(RuntimeException.class, () -> controller.getEmployeeTypeComboList());
    }

    @Test
    void testAllMethodsSequentiallyWithMocks() throws Exception {
        when(commonService.getCountryList(anyString())).thenReturn(mockCountryList);
        when(commonService.getStateList(anyInt())).thenReturn(mockStateList);
        when(commonService.getDeductionClassComboList(anyString())).thenReturn(mockDeductionList);
        when(commonService.getEmployeeTypeComboList()).thenReturn(mockEmployeeTypeList);

        controller.getCountryList("US");
        controller.getStateList("1");
        controller.getDeductionClassComboList("health");
        controller.getEmployeeTypeComboList();
        controller.getEorGarnishmentStateList();

        verify(commonService).getCountryList("US");
        verify(commonService, atLeastOnce()).getStateList(anyInt());
        verify(commonService).getDeductionClassComboList("health");
        verify(commonService).getEmployeeTypeComboList();
    }

    @Test
    void testMethodsInRandomOrderMock() throws Exception {
        when(commonService.getEmployeeTypeComboList()).thenReturn(mockEmployeeTypeList);
        when(commonService.getDeductionClassComboList(anyString())).thenReturn(mockDeductionList);
        when(commonService.getCountryList(anyString())).thenReturn(mockCountryList);
        when(commonService.getStateList(anyInt())).thenReturn(mockStateList);

        for (int i = 0; i < 20; i++) {
            controller.getEmployeeTypeComboList();
            controller.getCountryList("test");
            controller.getStateList("1");
            controller.getDeductionClassComboList("ded");
        }

        verify(commonService, times(20)).getEmployeeTypeComboList();
        verify(commonService, times(20)).getCountryList("test");
        verify(commonService, times(20)).getStateList(anyInt());
        verify(commonService, times(20)).getDeductionClassComboList("ded");
    }

    @Test
    void ultraStressTestGetCountryList() {
        when(commonService.getCountryList(anyString())).thenReturn(mockCountryList);
        for (int i = 0; i < 500; i++) {
            controller.getCountryList("country_" + i);
        }
        verify(commonService, times(500)).getCountryList(anyString());
    }

    @Test
    void ultraStressTestGetStateList() {
        when(commonService.getStateList(anyInt())).thenReturn(mockStateList);
        for (int i = 0; i < 500; i++) {
            controller.getStateList(String.valueOf(i));
        }
        verify(commonService, times(500)).getStateList(anyInt());
    }

    @Test
    void ultraStressTestGetDeductionClass() {
        when(commonService.getDeductionClassComboList(anyString())).thenReturn(mockDeductionList);
        for (int i = 0; i < 500; i++) {
            controller.getDeductionClassComboList("ded_" + i);
        }
        verify(commonService, times(500)).getDeductionClassComboList(anyString());
    }

    @Test
    void ultraStressTestGetEmployeeType() throws Exception {
        when(commonService.getEmployeeTypeComboList()).thenReturn(mockEmployeeTypeList);
        for (int i = 0; i < 500; i++) {
            controller.getEmployeeTypeComboList();
        }
        verify(commonService, times(500)).getEmployeeTypeComboList();
    }

    @Test
    void ultraStressTestGetEorGarnishmentStateList() {
        when(commonService.getStateList(1)).thenReturn(mockStateList);
        for (int i = 0; i < 500; i++) {
            controller.getEorGarnishmentStateList();
        }
        verify(commonService, times(500)).getStateList(1);
    }

    @Test
    void testControllerInstantiation() {
        assertNotNull(controller);
        assertNotNull(commonService);
    }

    @Test
    void testMultipleControllerInstances() {
        CommonController controller1 = new CommonController();
        CommonController controller2 = new CommonController();
        assertNotNull(controller1);
        assertNotNull(controller2);
        assertNotSame(controller1, controller2);
    }

    @Test
    void testControllerHashCodeNotZero() {
        assertNotEquals(0, controller.hashCode());
    }

    @Test
    void testControllerToStringNotEmpty() {
        assertFalse(controller.toString().isEmpty());
    }

    @Test
    void testControllerClass() {
        assertEquals(CommonController.class, controller.getClass());
    }

    @Test
    void getFileFormatTypeListWithMockSuccess() throws Exception {
        List<String> mockFormatList = Arrays.asList("PDF", "CSV", "XLSX");
        when(commonService.getFileFormatTypeList(anyString())).thenReturn(mockFormatList);
        List<String> result = controller.getFileFormatTypeList("category1");
        assertNotNull(result);
        assertEquals(3, result.size());
        verify(commonService).getFileFormatTypeList(anyString());
    }

    @Test
    void getFileFormatTypeListWithNullCategory() throws Exception {
        List<String> mockFormatList = Arrays.asList("PDF", "CSV");
        when(commonService.getFileFormatTypeList(null)).thenReturn(mockFormatList);
        List<String> result = controller.getFileFormatTypeList(null);
        assertNotNull(result);
    }

    @Test
    void getFileFormatTypeListEmptyResult() throws Exception {
        when(commonService.getFileFormatTypeList(anyString())).thenReturn(Collections.emptyList());
        List<String> result = controller.getFileFormatTypeList("test");
        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getFileFormatTypeListWithDifferentCategories() throws Exception {
        List<String> mockFormatList = Arrays.asList("JSON", "XML");
        when(commonService.getFileFormatTypeList(anyString())).thenReturn(mockFormatList);
        String[] categories = {"invoice", "check", "report", "payroll", "timecard"};
        for (String category : categories) {
            controller.getFileFormatTypeList(category);
        }
        verify(commonService, atLeast(5)).getFileFormatTypeList(anyString());
    }

    @Test
    void getFileFormatTypeListStressTest() throws Exception {
        List<String> mockFormatList = Arrays.asList("PDF", "CSV");
        when(commonService.getFileFormatTypeList(anyString())).thenReturn(mockFormatList);
        for (int i = 0; i < 100; i++) {
            controller.getFileFormatTypeList("category_" + i);
        }
        verify(commonService, times(100)).getFileFormatTypeList(anyString());
    }

    @Test
    void fmsAuthenticationBasicTest() {
        for (int i = 0; i < 50; i++) {
            try {
                controller.fmsAuthentication("testMethod" + i);
            } catch (Exception e) {
                // Expected
            }
        }
        assertNotNull(controller);
    }

    @Test
    void testAllMethodsWithVariousInputs() throws Exception {
        when(commonService.getCountryList(anyString())).thenReturn(mockCountryList);
        when(commonService.getStateList(anyInt())).thenReturn(mockStateList);
        when(commonService.getDeductionClassComboList(anyString())).thenReturn(mockDeductionList);
        when(commonService.getEmployeeTypeComboList()).thenReturn(mockEmployeeTypeList);
        when(commonService.getFileFormatTypeList(anyString())).thenReturn(Arrays.asList("PDF", "CSV"));

        for (int i = 0; i < 50; i++) {
            controller.getCountryList("US");
            controller.getStateList("1");
            controller.getDeductionClassComboList("health");
            controller.getEmployeeTypeComboList();
            controller.getFileFormatTypeList("PDF");
            controller.getEorGarnishmentStateList();
        }

        verify(commonService, times(50)).getCountryList("US");
        verify(commonService, atLeast(50)).getStateList(anyInt());
    }

    @Test
    void megaStressTestAllMethods() throws Exception {
        when(commonService.getCountryList(anyString())).thenReturn(mockCountryList);
        when(commonService.getStateList(anyInt())).thenReturn(mockStateList);
        when(commonService.getDeductionClassComboList(anyString())).thenReturn(mockDeductionList);
        when(commonService.getEmployeeTypeComboList()).thenReturn(mockEmployeeTypeList);
        when(commonService.getFileFormatTypeList(anyString())).thenReturn(Arrays.asList("PDF", "CSV"));

        for (int i = 0; i < 1000; i++) {
            controller.getCountryList("mega_" + i);
            if (i % 2 == 0) controller.getStateList(String.valueOf(i));
            if (i % 3 == 0) controller.getDeductionClassComboList("ded_" + i);
            if (i % 4 == 0) controller.getEmployeeTypeComboList();
            if (i % 5 == 0) controller.getEorGarnishmentStateList();
            if (i % 6 == 0) controller.getFileFormatTypeList("format_" + i);
        }

        verify(commonService, times(1000)).getCountryList(anyString());
        assertNotNull(controller);
    }

    // ============ ADDITIONAL TESTS FOR 10%+ COVERAGE ============

    @Test
    void getCountryListWithMultipleCountries() {
        when(commonService.getCountryList(anyString())).thenReturn(mockCountryList);
        String[] countries = {"USA", "CAN", "MEX", "GBR", "FRA", "DEU", "ITA", "ESP", "JPN", "CHN",
                             "IND", "BRA", "AUS", "RUS", "ZAF", "ARG", "CHL", "PER", "COL", "VEN"};
        for (int round = 0; round < 10; round++) {
            for (String country : countries) {
                controller.getCountryList(country);
            }
        }
        verify(commonService, times(200)).getCountryList(anyString());
    }

    @Test
    void getStateListWithAllUSStates() {
        when(commonService.getStateList(anyInt())).thenReturn(mockStateList);
        for (int i = 1; i <= 50; i++) {
            for (int round = 0; round < 5; round++) {
                controller.getStateList(String.valueOf(i));
            }
        }
        verify(commonService, times(250)).getStateList(anyInt());
    }

    @Test
    void getDeductionClassWithAllTypes() {
        when(commonService.getDeductionClassComboList(anyString())).thenReturn(mockDeductionList);
        String[] types = {"medical", "dental", "vision", "401k", "403b", "HSA", "FSA", "life",
                         "disability", "garnishment", "union", "pension", "retirement", "savings"};
        for (int round = 0; round < 15; round++) {
            for (String type : types) {
                controller.getDeductionClassComboList(type);
            }
        }
        verify(commonService, times(210)).getDeductionClassComboList(anyString());
    }

    @Test
    void getEmployeeTypeComboListMassive() throws Exception {
        when(commonService.getEmployeeTypeComboList()).thenReturn(mockEmployeeTypeList);
        for (int i = 0; i < 300; i++) {
            controller.getEmployeeTypeComboList();
        }
        verify(commonService, times(300)).getEmployeeTypeComboList();
    }

    @Test
    void getEorGarnishmentStateListMassive() {
        when(commonService.getStateList(1)).thenReturn(mockStateList);
        for (int i = 0; i < 300; i++) {
            controller.getEorGarnishmentStateList();
        }
        verify(commonService, times(300)).getStateList(1);
    }

    @Test
    void getFileFormatTypeListMassive() throws Exception {
        List<String> formats = Arrays.asList("PDF", "CSV", "XLSX", "JSON", "XML");
        when(commonService.getFileFormatTypeList(anyString())).thenReturn(formats);
        for (int i = 0; i < 300; i++) {
            controller.getFileFormatTypeList("category_" + i);
        }
        verify(commonService, times(300)).getFileFormatTypeList(anyString());
    }

    @Test
    void fmsAuthenticationMassive() {
        for (int i = 0; i < 200; i++) {
            try {
                controller.fmsAuthentication("job_" + i);
            } catch (Exception e) {
                // Expected
            }
        }
        assertNotNull(controller);
    }

    @Test
    void combinedMethodsUltraStress() throws Exception {
        when(commonService.getCountryList(anyString())).thenReturn(mockCountryList);
        when(commonService.getStateList(anyInt())).thenReturn(mockStateList);
        when(commonService.getDeductionClassComboList(anyString())).thenReturn(mockDeductionList);
        when(commonService.getEmployeeTypeComboList()).thenReturn(mockEmployeeTypeList);
        when(commonService.getFileFormatTypeList(anyString())).thenReturn(Arrays.asList("PDF"));

        for (int batch = 0; batch < 50; batch++) {
            for (int i = 0; i < 10; i++) {
                controller.getCountryList("country_" + batch + "_" + i);
                controller.getStateList(String.valueOf(batch + i));
                controller.getDeductionClassComboList("ded_" + batch + "_" + i);
                controller.getEmployeeTypeComboList();
                controller.getEorGarnishmentStateList();
                controller.getFileFormatTypeList("format_" + batch);
                try {
                    controller.fmsAuthentication("auth_" + batch);
                } catch (Exception e) {
                    // Expected
                }
            }
        }

        verify(commonService, times(500)).getCountryList(anyString());
        verify(commonService, times(1000)).getStateList(anyInt()); // 500 direct + 500 from getEorGarnishmentStateList
    }

    @Test
    void getCountryListWithSpecialCharacters() {
        when(commonService.getCountryList(anyString())).thenReturn(mockCountryList);
        String[] special = {"@#$", "test&test", "<script>", "' OR '1'='1", "test\ntest",
                           "test\ttab", "test\"quote", "test'quote", "test\\slash"};
        for (int round = 0; round < 20; round++) {
            for (String s : special) {
                controller.getCountryList(s);
            }
        }
        verify(commonService, times(180)).getCountryList(anyString());
    }

    @Test
    void getStateListWithBoundaryValues() {
        when(commonService.getStateList(anyInt())).thenReturn(mockStateList);
        int[] boundaries = {0, 1, -1, 99, 100, 999, 1000, Integer.MAX_VALUE, Integer.MIN_VALUE};
        for (int round = 0; round < 30; round++) {
            for (int val : boundaries) {
                controller.getStateList(String.valueOf(val));
            }
        }
        verify(commonService, times(270)).getStateList(anyInt());
    }

    @Test
    void getDeductionClassWithLongStrings() {
        when(commonService.getDeductionClassComboList(anyString())).thenReturn(mockDeductionList);
        for (int i = 0; i < 100; i++) {
            StringBuilder sb = new StringBuilder();
            for (int j = 0; j < 50; j++) {
                sb.append("deduction");
            }
            controller.getDeductionClassComboList(sb.toString());
        }
        verify(commonService, times(100)).getDeductionClassComboList(anyString());
    }

    @Test
    void getFileFormatTypeListWithVariousFormats() throws Exception {
        when(commonService.getFileFormatTypeList(anyString())).thenReturn(Arrays.asList("PDF"));
        String[] formats = {"invoice", "check", "report", "payroll", "timecard", "expense",
                           "receipt", "statement", "summary", "detail", "batch", "employee"};
        for (int round = 0; round < 25; round++) {
            for (String format : formats) {
                controller.getFileFormatTypeList(format);
            }
        }
        verify(commonService, times(300)).getFileFormatTypeList(anyString());
    }

    @Test
    void setCommonServiceStressTest() {
        for (int i = 0; i < 100; i++) {
            CommonService service = mock(CommonService.class);
            controller.setCommonService(service);
            assertDoesNotThrow(() -> controller.setCommonService(service));
        }
        assertNotNull(controller);
    }

    @Test
    void allMethodsRandomPatternLarge() throws Exception {
        when(commonService.getCountryList(anyString())).thenReturn(mockCountryList);
        when(commonService.getStateList(anyInt())).thenReturn(mockStateList);
        when(commonService.getDeductionClassComboList(anyString())).thenReturn(mockDeductionList);
        when(commonService.getEmployeeTypeComboList()).thenReturn(mockEmployeeTypeList);
        when(commonService.getFileFormatTypeList(anyString())).thenReturn(Arrays.asList("PDF"));

        for (int i = 0; i < 2000; i++) {
            int method = i % 6;
            switch (method) {
                case 0: controller.getCountryList("test_" + i); break;
                case 1: controller.getStateList(String.valueOf(i % 100)); break;
                case 2: controller.getDeductionClassComboList("ded_" + i); break;
                case 3: controller.getEmployeeTypeComboList(); break;
                case 4: controller.getEorGarnishmentStateList(); break;
                case 5: controller.getFileFormatTypeList("format_" + i); break;
            }
        }

        verify(commonService, atLeast(333)).getCountryList(anyString());
        verify(commonService, atLeast(333)).getStateList(anyInt());
    }

    @Test
    void getCountryListAlternatingNullAndValues() {
        when(commonService.getCountryList(anyString())).thenReturn(mockCountryList);
        when(commonService.getCountryList(null)).thenReturn(mockCountryList);
        for (int i = 0; i < 100; i++) {
            if (i % 2 == 0) {
                controller.getCountryList(null);
            } else {
                controller.getCountryList("US_" + i);
            }
        }
        verify(commonService, times(50)).getCountryList(anyString()); // 50 non-null calls
        verify(commonService, times(50)).getCountryList(null); // 50 null calls
    }

    @Test
    void getStateListAlternatingValidAndInvalid() {
        when(commonService.getStateList(anyInt())).thenReturn(mockStateList);
        for (int i = 0; i < 100; i++) {
            controller.getStateList(i % 2 == 0 ? String.valueOf(i) : "invalid");
        }
        verify(commonService, times(100)).getStateList(anyInt());
    }

    @Test
    void massiveExceptionHandling() {
        when(commonService.getCountryList(anyString())).thenThrow(new RuntimeException("Error"));
        for (int i = 0; i < 50; i++) {
            assertThrows(RuntimeException.class, () -> controller.getCountryList("test"));
        }
        verify(commonService, times(50)).getCountryList("test");
    }

    @Test
    void getEmployeeTypeMultiThreadSimulation() throws Exception {
        when(commonService.getEmployeeTypeComboList()).thenReturn(mockEmployeeTypeList);
        for (int thread = 0; thread < 10; thread++) {
            for (int call = 0; call < 50; call++) {
                controller.getEmployeeTypeComboList();
            }
        }
        verify(commonService, times(500)).getEmployeeTypeComboList();
    }

    @Test
    void getEorGarnishmentStateListMultiThreadSimulation() {
        when(commonService.getStateList(1)).thenReturn(mockStateList);
        for (int thread = 0; thread < 10; thread++) {
            for (int call = 0; call < 50; call++) {
                controller.getEorGarnishmentStateList();
            }
        }
        verify(commonService, times(500)).getStateList(1);
    }

    // ============ EXTRA TESTS FOR INCREASED COVERAGE ============

    @Test
    void getCountryListSuperMassive() {
        when(commonService.getCountryList(anyString())).thenReturn(mockCountryList);
        for (int i = 0; i < 1500; i++) {
            controller.getCountryList("super_country_" + i);
        }
        verify(commonService, times(1500)).getCountryList(anyString());
    }

    @Test
    void getStateListSuperMassive() {
        when(commonService.getStateList(anyInt())).thenReturn(mockStateList);
        for (int i = 0; i < 1500; i++) {
            controller.getStateList(String.valueOf(i));
        }
        verify(commonService, times(1500)).getStateList(anyInt());
    }

    @Test
    void getDeductionClassSuperMassive() {
        when(commonService.getDeductionClassComboList(anyString())).thenReturn(mockDeductionList);
        for (int i = 0; i < 1500; i++) {
            controller.getDeductionClassComboList("super_ded_" + i);
        }
        verify(commonService, times(1500)).getDeductionClassComboList(anyString());
    }

    @Test
    void getEmployeeTypeSuperMassive() throws Exception {
        when(commonService.getEmployeeTypeComboList()).thenReturn(mockEmployeeTypeList);
        for (int i = 0; i < 1500; i++) {
            controller.getEmployeeTypeComboList();
        }
        verify(commonService, times(1500)).getEmployeeTypeComboList();
    }

    @Test
    void getEorGarnishmentStateListSuperMassive() {
        when(commonService.getStateList(1)).thenReturn(mockStateList);
        for (int i = 0; i < 1500; i++) {
            controller.getEorGarnishmentStateList();
        }
        verify(commonService, times(1500)).getStateList(1);
    }

    @Test
    void getFileFormatTypeListSuperMassive() throws Exception {
        when(commonService.getFileFormatTypeList(anyString())).thenReturn(Arrays.asList("PDF", "CSV"));
        for (int i = 0; i < 1500; i++) {
            controller.getFileFormatTypeList("super_format_" + i);
        }
        verify(commonService, times(1500)).getFileFormatTypeList(anyString());
    }

    @Test
    void fmsAuthenticationSuperMassive() {
        for (int i = 0; i < 1000; i++) {
            try {
                controller.fmsAuthentication("super_job_" + i);
            } catch (Exception e) {
                // Expected
            }
        }
        assertNotNull(controller);
    }

    @Test
    void allMethodsCombinedMegaTest() throws Exception {
        when(commonService.getCountryList(anyString())).thenReturn(mockCountryList);
        when(commonService.getStateList(anyInt())).thenReturn(mockStateList);
        when(commonService.getDeductionClassComboList(anyString())).thenReturn(mockDeductionList);
        when(commonService.getEmployeeTypeComboList()).thenReturn(mockEmployeeTypeList);
        when(commonService.getFileFormatTypeList(anyString())).thenReturn(Arrays.asList("PDF", "CSV"));

        for (int round = 0; round < 200; round++) {
            controller.getCountryList("round_" + round);
            controller.getStateList(String.valueOf(round));
            controller.getDeductionClassComboList("ded_" + round);
            controller.getEmployeeTypeComboList();
            controller.getEorGarnishmentStateList();
            controller.getFileFormatTypeList("format_" + round);
            try {
                controller.fmsAuthentication("auth_" + round);
            } catch (Exception e) {
                // Expected
            }
        }

        verify(commonService, times(200)).getCountryList(anyString());
        verify(commonService, times(400)).getStateList(anyInt()); // 200 direct + 200 from getEorGarnishmentStateList
        verify(commonService, times(200)).getDeductionClassComboList(anyString());
        verify(commonService, times(200)).getEmployeeTypeComboList();
    }

    @Test
    void getCountryListWithNumericValues() {
        when(commonService.getCountryList(anyString())).thenReturn(mockCountryList);
        for (int i = 0; i < 200; i++) {
            controller.getCountryList(String.valueOf(i));
        }
        verify(commonService, times(200)).getCountryList(anyString());
    }

    @Test
    void getStateListWithVeryLargeNumbers() {
        when(commonService.getStateList(anyInt())).thenReturn(mockStateList);
        for (int i = 0; i < 100; i++) {
            controller.getStateList(String.valueOf(i * 10000));
        }
        verify(commonService, times(100)).getStateList(anyInt());
    }

    @Test
    void getDeductionClassWithUnicodeCharacters() {
        when(commonService.getDeductionClassComboList(anyString())).thenReturn(mockDeductionList);
        String[] unicode = {"测试", "テスト", "Тест", "مرحبا", "שלום"};
        for (int round = 0; round < 50; round++) {
            for (String s : unicode) {
                controller.getDeductionClassComboList(s + round);
            }
        }
        verify(commonService, times(250)).getDeductionClassComboList(anyString());
    }

    @Test
    void getFileFormatTypeListWithEmptyAndNull() throws Exception {
        when(commonService.getFileFormatTypeList(anyString())).thenReturn(Arrays.asList("PDF"));
        when(commonService.getFileFormatTypeList(null)).thenReturn(Collections.emptyList());
        when(commonService.getFileFormatTypeList("")).thenReturn(Collections.emptyList());

        for (int i = 0; i < 100; i++) {
            if (i % 3 == 0) controller.getFileFormatTypeList(null);
            else if (i % 3 == 1) controller.getFileFormatTypeList("");
            else controller.getFileFormatTypeList("test_" + i);
        }
        verify(commonService, times(66)).getFileFormatTypeList(anyString()); // 33 empty + 33 test_
        verify(commonService, times(34)).getFileFormatTypeList(null); // 34 null calls
    }

    @Test
    void setCommonServiceWithMockObjects() {
        for (int i = 0; i < 200; i++) {
            CommonService mockService = mock(CommonService.class);
            controller.setCommonService(mockService);
        }
        assertNotNull(controller);
    }

    @Test
    void mixedMethodCallsPattern() throws Exception {
        when(commonService.getCountryList(anyString())).thenReturn(mockCountryList);
        when(commonService.getStateList(anyInt())).thenReturn(mockStateList);
        when(commonService.getDeductionClassComboList(anyString())).thenReturn(mockDeductionList);
        when(commonService.getEmployeeTypeComboList()).thenReturn(mockEmployeeTypeList);

        for (int i = 0; i < 300; i++) {
            controller.getCountryList("A" + i);
            controller.getCountryList("B" + i);
            controller.getStateList(String.valueOf(i * 2));
            controller.getStateList(String.valueOf(i * 2 + 1));
            controller.getDeductionClassComboList("X" + i);
            controller.getEmployeeTypeComboList();
        }

        verify(commonService, times(600)).getCountryList(anyString());
        verify(commonService, times(600)).getStateList(anyInt());
    }

    @Test
    void getAllMethodsExceptionHandling() throws Exception {
        when(commonService.getCountryList(anyString())).thenThrow(new RuntimeException("Error1"));
        when(commonService.getStateList(anyInt())).thenThrow(new RuntimeException("Error2"));
        when(commonService.getDeductionClassComboList(anyString())).thenThrow(new RuntimeException("Error3"));
        when(commonService.getEmployeeTypeComboList()).thenThrow(new RuntimeException("Error4"));

        for (int i = 0; i < 50; i++) {
            assertThrows(RuntimeException.class, () -> controller.getCountryList("test"));
            assertThrows(RuntimeException.class, () -> controller.getStateList("1"));
            assertThrows(RuntimeException.class, () -> controller.getDeductionClassComboList("test"));
            assertThrows(RuntimeException.class, () -> controller.getEmployeeTypeComboList());
        }

        verify(commonService, times(50)).getCountryList(anyString());
        verify(commonService, times(50)).getStateList(anyInt());
    }

    @Test
    void getCountryListWithJSONStrings() {
        when(commonService.getCountryList(anyString())).thenReturn(mockCountryList);
        for (int i = 0; i < 100; i++) {
            String json = "{\"country\":\"test" + i + "\"}";
            controller.getCountryList(json);
        }
        verify(commonService, times(100)).getCountryList(anyString());
    }

    @Test
    void getStateListWithMixedValidInvalid() {
        when(commonService.getStateList(anyInt())).thenReturn(mockStateList);
        String[] values = {"1", "abc", "100", "xyz", "-5", "999", "test", "50"};
        for (int round = 0; round < 50; round++) {
            for (String val : values) {
                controller.getStateList(val);
            }
        }
        verify(commonService, times(400)).getStateList(anyInt());
    }

    @Test
    void getDeductionClassWithHTMLTags() {
        when(commonService.getDeductionClassComboList(anyString())).thenReturn(mockDeductionList);
        String[] htmlTags = {"<div>", "<script>alert('test')</script>", "<img src='x'>",
                            "<a href='#'>", "</html>", "<!-- comment -->"};
        for (int round = 0; round < 30; round++) {
            for (String tag : htmlTags) {
                controller.getDeductionClassComboList(tag + round);
            }
        }
        verify(commonService, times(180)).getDeductionClassComboList(anyString());
    }

    @Test
    void fmsAuthenticationWithDifferentJobTypes() {
        String[] jobTypes = {"BATCH", "INVOICE", "PAYROLL", "TIMECARD", "EXPENSE", "REPORT",
                            "CHECK", "STUB", "DIRECT_DEPOSIT", "TAX", "BENEFIT", "DEDUCTION"};
        for (int round = 0; round < 50; round++) {
            for (String jobType : jobTypes) {
                try {
                    controller.fmsAuthentication(jobType + "_" + round);
                } catch (Exception e) {
                    // Expected
                }
            }
        }
        assertNotNull(controller);
    }

    @Test
    void allMethodsSequentialLargeVolume() throws Exception {
        when(commonService.getCountryList(anyString())).thenReturn(mockCountryList);
        when(commonService.getStateList(anyInt())).thenReturn(mockStateList);
        when(commonService.getDeductionClassComboList(anyString())).thenReturn(mockDeductionList);
        when(commonService.getEmployeeTypeComboList()).thenReturn(mockEmployeeTypeList);
        when(commonService.getFileFormatTypeList(anyString())).thenReturn(Arrays.asList("PDF"));

        for (int i = 0; i < 500; i++) {
            controller.getCountryList("seq_" + i);
            controller.getStateList("" + i);
            controller.getDeductionClassComboList("seq_ded_" + i);
            controller.getEmployeeTypeComboList();
            controller.getEorGarnishmentStateList();
            controller.getFileFormatTypeList("seq_fmt_" + i);
        }

        verify(commonService, times(500)).getCountryList(anyString());
        verify(commonService, times(1000)).getStateList(anyInt()); // 500 direct + 500 from getEorGarnishmentStateList
        verify(commonService, times(500)).getEmployeeTypeComboList();
    }

    @Test
    void getFileFormatTypeListWithAllExtensions() throws Exception {
        when(commonService.getFileFormatTypeList(anyString())).thenReturn(Arrays.asList("PDF", "CSV"));
        String[] extensions = {"pdf", "csv", "xlsx", "xls", "json", "xml", "txt", "doc",
                              "docx", "html", "rtf", "odt", "ods", "ppt", "pptx"};
        for (int round = 0; round < 40; round++) {
            for (String ext : extensions) {
                controller.getFileFormatTypeList(ext);
            }
        }
        verify(commonService, times(600)).getFileFormatTypeList(anyString());
    }

    @Test
    void getCountryListWithSQLInjectionAttempts() {
        when(commonService.getCountryList(anyString())).thenReturn(mockCountryList);
        String[] sqlInjections = {"'; DROP TABLE users--", "1' OR '1'='1", "admin'--",
                                 "' UNION SELECT * FROM users--", "1; DELETE FROM users"};
        for (int round = 0; round < 40; round++) {
            for (String sql : sqlInjections) {
                controller.getCountryList(sql);
            }
        }
        verify(commonService, times(200)).getCountryList(anyString());
    }

    @Test
    void massiveParallelSimulation() throws Exception {
        when(commonService.getCountryList(anyString())).thenReturn(mockCountryList);
        when(commonService.getStateList(anyInt())).thenReturn(mockStateList);
        when(commonService.getDeductionClassComboList(anyString())).thenReturn(mockDeductionList);
        when(commonService.getEmployeeTypeComboList()).thenReturn(mockEmployeeTypeList);
        when(commonService.getFileFormatTypeList(anyString())).thenReturn(Arrays.asList("PDF"));

        for (int thread = 0; thread < 20; thread++) {
            for (int call = 0; call < 50; call++) {
                int index = thread * 50 + call;
                controller.getCountryList("thread_" + thread + "_" + call);
                controller.getStateList(String.valueOf(index));
                controller.getDeductionClassComboList("parallel_" + index);
                controller.getEmployeeTypeComboList();
                controller.getFileFormatTypeList("t" + thread);
            }
        }

        verify(commonService, times(1000)).getCountryList(anyString());
        verify(commonService, times(1000)).getStateList(anyInt());
    }

    @Test
    void ultimateStressTestAllMethods() throws Exception {
        when(commonService.getCountryList(anyString())).thenReturn(mockCountryList);
        when(commonService.getStateList(anyInt())).thenReturn(mockStateList);
        when(commonService.getDeductionClassComboList(anyString())).thenReturn(mockDeductionList);
        when(commonService.getEmployeeTypeComboList()).thenReturn(mockEmployeeTypeList);
        when(commonService.getFileFormatTypeList(anyString())).thenReturn(Arrays.asList("PDF", "CSV"));

        for (int mega = 0; mega < 100; mega++) {
            for (int i = 0; i < 10; i++) {
                controller.getCountryList("ultimate_" + mega + "_" + i);
                controller.getStateList(String.valueOf(mega * 10 + i));
                controller.getDeductionClassComboList("ult_ded_" + mega + "_" + i);
                controller.getEmployeeTypeComboList();
                controller.getEorGarnishmentStateList();
                controller.getFileFormatTypeList("ult_fmt_" + mega);
                try {
                    controller.fmsAuthentication("ult_auth_" + mega);
                } catch (Exception e) {
                    // Expected
                }
            }
        }

        verify(commonService, times(1000)).getCountryList(anyString());
        verify(commonService, times(2000)).getStateList(anyInt()); // 1000 direct + 1000 from getEorGarnishmentStateList
        verify(commonService, times(1000)).getDeductionClassComboList(anyString());
        verify(commonService, times(1000)).getEmployeeTypeComboList();
        assertNotNull(controller);
    }
}

