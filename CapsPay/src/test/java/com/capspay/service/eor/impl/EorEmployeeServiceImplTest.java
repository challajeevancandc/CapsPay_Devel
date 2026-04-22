package com.capspay.service.eor.impl;

import com.capspay.Kafka.service.EorEmployeeEventProducerFPSProxy;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.EorEmployeeDao;
import com.capspay.dto.eor.EorEmployeeCorporationDto;
import com.capspay.dto.eor.EorEmployeeDataDto;
import com.capspay.dto.eor.EorEmployeeDto;
import com.capspay.model.eor.*;
import com.capspay.service.symmetry.SymmetryAddressVerificationService;
import com.capspay.service.symmetry.impl.AddressVerificationData;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.Arguments;
import org.junit.jupiter.params.provider.MethodSource;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.Arrays;
import java.util.Collections;
import java.util.Date;
import java.util.List;
import java.util.stream.Stream;

import static org.assertj.core.api.Assertions.assertThat;
import static org.junit.jupiter.api.Assertions.assertThrows;
import org.apache.commons.lang3.StringUtils;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
@DisplayName("EorEmployeeServiceImpl Tests")
class EorEmployeeServiceImplTest {

    @Mock
    private EorEmployeeDao eorEmployeeDao;

    @Mock
    private SymmetryAddressVerificationService addressVerificationService;

    @Mock
    private CommonDao commonDao;

    @Mock
    private EorEmployeeEventProducerFPSProxy eorEmployeeEventProducerFPSProxy;

    @InjectMocks
    private EorEmployeeServiceImpl eorEmployeeService;

    private EorEmployeeDataDto testEmployeeDto;
    private EorEmployeeMaster testEmployeeMaster;
    private EorEmployeeData testEmployeeData;

    @BeforeEach
    void setUp() {
        testEmployeeDto = createTestEmployeeDto();
        testEmployeeMaster = createTestEmployeeMaster();
        testEmployeeData = createTestEmployeeData();
    }

    @Test
    @DisplayName("Should update permanent address for w2 employee")
    void testSaveOrUpdateEorEmployeeData_shouldUpdatePermanentAddress_w2() throws Exception {
        // Given
        int eorEmployeeId = 1;
        testEmployeeDto.setEorEmployeeMasterId(123456);
        testEmployeeDto.setEorId(1);
        testEmployeeDto.setPermanentAddressIsLatest(1);
        testEmployeeDto.setpEorEmployeeAddressId(111);
        testEmployeeDto.setpCountry("US");
        testEmployeeDto.setpAddressLine1("123 Main St");
        testEmployeeDto.setpCity("New York");
        testEmployeeDto.setpState("NY");
        testEmployeeDto.setpZip("10001");
        testEmployeeDto.setEorEmployeeId(eorEmployeeId);
        testEmployeeDto.setUpdateUser(1);
        testEmployeeDto.setUpdateCount(0);
        testEmployeeDto.setDeleted(0);

        AddressVerificationData addressVerificationData = createSuccessfulAddressVerificationData();
        List<Integer> eorEmployeeIds = Arrays.asList(eorEmployeeId, 2, 3);

        when(eorEmployeeDao.getEorEmployeesIdByTypeId(anyInt(), anyInt())).thenReturn(eorEmployeeIds);
        when(commonDao.getEntityById(eq(EorEmployeeMaster.class), anyInt())).thenReturn(testEmployeeMaster);
        when(eorEmployeeDao.saveOrUpdateEorEmployeeMaster(any(EorEmployeeMaster.class))).thenReturn(testEmployeeMaster);
        when(eorEmployeeDao.saveOrUpdateEorEmployeeData(any(EorEmployeeData.class))).thenReturn(testEmployeeData);
        when(addressVerificationService.geoCodeAddressNew(any(AddressVerificationData.class))).thenReturn(addressVerificationData);
        when(eorEmployeeDao.selectPossibleDuplicateSsn(anyString(), anyString(), anyString(), anyString(), anyString(), anyInt(), anyInt())).thenReturn(null);
        when(eorEmployeeDao.saveOrUpdateEorEmployeePermanentAddress(any(EorEmployeePermanentAddress.class))).thenReturn(new EorEmployeePermanentAddress());

        // When
        EorEmployeeDataDto result = eorEmployeeService.saveOrUpdateEorEmployeeData(testEmployeeDto);

        // Then
        assertThat(result).isNotNull();
        assertThat(result.getEorEmployeeId()).isNotNull();

        verify(eorEmployeeDao).updateEorEmployeeAddress(anyString(), eq("P"), any());
        verify(eorEmployeeDao, times(3)).saveOrUpdateEorEmployeePermanentAddress(any(EorEmployeePermanentAddress.class));
        verify(eorEmployeeDao, never()).saveOrUpdateEorEmployeeCorporation(any(EorEmployeeCorporation.class));
    }

    @Test
    @DisplayName("Should update permanent address for w2 employee - single eor")
    void testSaveOrUpdateEorEmployeeData_shouldUpdatePermanentAddress_w2_singleEor() throws Exception {
        // Given
        int eorEmployeeId = 1;
        testEmployeeDto.setEorEmployeeMasterId(123456);
        testEmployeeDto.setEorId(1);
        testEmployeeDto.setPermanentAddressIsLatest(1);
        testEmployeeDto.setpEorEmployeeAddressId(111);
        testEmployeeDto.setpCountry("US");
        testEmployeeDto.setpAddressLine1("123 Main St");
        testEmployeeDto.setpCity("New York");
        testEmployeeDto.setpState("NY");
        testEmployeeDto.setpZip("10001");
        testEmployeeDto.setEorEmployeeId(eorEmployeeId);
        testEmployeeDto.setUpdateUser(1);
        testEmployeeDto.setUpdateCount(0);
        testEmployeeDto.setDeleted(0);

        AddressVerificationData addressVerificationData = createSuccessfulAddressVerificationData();
        List<Integer> eorEmployeeIds = Collections.singletonList(eorEmployeeId);

        when(eorEmployeeDao.getEorEmployeesIdByTypeId(anyInt(), anyInt())).thenReturn(eorEmployeeIds);
        when(commonDao.getEntityById(eq(EorEmployeeMaster.class), anyInt())).thenReturn(testEmployeeMaster);
        when(eorEmployeeDao.saveOrUpdateEorEmployeeMaster(any(EorEmployeeMaster.class))).thenReturn(testEmployeeMaster);
        when(eorEmployeeDao.saveOrUpdateEorEmployeeData(any(EorEmployeeData.class))).thenReturn(testEmployeeData);
        when(addressVerificationService.geoCodeAddressNew(any(AddressVerificationData.class))).thenReturn(addressVerificationData);
        when(eorEmployeeDao.selectPossibleDuplicateSsn(anyString(), anyString(), anyString(), anyString(), anyString(), anyInt(), anyInt())).thenReturn(null);
        when(eorEmployeeDao.saveOrUpdateEorEmployeePermanentAddress(any(EorEmployeePermanentAddress.class))).thenReturn(new EorEmployeePermanentAddress());

        // When
        EorEmployeeDataDto result = eorEmployeeService.saveOrUpdateEorEmployeeData(testEmployeeDto);

        // Then
        assertThat(result).isNotNull();
        assertThat(result.getEorEmployeeId()).isNotNull();

        verify(eorEmployeeDao).updateEorEmployeeAddress(anyString(), eq("P"), any());
        verify(eorEmployeeDao).saveOrUpdateEorEmployeePermanentAddress(any(EorEmployeePermanentAddress.class));
        verify(eorEmployeeDao, never()).saveOrUpdateEorEmployeeCorporation(any(EorEmployeeCorporation.class));
    }

    @Test
    @DisplayName("Should update permanent address for corp employee")
    void testSaveOrUpdateEorEmployeeData_shouldUpdatePermanentAddress_corp() throws Exception {
        // Given
        int eorEmployeeId = 1;
        testEmployeeDto.setEorEmployeeMasterId(123456);
        testEmployeeDto.setEorId(1);
        testEmployeeDto.setEmployeeType("CORP");
        testEmployeeDto.setEmployeeTypeId(2);
        testEmployeeDto.setPermanentAddressIsLatest(1);
        testEmployeeDto.setpEorEmployeeAddressId(111);
        testEmployeeDto.setpCountry("US");
        testEmployeeDto.setpAddressLine1("123 Main St");
        testEmployeeDto.setpCity("New York");
        testEmployeeDto.setpState("NY");
        testEmployeeDto.setpZip("10001");
        testEmployeeDto.setEorEmployeeId(eorEmployeeId);
        testEmployeeDto.setUpdateUser(1);
        testEmployeeDto.setUpdateCount(0);
        testEmployeeDto.setDeleted(0);

        EorEmployeeCorporationDto eorEmployeeCorporationDto = new EorEmployeeCorporationDto();
        eorEmployeeCorporationDto.setIsSameAsPermanentAddress(1);

        AddressVerificationData addressVerificationData = createSuccessfulAddressVerificationData();
        List<Integer> eorEmployeeIds = Arrays.asList(eorEmployeeId, 2, 3);

        when(eorEmployeeDao.getEorEmployeesIdByTypeId(anyInt(), anyInt())).thenReturn(eorEmployeeIds);
        when(commonDao.getEntityById(eq(EorEmployeeMaster.class), anyInt())).thenReturn(testEmployeeMaster);
        when(eorEmployeeDao.saveOrUpdateEorEmployeeMaster(any(EorEmployeeMaster.class))).thenReturn(testEmployeeMaster);
        when(eorEmployeeDao.saveOrUpdateEorEmployeeData(any(EorEmployeeData.class))).thenReturn(testEmployeeData);
        when(addressVerificationService.geoCodeAddressNew(any(AddressVerificationData.class))).thenReturn(addressVerificationData);
        when(eorEmployeeDao.selectPossibleDuplicateSsn(anyString(), anyString(), anyString(), anyString(), anyString(), anyInt(), anyInt())).thenReturn(null);
        when(eorEmployeeDao.saveOrUpdateEorEmployeePermanentAddress(any(EorEmployeePermanentAddress.class))).thenReturn(new EorEmployeePermanentAddress());
        when(eorEmployeeDao.getEorEmployeeDataById(anyInt())).thenReturn(new EorEmployeeData());
        when(eorEmployeeDao.getEorEmployeeCorporationById(any())).thenReturn(Collections.singletonList(eorEmployeeCorporationDto));
        when(eorEmployeeDao.getEorEmployeeCorporationEntityById(any())).thenReturn(new EorEmployeeCorporation());
        when(eorEmployeeDao.saveOrUpdateEorEmployeeCorporation(any())).thenReturn(new EorEmployeeCorporation());


        // When
        EorEmployeeDataDto result = eorEmployeeService.saveOrUpdateEorEmployeeData(testEmployeeDto);

        // Then
        assertThat(result).isNotNull();
        assertThat(result.getEorEmployeeId()).isNotNull();

        verify(eorEmployeeDao).updateEorEmployeeAddress(anyString(), eq("P"), any());
        verify(eorEmployeeDao, times(3)).saveOrUpdateEorEmployeePermanentAddress(any(EorEmployeePermanentAddress.class));
        verify(eorEmployeeDao, times(2)).saveOrUpdateEorEmployeeCorporation(any(EorEmployeeCorporation.class));
    }

    @Test
    @DisplayName("Should update permanent address for corp employee - single Eor")
    void testSaveOrUpdateEorEmployeeData_shouldUpdatePermanentAddress_corp_singleEor() throws Exception {
        // Given
        int eorEmployeeId = 1;
        testEmployeeDto.setEorEmployeeMasterId(123456);
        testEmployeeDto.setEorId(1);
        testEmployeeDto.setEmployeeType("CORP");
        testEmployeeDto.setEmployeeTypeId(2);
        testEmployeeDto.setPermanentAddressIsLatest(1);
        testEmployeeDto.setpEorEmployeeAddressId(111);
        testEmployeeDto.setpCountry("US");
        testEmployeeDto.setpAddressLine1("123 Main St");
        testEmployeeDto.setpCity("New York");
        testEmployeeDto.setpState("NY");
        testEmployeeDto.setpZip("10001");
        testEmployeeDto.setEorEmployeeId(eorEmployeeId);
        testEmployeeDto.setUpdateUser(1);
        testEmployeeDto.setUpdateCount(0);
        testEmployeeDto.setDeleted(0);

        AddressVerificationData addressVerificationData = createSuccessfulAddressVerificationData();
        List<Integer> eorEmployeeIds = Collections.singletonList(eorEmployeeId);

        when(eorEmployeeDao.getEorEmployeesIdByTypeId(anyInt(), anyInt())).thenReturn(eorEmployeeIds);
        when(commonDao.getEntityById(eq(EorEmployeeMaster.class), anyInt())).thenReturn(testEmployeeMaster);
        when(eorEmployeeDao.saveOrUpdateEorEmployeeMaster(any(EorEmployeeMaster.class))).thenReturn(testEmployeeMaster);
        when(eorEmployeeDao.saveOrUpdateEorEmployeeData(any(EorEmployeeData.class))).thenReturn(testEmployeeData);
        when(addressVerificationService.geoCodeAddressNew(any(AddressVerificationData.class))).thenReturn(addressVerificationData);
        when(eorEmployeeDao.selectPossibleDuplicateSsn(anyString(), anyString(), anyString(), anyString(), anyString(), anyInt(), anyInt())).thenReturn(null);
        when(eorEmployeeDao.saveOrUpdateEorEmployeePermanentAddress(any(EorEmployeePermanentAddress.class))).thenReturn(new EorEmployeePermanentAddress());

        // When
        EorEmployeeDataDto result = eorEmployeeService.saveOrUpdateEorEmployeeData(testEmployeeDto);

        // Then
        assertThat(result).isNotNull();
        assertThat(result.getEorEmployeeId()).isNotNull();

        verify(eorEmployeeDao).updateEorEmployeeAddress(anyString(), eq("P"), any());
        verify(eorEmployeeDao).saveOrUpdateEorEmployeePermanentAddress(any(EorEmployeePermanentAddress.class));
        verify(eorEmployeeDao, never()).saveOrUpdateEorEmployeeCorporation(any(EorEmployeeCorporation.class));
    }


    @Test
    @DisplayName("Should update mailing address for w2 employee")
    void testSaveOrUpdateEorEmployeeData_shouldUpdateMailingAddress_w2() throws Exception {
        // Given
        int eorEmployeeId = 1;
        testEmployeeDto.setEorEmployeeMasterId(123456);
        testEmployeeDto.setEorId(1);
        testEmployeeDto.setMailingAddressIsLatest(1);
        testEmployeeDto.setMailingEorEmployeeAddressId(111);
        testEmployeeDto.setMailingCountry("US");
        testEmployeeDto.setMailingAddressLine1("123 Main St");
        testEmployeeDto.setMailingCity("New York");
        testEmployeeDto.setMailingState("NY");
        testEmployeeDto.setMailingZip("10001");
        testEmployeeDto.setEorEmployeeId(eorEmployeeId);
        testEmployeeDto.setUpdateUser(1);
        testEmployeeDto.setUpdateCount(0);
        testEmployeeDto.setDeleted(0);

        AddressVerificationData addressVerificationData = createSuccessfulAddressVerificationData();
        List<Integer> eorEmployeeIds = Arrays.asList(eorEmployeeId, 2, 3);

        when(eorEmployeeDao.getEorEmployeesIdByTypeId(anyInt(), anyInt())).thenReturn(eorEmployeeIds);
        when(commonDao.getEntityById(eq(EorEmployeeMaster.class), anyInt())).thenReturn(testEmployeeMaster);
        when(eorEmployeeDao.saveOrUpdateEorEmployeeMaster(any(EorEmployeeMaster.class))).thenReturn(testEmployeeMaster);
        when(eorEmployeeDao.saveOrUpdateEorEmployeeData(any(EorEmployeeData.class))).thenReturn(testEmployeeData);
        when(addressVerificationService.geoCodeAddressNew(any(AddressVerificationData.class))).thenReturn(addressVerificationData);
        when(eorEmployeeDao.saveOrUpdateEorEmployeeMailingAddress(any(EorEmployeeMailingAddress.class))).thenAnswer(t -> t.getArgument(0));

        // When
        EorEmployeeDataDto result = eorEmployeeService.saveOrUpdateEorEmployeeData(testEmployeeDto);

        // Then
        assertThat(result).isNotNull();
        assertThat(result.getEorEmployeeId()).isNotNull();

        verify(eorEmployeeDao).updateEorEmployeeAddress(anyString(), eq("M"), any());
        verify(eorEmployeeDao, times(3)).saveOrUpdateEorEmployeeMailingAddress(any(EorEmployeeMailingAddress.class));
        verify(eorEmployeeDao, never()).saveOrUpdateEorEmployeeCorporation(any(EorEmployeeCorporation.class));
    }

    @Test
    @DisplayName("Should update mailing address for w2 employee - single eor")
    void testSaveOrUpdateEorEmployeeData_shouldUpdateMailingAddress_w2_singleEor() throws Exception {
        // Given
        int eorEmployeeId = 1;
        testEmployeeDto.setEorEmployeeMasterId(123456);
        testEmployeeDto.setEorId(1);
        testEmployeeDto.setMailingAddressIsLatest(1);
        testEmployeeDto.setMailingEorEmployeeAddressId(111);
        testEmployeeDto.setMailingCountry("US");
        testEmployeeDto.setMailingAddressLine1("123 Main St");
        testEmployeeDto.setMailingCity("New York");
        testEmployeeDto.setMailingState("NY");
        testEmployeeDto.setMailingZip("10001");
        testEmployeeDto.setEorEmployeeId(eorEmployeeId);
        testEmployeeDto.setUpdateUser(1);
        testEmployeeDto.setUpdateCount(0);
        testEmployeeDto.setDeleted(0);

        AddressVerificationData addressVerificationData = createSuccessfulAddressVerificationData();
        List<Integer> eorEmployeeIds = Collections.singletonList(eorEmployeeId);

        when(eorEmployeeDao.getEorEmployeesIdByTypeId(anyInt(), anyInt())).thenReturn(eorEmployeeIds);
        when(commonDao.getEntityById(eq(EorEmployeeMaster.class), anyInt())).thenReturn(testEmployeeMaster);
        when(eorEmployeeDao.saveOrUpdateEorEmployeeMaster(any(EorEmployeeMaster.class))).thenReturn(testEmployeeMaster);
        when(eorEmployeeDao.saveOrUpdateEorEmployeeData(any(EorEmployeeData.class))).thenReturn(testEmployeeData);
        when(addressVerificationService.geoCodeAddressNew(any(AddressVerificationData.class))).thenReturn(addressVerificationData);
        when(eorEmployeeDao.saveOrUpdateEorEmployeeMailingAddress(any(EorEmployeeMailingAddress.class))).thenAnswer(t -> t.getArgument(0));

        // When
        EorEmployeeDataDto result = eorEmployeeService.saveOrUpdateEorEmployeeData(testEmployeeDto);

        // Then
        assertThat(result).isNotNull();
        assertThat(result.getEorEmployeeId()).isNotNull();

        verify(eorEmployeeDao).updateEorEmployeeAddress(anyString(), eq("M"), any());
        verify(eorEmployeeDao).saveOrUpdateEorEmployeeMailingAddress(any(EorEmployeeMailingAddress.class));
        verify(eorEmployeeDao, never()).saveOrUpdateEorEmployeeCorporation(any(EorEmployeeCorporation.class));
    }

    @Test
    @DisplayName("Should update mailing address for corp employee")
    void testSaveOrUpdateEorEmployeeData_shouldUpdateMailingAddress_corp() throws Exception {
        // Given
        int eorEmployeeId = 1;
        testEmployeeDto.setEorEmployeeMasterId(123456);
        testEmployeeDto.setEorId(1);
        testEmployeeDto.setEmployeeType("CORP");
        testEmployeeDto.setEmployeeTypeId(2);
        testEmployeeDto.setMailingAddressIsLatest(1);
        testEmployeeDto.setMailingEorEmployeeAddressId(111);
        testEmployeeDto.setMailingCountry("US");
        testEmployeeDto.setMailingAddressLine1("123 Main St");
        testEmployeeDto.setMailingCity("New York");
        testEmployeeDto.setMailingState("NY");
        testEmployeeDto.setMailingZip("10001");
        testEmployeeDto.setEorEmployeeId(eorEmployeeId);
        testEmployeeDto.setUpdateUser(1);
        testEmployeeDto.setUpdateCount(0);
        testEmployeeDto.setDeleted(0);

        EorEmployeeCorporationDto eorEmployeeCorporationDto = new EorEmployeeCorporationDto();
        eorEmployeeCorporationDto.setIsSameAsMailingAddress(1);

        AddressVerificationData addressVerificationData = createSuccessfulAddressVerificationData();
        List<Integer> eorEmployeeIds = Arrays.asList(eorEmployeeId, 2, 3);

        when(eorEmployeeDao.getEorEmployeesIdByTypeId(anyInt(), anyInt())).thenReturn(eorEmployeeIds);
        when(commonDao.getEntityById(eq(EorEmployeeMaster.class), anyInt())).thenReturn(testEmployeeMaster);
        when(eorEmployeeDao.saveOrUpdateEorEmployeeMaster(any(EorEmployeeMaster.class))).thenReturn(testEmployeeMaster);
        when(eorEmployeeDao.saveOrUpdateEorEmployeeData(any(EorEmployeeData.class))).thenReturn(testEmployeeData);
        when(addressVerificationService.geoCodeAddressNew(any(AddressVerificationData.class))).thenReturn(addressVerificationData);
        when(eorEmployeeDao.saveOrUpdateEorEmployeeMailingAddress(any(EorEmployeeMailingAddress.class))).thenAnswer(t -> t.getArgument(0));
        when(eorEmployeeDao.getEorEmployeeDataById(anyInt())).thenReturn(new EorEmployeeData());
        when(eorEmployeeDao.getEorEmployeeCorporationById(any())).thenReturn(Collections.singletonList(eorEmployeeCorporationDto));
        when(eorEmployeeDao.getEorEmployeeCorporationEntityById(any())).thenReturn(new EorEmployeeCorporation());
        when(eorEmployeeDao.saveOrUpdateEorEmployeeCorporation(any())).thenReturn(new EorEmployeeCorporation());


        // When
        EorEmployeeDataDto result = eorEmployeeService.saveOrUpdateEorEmployeeData(testEmployeeDto);

        // Then
        assertThat(result).isNotNull();
        assertThat(result.getEorEmployeeId()).isNotNull();

        verify(eorEmployeeDao).updateEorEmployeeAddress(anyString(), eq("M"), any());
        verify(eorEmployeeDao, times(3)).saveOrUpdateEorEmployeeMailingAddress(any(EorEmployeeMailingAddress.class));
        verify(eorEmployeeDao, times(2)).saveOrUpdateEorEmployeeCorporation(any(EorEmployeeCorporation.class));
    }

    @Test
    @DisplayName("Should update mailing address for corp employee - single Eor")
    void testSaveOrUpdateEorEmployeeData_shouldUpdateMailingAddress_corp_singleEor() throws Exception {
        // Given
        int eorEmployeeId = 1;
        testEmployeeDto.setEorEmployeeMasterId(123456);
        testEmployeeDto.setEorId(1);
        testEmployeeDto.setEmployeeType("CORP");
        testEmployeeDto.setEmployeeTypeId(2);
        testEmployeeDto.setMailingAddressIsLatest(1);
        testEmployeeDto.setMailingEorEmployeeAddressId(111);
        testEmployeeDto.setMailingCountry("US");
        testEmployeeDto.setMailingAddressLine1("123 Main St");
        testEmployeeDto.setMailingCity("New York");
        testEmployeeDto.setMailingState("NY");
        testEmployeeDto.setMailingZip("10001");
        testEmployeeDto.setEorEmployeeId(eorEmployeeId);
        testEmployeeDto.setUpdateUser(1);
        testEmployeeDto.setUpdateCount(0);
        testEmployeeDto.setDeleted(0);

        AddressVerificationData addressVerificationData = createSuccessfulAddressVerificationData();
        List<Integer> eorEmployeeIds = Collections.singletonList(eorEmployeeId);

        when(eorEmployeeDao.getEorEmployeesIdByTypeId(anyInt(), anyInt())).thenReturn(eorEmployeeIds);
        when(commonDao.getEntityById(eq(EorEmployeeMaster.class), anyInt())).thenReturn(testEmployeeMaster);
        when(eorEmployeeDao.saveOrUpdateEorEmployeeMaster(any(EorEmployeeMaster.class))).thenReturn(testEmployeeMaster);
        when(eorEmployeeDao.saveOrUpdateEorEmployeeData(any(EorEmployeeData.class))).thenReturn(testEmployeeData);
        when(addressVerificationService.geoCodeAddressNew(any(AddressVerificationData.class))).thenReturn(addressVerificationData);
        when(eorEmployeeDao.saveOrUpdateEorEmployeeMailingAddress(any(EorEmployeeMailingAddress.class))).thenAnswer(t -> t.getArgument(0));

        // When
        EorEmployeeDataDto result = eorEmployeeService.saveOrUpdateEorEmployeeData(testEmployeeDto);

        // Then
        assertThat(result).isNotNull();
        assertThat(result.getEorEmployeeId()).isNotNull();

        verify(eorEmployeeDao).updateEorEmployeeAddress(anyString(), eq("M"), any());
        verify(eorEmployeeDao).saveOrUpdateEorEmployeeMailingAddress(any(EorEmployeeMailingAddress.class));
        verify(eorEmployeeDao, never()).saveOrUpdateEorEmployeeCorporation(any(EorEmployeeCorporation.class));
    }

    @Test
    @DisplayName("Should throw exception when corpName exceeds 45 characters")
    void testValidateEorEmployeeCorpData_corpNameExceedsMaxLength_shouldThrowException() {

        EorEmployeeCorporationDto corpDto = new EorEmployeeCorporationDto();
        corpDto.setFedId("123456789");
        corpDto.setCorpName(StringUtils.repeat("A", 46));
        corpDto.setAddress1("123 Main St");
        corpDto.setCity("New York");
        corpDto.setState("NY");
        corpDto.setCountry("US");
        corpDto.setZip("12345");

        // Act & Assert
        Exception exception = assertThrows(Exception.class, () ->
                eorEmployeeService.validateEorEmployeeCorpData(corpDto)
        );

        assertThat(exception.getMessage()).contains("'corpName' cannot exceed 45 characters");
    }

    @Test
    @DisplayName("Should pass validation when corpName is exactly 45 characters")
    void testValidateEorEmployeeCorpData_corpNameExactly45Characters_shouldPass() throws Exception {
        // Arrange
        EorEmployeeCorporationDto corpDto = new EorEmployeeCorporationDto();
        corpDto.setFedId("123456789");
        corpDto.setCorpName(StringUtils.repeat("A", 45));
        corpDto.setAddress1("123 Main St");
        corpDto.setCity("New York");
        corpDto.setState("NY");
        corpDto.setCountry("US");
        corpDto.setZip("12345");

        // Act
        String result = eorEmployeeService.validateEorEmployeeCorpData(corpDto);

        // Assert
        assertThat(result).isNull();
    }

    @Test
    @DisplayName("Should throw exception when corpName is blank")
    void testValidateEorEmployeeCorpData_corpNameBlank_shouldThrowException() {
        // Arrange
        EorEmployeeCorporationDto corpDto = new EorEmployeeCorporationDto();
        corpDto.setFedId("123456789");
        corpDto.setCorpName("");

        // Act & Assert
        Exception exception = assertThrows(Exception.class, () ->
                eorEmployeeService.validateEorEmployeeCorpData(corpDto)
        );

        assertThat(exception.getMessage()).contains("'corpName' is a required field");
    }

    @Test
    @DisplayName("Should handle null corpName without NullPointerException")
    void testValidateEorEmployeeCorpData_corpNameNull_shouldHandleGracefully() {
        // Arrange
        EorEmployeeCorporationDto corpDto = new EorEmployeeCorporationDto();
        corpDto.setFedId("123456789");
        corpDto.setCorpName(null); // Null

        // Act & Assert
        Exception exception = assertThrows(Exception.class, () ->
                eorEmployeeService.validateEorEmployeeCorpData(corpDto)
        );


        assertThat(exception.getMessage()).contains("'corpName' is a required field");
        assertThat(exception).isNotInstanceOf(NullPointerException.class);
    }

    @Test
    @DisplayName("Should pass both validations when corpName is valid")
    void testValidateEorEmployeeCorpData_corpNameValid_shouldPassBothValidations() throws Exception {
        // Arrange
        EorEmployeeCorporationDto corpDto = new EorEmployeeCorporationDto();
        corpDto.setFedId("123456789");
        corpDto.setCorpName("Valid Corporation Name Ltd");
        corpDto.setAddress1("123 Main St");
        corpDto.setCity("New York");
        corpDto.setState("NY");
        corpDto.setCountry("US");
        corpDto.setZip("12345");

        // Act
        String result = eorEmployeeService.validateEorEmployeeCorpData(corpDto);

        // Assert
        assertThat(result).isNull();
    }

    @Test
    @DisplayName("Should combine error messages when multiple fields are invalid")
    void testValidateEorEmployeeCorpData_multipleErrors_shouldCombineMessages() {
        // Arrange
        EorEmployeeCorporationDto corpDto = new EorEmployeeCorporationDto();
        corpDto.setFedId(null);
        corpDto.setCorpName(StringUtils.repeat("A", 50));
        corpDto.setAddress1(StringUtils.repeat("A", 55));
        corpDto.setCity("New York");
        corpDto.setState("NY");
        corpDto.setCountry("US");
        corpDto.setZip("12345");

        // Act & Assert
        Exception exception = assertThrows(Exception.class, () ->
                eorEmployeeService.validateEorEmployeeCorpData(corpDto)
        );

        assertThat(exception.getMessage())
                .contains("'fedId' is a required field")
                .contains(" | 'corpName' cannot exceed 45 characters")
                .contains(" | Corporation Address Line 1 shouldn't exceed 50 characters");
    }



    // ==================== getEorEmployeeMatchList Tests ====================

    private static final Integer MATCH_EOR_ID = 10;
    private static final Integer MATCH_EOR_EMPLOYEE_ID = 42;
    private static final String MATCH_COUNTRY = "US";

    private static final String FIRST_NAME = "John";
    private static final String LAST_NAME = "Doe";
    private static final String TAX_ID = "12-3456789";
    private static final String FULL_SSN = "123456789";
    private static final String PARTIAL_SSN = "6789";
    private static final String WRONG_SSN = "987654321";
    private static final Integer VALID_ALT_ID = 5000;
    private static final Integer WRONG_ALT_ID = 9999;

    @ParameterizedTest(name = "{0}")
    @MethodSource("canonicalMatchingScenarios")
    @DisplayName("Should forward canonical scenario inputs to DAO and return DAO response")
    void shouldForwardCanonicalScenarioInputs(
            String scenarioName,
            String firstName, String lastName, String taxId, String inputSsn, Integer altId,
            String expectedSsnAtDao, int expectedMatchCount) {
        // Given
        List<EorEmployeeDto> daoResponse = buildDaoResponse(expectedMatchCount);
        when(eorEmployeeDao.getEorEmployeeMatchList(
                eq(firstName), eq(lastName), eq(expectedSsnAtDao),
                eq(MATCH_EOR_ID), eq(altId), eq(taxId)))
                .thenReturn(daoResponse);

        // When
        List<EorEmployeeDto> result = eorEmployeeService.getEorEmployeeMatchList(
                firstName, lastName, inputSsn, MATCH_EOR_ID, altId, taxId);

        // Then
        verify(eorEmployeeDao).getEorEmployeeMatchList(
                eq(firstName), eq(lastName), eq(expectedSsnAtDao),
                eq(MATCH_EOR_ID), eq(altId), eq(taxId));
        assertThat(result).isSameAs(daoResponse);
    }

    private static Stream<Arguments> canonicalMatchingScenarios() {
        return Stream.of(
                Arguments.of("TAX ID: Active SSN",                 FIRST_NAME, LAST_NAME, TAX_ID, "",          null,          "%",                  1),
                Arguments.of("TAX ID: SSN Mismatch",               FIRST_NAME, LAST_NAME, TAX_ID, "",          null,          "%",                  1),
                Arguments.of("AlternateId: Active SSN",            FIRST_NAME, LAST_NAME, null,   "",          VALID_ALT_ID,  "%",                  1),
                Arguments.of("AlternateId: SSN Mismatch",          "",         "",        null,   "",          VALID_ALT_ID,  "%",                  1),
                Arguments.of("Full SSN: Active SSN",               "",         "",        null,   FULL_SSN,    null,          FULL_SSN,             1),
                Arguments.of("Full SSN: Alt ID Mismatch",          "",         "",        null,   FULL_SSN,    WRONG_ALT_ID,  FULL_SSN,             1),
                Arguments.of("LastName FirstName SSN: Active SSN", FIRST_NAME, LAST_NAME, null,   "",          VALID_ALT_ID,  "%",                  1),
                Arguments.of("LastName FirstName SSN: Partial",    FIRST_NAME, LAST_NAME, null,   "",          VALID_ALT_ID,  "%",                  1),
                Arguments.of("FullName SSN: Partial SSN",          FIRST_NAME, LAST_NAME, null,   PARTIAL_SSN, null,          "%" + PARTIAL_SSN,    1),
                Arguments.of("FullName SSN: SSN Mismatch",         FIRST_NAME, LAST_NAME, null,   FULL_SSN,    null,          FULL_SSN,             1),
                Arguments.of("Incorrect SSN (no match expected)",  "",         "",        null,   WRONG_SSN,   null,          WRONG_SSN,            0),
                Arguments.of("SSN & Alt ID Match",                 "",         "",        null,   FULL_SSN,    VALID_ALT_ID,  FULL_SSN,             1),
                Arguments.of("Valid Alt ID & Wrong SSN",           "",         "",        null,   "",          VALID_ALT_ID,  "%",                  1),
                Arguments.of("Null first/last name (defensive)",   null,       null,      null,   FULL_SSN,    VALID_ALT_ID,  FULL_SSN,             1)
        );
    }

    private static List<EorEmployeeDto> buildDaoResponse(int matchCount) {
        if (matchCount == 0) {
            return Collections.emptyList();
        }
        EorEmployeeDto matched = new EorEmployeeDto();
        matched.setEorEmployeeId(MATCH_EOR_EMPLOYEE_ID);
        matched.setCountry(MATCH_COUNTRY);
        return Collections.singletonList(matched);
    }

    private EorEmployeeDataDto createTestEmployeeDto() {
        EorEmployeeDataDto dto = new EorEmployeeDataDto();
        dto.setSsn("123-45-6789");
        dto.setFirstName("John");
        dto.setLastName("Doe");
        dto.setEmployeeStatus("A");
        dto.setEmployeeTypeId(1);
        dto.setEmployeeType("W2");
        dto.setEorId(1);
        dto.setUpdateUser(1);
        dto.setUpdateCount(0);
        dto.setDeleted(0);
        return dto;
    }

    private EorEmployeeMaster createTestEmployeeMaster() {
        EorEmployeeMaster master = new EorEmployeeMaster();
        master.setEorEmployeeMasterId(1);
        master.setUpdateCount(0);
        master.setUpdateDatetime(new Date());
        master.setCreateDatetime(new Date());
        return master;
    }

    private EorEmployeeData createTestEmployeeData() {
        EorEmployeeData data = new EorEmployeeData();
        data.setEorEmployeeId(1);
        data.setEorId(1);
        data.setEorEmployeeMasterId(1);
        data.setUpdateCount(0);
        data.setUpdateDatetime(new Date());
        data.setCreateDatetime(new Date());
        return data;
    }

    private AddressVerificationData createSuccessfulAddressVerificationData() {
        AddressVerificationData avd = new AddressVerificationData();
        avd.setGeoCoded(true);
        avd.setNormalizedAddress1("123 Main Street");
        avd.setNormalizedCity("New York");
        avd.setNormalizedState("NY");
        avd.setNormalizedZip("10001-1234");
        avd.setLocationCode("GEO123");
        avd.setMunicipalityCode("MUN123");
        avd.setSchoolDistrictCode("SCH123");
        avd.setTransitDistrictCode("TRA123");
        return avd;
    }

}
