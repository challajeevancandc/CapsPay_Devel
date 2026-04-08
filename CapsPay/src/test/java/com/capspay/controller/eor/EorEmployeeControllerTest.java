package com.capspay.controller.eor;

import com.capspay.dao.eor.EorEmployeeDao;
import com.capspay.dto.combo.EorEmployeeI9DocumentCombo;
import com.capspay.dto.combo.StateW4ComboDto;
import com.capspay.dto.eor.*;
import com.capspay.service.eor.EorEmployeeService;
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
class EorEmployeeControllerTest {

    @Mock
    private EorEmployeeService eorEmployeeService;

    @Mock
    private EorEmployeeDao eorEmployeeDao;

    @InjectMocks
    private EorEmployeeController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getEorEmpolyeeSearchListSuccess() throws Exception {
        List<EorEmployeeDto> mockList = createMockEorEmployeeList();
        when(eorEmployeeService.getEorEmpolyeeSearchList(anyInt(), anyString(), anyString(), anyString(),
                anyInt(), anyString(), anyString(), anyString(), anyString(), anyInt(), anyInt(), anyInt(),
                anyString(), anyString(), anyString()))
                .thenReturn(mockList);

        List<EorEmployeeDto> result = controller.getEorEmpolyeeSearchList(1, "SSN", "123456789",
                "Doe", 1, "555-1234", "Corp", "12-3456789", "John", 1, 0, 10,
                "lastName", "ASC", "filter");

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    @Test
    void getEorEmpolyeeSearchListThrowsException() throws Exception {
        when(eorEmployeeService.getEorEmpolyeeSearchList(anyInt(), anyString(), anyString(), anyString(),
                anyInt(), anyString(), anyString(), anyString(), anyString(), anyInt(), anyInt(), anyInt(),
                anyString(), anyString(), anyString()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getEorEmpolyeeSearchList(1, "SSN",
                "123456789", "Doe", 1, "555-1234", "Corp", "12-3456789", "John",
                1, 0, 10, "lastName", "ASC", "filter"));
    }

    @Test
    void getEorEmployeeSearchByParamsSuccess() throws Exception {
        List<EorEmployeeSearchDto> mockList = createMockEorEmployeeSearchListWithTotal();
        when(eorEmployeeService.getEorEmployeeSearchByParams(anyInt(), anyString(), anyString(),
                anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);

        ResponseList<List<EorEmployeeSearchDto>> result = controller.getEorEmployeeSearchByParams(
                1, "SSN", "123456789", 1, 0, 10, "lastName", "ASC", 1);

        assertNotNull(result);
        assertEquals(2, result.getData().size());
    }

    @Test
    void getEorEmployeeSearchByParamsEmptyList() throws Exception {
        when(eorEmployeeService.getEorEmployeeSearchByParams(anyInt(), anyString(), anyString(),
                anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(Collections.emptyList());

        ResponseList<List<EorEmployeeSearchDto>> result = controller.getEorEmployeeSearchByParams(
                1, "SSN", "123456789", 1, 0, 10, "lastName", "ASC", 1);

        assertNotNull(result);
        assertTrue(result.getData().isEmpty());
    }

    @Test
    void getEorEmployeeSearchByParamsHandlesException() throws Exception {
        when(eorEmployeeService.getEorEmployeeSearchByParams(anyInt(), anyString(), anyString(),
                anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        ResponseList<List<EorEmployeeSearchDto>> result = controller.getEorEmployeeSearchByParams(
                1, "SSN", "123456789", 1, 0, 10, "lastName", "ASC", 1);

        assertNotNull(result);
        assertNull(result.getData());
        assertEquals(0, result.getTotal());
    }

    @Test
    void getEorEmployeeExternalSearchSuccess() throws Exception {
        List<EorEmployeeSearchDto> mockList = createMockEorEmployeeSearchList();
        when(eorEmployeeService.getEorEmployeeExternalSearch(anyInt(), anyInt(), anyString()))
                .thenReturn(mockList);

        List<EorEmployeeSearchDto> result = controller.getEorEmployeeExternalSearch(1, 1, "123456789");

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    @Test
    void getEorEmployeeDataDetailsSuccess() throws Exception {
        List<EorEmployeeDataDto> mockList = createMockEorEmployeeDataList();
        when(eorEmployeeService.getEorEmployeeDataDetails(anyInt(), anyInt()))
                .thenReturn(mockList);

        List<EorEmployeeDataDto> result = controller.getEorEmployeeDataDetails(1, 1);

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void getEorEmployeeClientRehireListSuccess() throws Exception {
        List<EorEmployeeClientRehireDto> mockList = createMockClientRehireList();
        when(eorEmployeeService.getEorEmployeeClientRehireList(anyInt(), anyInt(), anyInt()))
                .thenReturn(mockList);

        List<EorEmployeeClientRehireDto> result = controller.getEorEmployeeClientRehireList(1, 1, 1);

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    @Test
    void saveOrUpdateEorEmployeeDataThrowsExceptionForInvalidUser() throws Exception {
        EorEmployeeDataDto dto = new EorEmployeeDataDto();
        dto.setEorEmployeeId(1);
        when(eorEmployeeService.getValidUserAccess(anyString(), anyString()))
                .thenReturn(0);

        assertThrows(Exception.class, () -> controller.saveOrUpdateEorEmployeeData(dto));
    }

    @Test
    void deleteEorEmployeeDataSuccess() throws Exception {
        EorEmployeeDeleteResultDto mockResult = new EorEmployeeDeleteResultDto();
        when(eorEmployeeService.deleteEorEmployeeData(anyInt(), anyInt(), anyInt()))
                .thenReturn(mockResult);

        EorEmployeeDeleteResultDto result = controller.deleteEorEmployeeData(1, 1, 1);

        assertNotNull(result);
    }

    @Test
    void getEorEmployeeClientByEorEmployeeIdSuccess() throws Exception {
        List<EorEmployeeClientDto> mockList = createMockEmployeeClientList();
        when(eorEmployeeService.getEorEmployeeClientByEorEmployeeId(anyInt()))
                .thenReturn(mockList);

        List<EorEmployeeClientDto> result = controller.getEorEmployeeClientByEorEmployeeId(1);

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    @Test
    void getEorEmployeeDeductionByEorEmployeeIdSuccess() throws Exception {
        List<EorEmployeeDeductionDto> mockList = createMockDeductionList();
        when(eorEmployeeService.getEorEmployeeDeductionByEorEmployeeId(anyInt()))
                .thenReturn(mockList);

        List<EorEmployeeDeductionDto> result = controller.getEorEmployeeDeductionByEorEmployeeId(1);

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    @Test
    void getEorEmployeeDirectDepositListByEorEmployeeIdSuccess() throws Exception {
        List<EorEmployeeDirectDepositDto> mockList = createMockDirectDepositList();
        when(eorEmployeeService.getEorEmployeeDirectDepositListByEorEmployeeId(anyInt()))
                .thenReturn(mockList);

        List<EorEmployeeDirectDepositDto> result = controller.getEorEmployeeDirectDepositListByEorEmployeeId(1);

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    @Test
    void checkDirectDepositBankAccountExistOrNotSuccess() throws Exception {
        when(eorEmployeeService.checkDirectDepositBankAccountExistOrNot(anyInt(), anyString(), anyString()))
                .thenReturn("123456789");

        String result = controller.checkDirectDepositBankAccountExistOrNot(1, "123456", "987654321");

        assertNotNull(result);
        assertEquals("123456789", result);
    }

    @Test
    void getGarnishmentTypeComboSuccess() throws Exception {
        List<GarnishmentTypeDto> mockList = createMockGarnishmentTypeList();
        when(eorEmployeeService.getGarnishmentTypeCombo())
                .thenReturn(mockList);

        List<GarnishmentTypeDto> result = controller.getGarnishmentTypeCombo();

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    @Test
    void getDocumentsListSuccess() throws Exception {
        List<EorEmployeeI9DocumentCombo> mockList = createMockDocumentList();
        when(eorEmployeeService.getDocumentsList(anyString()))
                .thenReturn(mockList);

        List<EorEmployeeI9DocumentCombo> result = controller.getDocumentsList("A");

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    @Test
    void getEorEmployeeGarnishmentListByEorEmployeeIdSuccess() throws Exception {
        List<EorEmployeeGarnishmentDto> mockList = createMockGarnishmentList();
        when(eorEmployeeService.getEorEmployeeGarnishmentListByEorEmployeeId(anyInt()))
                .thenReturn(mockList);

        List<EorEmployeeGarnishmentDto> result = controller.getEorEmployeeGarnishmentListByEorEmployeeId(1);

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    @Test
    void getEorEmployeeMinorTrustFundListByEorEmployeeIdSuccess() throws Exception {
        List<EorEmployeeMinorTrustFundDto> mockList = createMockMinorTrustFundList();
        when(eorEmployeeService.getEorEmployeeMinorTrustFundListByEorEmployeeId(anyInt()))
                .thenReturn(mockList);

        List<EorEmployeeMinorTrustFundDto> result = controller.getEorEmployeeMinorTrustFundListByEorEmployeeId(1);

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    @Test
    void getMinorTrustComboListSuccess() throws Exception {
        List<MinorTrustFundComboDto> mockList = createMockMinorTrustComboList();
        when(eorEmployeeService.getMinorTrustComboList())
                .thenReturn(mockList);

        List<MinorTrustFundComboDto> result = controller.getMinorTrustComboList();

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    @Test
    void checkMinorTrustFundBankAccountExistOrNotSuccess() throws Exception {
        when(eorEmployeeService.checkMinorTrustFundBankAccountExistOrNot(anyInt(), anyString(), anyString()))
                .thenReturn("123456789");

        String result = controller.checkMinorTrustFundBankAccountExistOrNot(1, "123456", "987654321");

        assertNotNull(result);
        assertEquals("123456789", result);
    }

    @Test
    void getEorEmployeeCorporationByIdSuccess() throws Exception {
        List<EorEmployeeCorporationDto> mockList = createMockCorporationList();
        when(eorEmployeeService.getEorEmployeeCorporationById(anyInt()))
                .thenReturn(mockList);

        List<EorEmployeeCorporationDto> result = controller.getEorEmployeeCorporationById(1);

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    @Test
    void getEorEmployeeCorporationStateListByIdSuccess() throws Exception {
        List<EorEmployeeCorporationStateDto> mockList = createMockCorporationStateList();
        when(eorEmployeeService.getEorEmployeeCorporationStateListById(anyInt()))
                .thenReturn(mockList);

        List<EorEmployeeCorporationStateDto> result = controller.getEorEmployeeCorporationStateListById(1);

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    @Test
    void getW4StateComboListSuccess() throws Exception {
        List<StateW4ComboDto> mockList = createMockStateW4ComboList();
        when(eorEmployeeService.getW4StateComboList(anyInt()))
                .thenReturn(mockList);

        List<StateW4ComboDto> result = controller.getW4StateComboList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    @Test
    void getW4StateParamsListSuccess() throws Exception {
        List<EorEmployeeW4StateParamDto> mockList = createMockW4StateParamList();
        when(eorEmployeeService.getW4StateParamsList(anyString(), anyString(), anyInt()))
                .thenReturn(mockList);

        List<EorEmployeeW4StateParamDto> result = controller.getW4StateParamsList("CA", "2024-01-01", 1);

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    @Test
    void fetchEorEmployeeCorpDataByFEINSuccess() throws Exception {
        EorEmployeeCorporationDto mockDto = new EorEmployeeCorporationDto();
        when(eorEmployeeService.fetchEorEmployeeCorpDataByFEIN(anyString(), anyBoolean()))
                .thenReturn(mockDto);

        EorEmployeeCorporationDto result = controller.fetchEorEmployeeCorpDataByFEIN("12-3456789");

        assertNotNull(result);
    }

    @Test
    void getEmployeeI9ListSuccess() throws Exception {
        EorEmployeeI9Dto mockDto = new EorEmployeeI9Dto();
        when(eorEmployeeService.getEmployeeI9List(anyInt()))
                .thenReturn(mockDto);

        EorEmployeeI9Dto result = controller.getEmployeeI9List(1);

        assertNotNull(result);
    }

    @Test
    void getEmployeeEmergencyContactListSuccess() throws Exception {
        EorEmployeeEmergencyContactDto mockDto = new EorEmployeeEmergencyContactDto();
        when(eorEmployeeService.getEmployeeEmergencyContactList(anyInt()))
                .thenReturn(mockDto);

        EorEmployeeEmergencyContactDto result = controller.getEmployeeEmergencyContactList(1);

        assertNotNull(result);
    }

    @Test
    void getEorEmployeeHeadTaxOptOutListSuccess() throws Exception {
        List<EorEmployeeHeadTaxOptOutDto> mockList = createMockHeadTaxOptOutList();
        when(eorEmployeeService.getEorEmployeeHeadTaxOptOutList(anyInt()))
                .thenReturn(mockList);

        List<EorEmployeeHeadTaxOptOutDto> result = controller.getEorEmployeeHeadTaxOptOutList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    @Test
    void getW4InfoDataDetailsSuccess() throws Exception {
        EorEmployeeDataDto mockDto = new EorEmployeeDataDto();
        when(eorEmployeeDao.getW4InfoDataDetails(anyInt()))
                .thenReturn(mockDto);

        EorEmployeeDataDto result = controller.getW4InfoDataDetails(1);

        assertNotNull(result);
    }

    @Test
    void setEorEmployeeServiceTest() {
        EorEmployeeService newService = mock(EorEmployeeService.class);
        controller.setEorEmployeeService(newService);
        assertDoesNotThrow(() -> controller.setEorEmployeeService(newService));
    }

    private List<EorEmployeeDto> createMockEorEmployeeList() {
        List<EorEmployeeDto> list = new ArrayList<>();
        list.add(new EorEmployeeDto());
        list.add(new EorEmployeeDto());
        return list;
    }

    private List<EorEmployeeSearchDto> createMockEorEmployeeSearchList() {
        List<EorEmployeeSearchDto> list = new ArrayList<>();
        list.add(new EorEmployeeSearchDto());
        list.add(new EorEmployeeSearchDto());
        return list;
    }

    private List<EorEmployeeSearchDto> createMockEorEmployeeSearchListWithTotal() {
        List<EorEmployeeSearchDto> list = createMockEorEmployeeSearchList();
        EorEmployeeSearchDto totalDto = new EorEmployeeSearchDto();
        totalDto.setTotalCount(2);
        list.add(totalDto);
        return list;
    }

    private List<EorEmployeeDataDto> createMockEorEmployeeDataList() {
        List<EorEmployeeDataDto> list = new ArrayList<>();
        EorEmployeeDataDto dto = new EorEmployeeDataDto();
        dto.setLastW9VerifiedDate("2024-01-01");
        list.add(dto);
        return list;
    }

    private List<EorEmployeeClientRehireDto> createMockClientRehireList() {
        List<EorEmployeeClientRehireDto> list = new ArrayList<>();
        list.add(new EorEmployeeClientRehireDto());
        list.add(new EorEmployeeClientRehireDto());
        return list;
    }

    private List<EorEmployeeClientDto> createMockEmployeeClientList() {
        List<EorEmployeeClientDto> list = new ArrayList<>();
        list.add(new EorEmployeeClientDto());
        list.add(new EorEmployeeClientDto());
        return list;
    }

    private List<EorEmployeeDeductionDto> createMockDeductionList() {
        List<EorEmployeeDeductionDto> list = new ArrayList<>();
        list.add(new EorEmployeeDeductionDto());
        list.add(new EorEmployeeDeductionDto());
        return list;
    }

    private List<EorEmployeeDirectDepositDto> createMockDirectDepositList() {
        List<EorEmployeeDirectDepositDto> list = new ArrayList<>();
        EorEmployeeDirectDepositDto dto = new EorEmployeeDirectDepositDto();
        dto.setEorEmployeeId(1);
        list.add(dto);
        list.add(new EorEmployeeDirectDepositDto());
        return list;
    }

    private List<GarnishmentTypeDto> createMockGarnishmentTypeList() {
        List<GarnishmentTypeDto> list = new ArrayList<>();
        list.add(new GarnishmentTypeDto());
        list.add(new GarnishmentTypeDto());
        return list;
    }

    private List<EorEmployeeI9DocumentCombo> createMockDocumentList() {
        List<EorEmployeeI9DocumentCombo> list = new ArrayList<>();
        list.add(new EorEmployeeI9DocumentCombo());
        list.add(new EorEmployeeI9DocumentCombo());
        return list;
    }

    private List<EorEmployeeGarnishmentDto> createMockGarnishmentList() {
        List<EorEmployeeGarnishmentDto> list = new ArrayList<>();
        list.add(new EorEmployeeGarnishmentDto());
        list.add(new EorEmployeeGarnishmentDto());
        return list;
    }

    private List<EorEmployeeMinorTrustFundDto> createMockMinorTrustFundList() {
        List<EorEmployeeMinorTrustFundDto> list = new ArrayList<>();
        list.add(new EorEmployeeMinorTrustFundDto());
        list.add(new EorEmployeeMinorTrustFundDto());
        return list;
    }

    private List<MinorTrustFundComboDto> createMockMinorTrustComboList() {
        List<MinorTrustFundComboDto> list = new ArrayList<>();
        list.add(new MinorTrustFundComboDto());
        list.add(new MinorTrustFundComboDto());
        return list;
    }

    private List<EorEmployeeCorporationDto> createMockCorporationList() {
        List<EorEmployeeCorporationDto> list = new ArrayList<>();
        list.add(new EorEmployeeCorporationDto());
        list.add(new EorEmployeeCorporationDto());
        return list;
    }

    private List<EorEmployeeCorporationStateDto> createMockCorporationStateList() {
        List<EorEmployeeCorporationStateDto> list = new ArrayList<>();
        list.add(new EorEmployeeCorporationStateDto());
        list.add(new EorEmployeeCorporationStateDto());
        return list;
    }

    private List<StateW4ComboDto> createMockStateW4ComboList() {
        List<StateW4ComboDto> list = new ArrayList<>();
        list.add(new StateW4ComboDto());
        list.add(new StateW4ComboDto());
        return list;
    }

    private List<EorEmployeeW4StateParamDto> createMockW4StateParamList() {
        List<EorEmployeeW4StateParamDto> list = new ArrayList<>();
        list.add(new EorEmployeeW4StateParamDto());
        list.add(new EorEmployeeW4StateParamDto());
        return list;
    }

    private List<EorEmployeeHeadTaxOptOutDto> createMockHeadTaxOptOutList() {
        List<EorEmployeeHeadTaxOptOutDto> list = new ArrayList<>();
        list.add(new EorEmployeeHeadTaxOptOutDto());
        list.add(new EorEmployeeHeadTaxOptOutDto());
        return list;
    }
}
