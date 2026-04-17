package com.capspay.service.timecard.impl;

import com.capspay.Kafka.service.EorEmployeeMappingAuditService;
import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.EorEmployeeDao;
import com.capspay.dao.timecard.HourTimecardDao;
import com.capspay.dao.timecard.PayTypeDao;
import com.capspay.dto.batch.TimecardDeductionDto;
import com.capspay.dto.eor.EorEmployeeDeductionDto;
import com.capspay.dto.setup.DeductionTypeDto;
import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.dto.timecard.ImportTimecardDeductionDto;
import com.capspay.mapper.HourTimecardMapper;
import com.capspay.model.setup.DeductionType;
import com.capspay.service.batch.BatchDeductionService;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.eor.EorEmployeeService;
import com.capspay.service.projects.ProjectLocationService;
import com.capspay.service.setup.ContractUnionScheduleOccupationService;
import com.capspay.service.system.LocationService;
import com.capspay.service.system.TrackingKeySetService;
import com.capspay.service.timecard.DeductionService;
import com.capspay.service.timecard.FringeService;
import com.capspay.service.timecard.HourTimecardService;
import com.capspay.service.timecard.HtgDeductionService;
import com.capspay.service.timecard.TimecardIoService;
import com.capspay.upload.studioplus.StudioPlusOrganizationService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.ArgumentMatchers.isNull;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
@DisplayName("TimecardImportServiceImpl Tests")
class TimecardImportServiceImplTest {

    @Mock
    private HourTimecardMapper hourTimecardMapper;
    @Mock
    private HourTimecardService hourTimecardService;
    @Mock
    private ContractUnionScheduleOccupationService contractUnionScheduleOccupationService;
    @Mock
    private ProjectDao projectDao;
    @Mock
    private EorEmployeeDao eorEmployeeDao;
    @Mock
    private PayTypeDao payTypeDao;
    @Mock
    private ProjectLocationService projectLocationService;
    @Mock
    private CommonDao commonDao;
    @Mock
    private HourTimecardDao hourTimecardDao;
    @Mock
    private TrackingKeySetService trackingKeySetService;
    @Mock
    private HtgDeductionService htgDeductionService;
    @Mock
    private FringeService fringeService;
    @Mock
    private TimecardIoService timecardIoService;
    @Mock
    private TimecardService timecardService;
    @Mock
    private EorEmployeeService eorEmployeeService;
    @Mock
    private DeductionService deductionService;
    @Mock
    private BatchDeductionService batchDeductionService;
    @Mock
    private LocationService locationService;
    @Mock
    private EorEmployeeMappingAuditService eorEmployeeMappingAuditService;
    @Mock
    private StudioPlusOrganizationService studioPlusOrganizationService;

    @InjectMocks
    private TimecardImportServiceImpl timecardImportService;

    private static final Integer DEDUCTION_TYPE_ID_ADV = 10;
    private static final Integer DEDUCTION_TYPE_ID_MISC = 20;
    private static final Integer DEDUCTION_TYPE_ID_LOAN = 30;
    private static final Integer EOR_EMPLOYEE_ID = 5;
    private static final Long TIMECARD_HEADER_ID = 100L;
    private static final Long BATCH_ID = 200L;
    private static final Integer UPDATE_USER = 1;

    private DeductionType testDeductionTypeAdv;
    private DeductionType testDeductionTypeMisc;
    private DeductionType testDeductionTypeLoan;
    private List<DeductionTypeDto> allowedListSingle;
    private List<DeductionTypeDto> allowedListMultiple;

    @BeforeEach
    void setUp() {
        testDeductionTypeAdv = createDeductionTypeEntity(DEDUCTION_TYPE_ID_ADV, "ADV", 1);
        testDeductionTypeMisc = createDeductionTypeEntity(DEDUCTION_TYPE_ID_MISC, "MISC", 1);
        testDeductionTypeLoan = createDeductionTypeEntity(DEDUCTION_TYPE_ID_LOAN, "LOAN", 1);

        allowedListSingle = Collections.singletonList(createDeductionTypeDto(DEDUCTION_TYPE_ID_ADV));
        allowedListMultiple = Arrays.asList(
                createDeductionTypeDto(DEDUCTION_TYPE_ID_ADV),
                createDeductionTypeDto(DEDUCTION_TYPE_ID_MISC),
                createDeductionTypeDto(DEDUCTION_TYPE_ID_LOAN)
        );
    }

    // ==================== Test Data Factory Methods ====================

    private HourTimecardDto createBaseHourTimecardDto(Integer eorEmployeeId) {
        HourTimecardDto dto = new HourTimecardDto();
        dto.setBatchId(BATCH_ID);
        dto.setTimecardHeaderId(TIMECARD_HEADER_ID);
        dto.setSsn("123456789");
        dto.setUpdateUser(UPDATE_USER);
        dto.setEorEmployeeId(eorEmployeeId);
        return dto;
    }

    private ImportTimecardDeductionDto createImportDeduction(Integer deductionTypeId, String deductionType, BigDecimal rate) {
        ImportTimecardDeductionDto deduction = new ImportTimecardDeductionDto();
        deduction.setDeductionTypeId(deductionTypeId);
        deduction.setDeductionType(deductionType);
        deduction.setRate(rate);
        deduction.setCalcBy("F");
        return deduction;
    }

    private DeductionType createDeductionTypeEntity(Integer id, String name, Integer isAllowForTc) {
        DeductionType dt = new DeductionType();
        dt.setDeductionTypeId(id);
        dt.setDeductionType(name);
        dt.setDescription(name + " description");
        dt.setIsAllowForTc(isAllowForTc);
        dt.setCalculateOn("F");
        dt.setDeleted(0);
        return dt;
    }

    private DeductionTypeDto createDeductionTypeDto(Integer id) {
        DeductionTypeDto dto = new DeductionTypeDto();
        dto.setDeductionTypeId(id);
        return dto;
    }

    private EorEmployeeDeductionDto createEorEmployeeDeduction(Integer deductionTypeId, BigDecimal calculateRate, String calculateBy) {
        EorEmployeeDeductionDto dto = new EorEmployeeDeductionDto();
        dto.setDeductionTypeId(deductionTypeId);
        dto.setCalculateRate(calculateRate);
        dto.setCalculateBy(calculateBy);
        return dto;
    }

    // ==================== Non-EOR Path Tests ====================

    @Test
    @DisplayName("Should convert negative rate to positive before storage")
    void shouldConvertNegativeRateToPositive() throws Exception {
        // Given
        HourTimecardDto hourTimecardDto = createBaseHourTimecardDto(0);
        ImportTimecardDeductionDto deduction = createImportDeduction(DEDUCTION_TYPE_ID_ADV, "ADV", new BigDecimal("-500.00"));
        hourTimecardDto.setImportTimecardDeduction(Collections.singletonList(deduction));
        when(batchDeductionService.getDeductionTypeComboList(isNull(), eq(0), isNull(), isNull(), isNull()))
                .thenReturn(allowedListSingle);
        when(commonDao.getEntityById(DeductionType.class, DEDUCTION_TYPE_ID_ADV))
                .thenReturn(testDeductionTypeAdv);

        // When
        timecardImportService.saveDeductions(hourTimecardDto);

        // Then
        ArgumentCaptor<TimecardDeductionDto> captor = ArgumentCaptor.forClass(TimecardDeductionDto.class);
        verify(deductionService, times(1)).saveOrUpdateTimecardDeduction(captor.capture());

        TimecardDeductionDto saved = captor.getValue();
        assertThat(saved.getCalculateRate()).isEqualByComparingTo(new BigDecimal("500.00"));
        assertThat(saved.getDeductionTypeId()).isEqualTo(DEDUCTION_TYPE_ID_ADV);
    }

    @Test
    @DisplayName("Should pass through positive rate unchanged")
    void shouldPassThroughPositiveRate() throws Exception {
        // Given
        HourTimecardDto hourTimecardDto = createBaseHourTimecardDto(0);
        ImportTimecardDeductionDto deduction = createImportDeduction(DEDUCTION_TYPE_ID_ADV, "ADV", new BigDecimal("500.00"));
        hourTimecardDto.setImportTimecardDeduction(Collections.singletonList(deduction));
        when(batchDeductionService.getDeductionTypeComboList(isNull(), eq(0), isNull(), isNull(), isNull()))
                .thenReturn(allowedListSingle);
        when(commonDao.getEntityById(DeductionType.class, DEDUCTION_TYPE_ID_ADV))
                .thenReturn(testDeductionTypeAdv);

        // When
        timecardImportService.saveDeductions(hourTimecardDto);

        // Then
        ArgumentCaptor<TimecardDeductionDto> captor = ArgumentCaptor.forClass(TimecardDeductionDto.class);
        verify(deductionService, times(1)).saveOrUpdateTimecardDeduction(captor.capture());

        assertThat(captor.getValue().getCalculateRate()).isEqualByComparingTo(new BigDecimal("500.00"));
    }

    @Test
    @DisplayName("Should store null rate as zero")
    void shouldStoreNullRateAsZero() throws Exception {
        // Given
        HourTimecardDto hourTimecardDto = createBaseHourTimecardDto(0);
        ImportTimecardDeductionDto deduction = createImportDeduction(DEDUCTION_TYPE_ID_ADV, "ADV", null);
        hourTimecardDto.setImportTimecardDeduction(Collections.singletonList(deduction));
        when(batchDeductionService.getDeductionTypeComboList(isNull(), eq(0), isNull(), isNull(), isNull()))
                .thenReturn(allowedListSingle);
        when(commonDao.getEntityById(DeductionType.class, DEDUCTION_TYPE_ID_ADV))
                .thenReturn(testDeductionTypeAdv);

        // When
        timecardImportService.saveDeductions(hourTimecardDto);

        // Then
        ArgumentCaptor<TimecardDeductionDto> captor = ArgumentCaptor.forClass(TimecardDeductionDto.class);
        verify(deductionService, times(1)).saveOrUpdateTimecardDeduction(captor.capture());

        assertThat(captor.getValue().getCalculateRate()).isEqualByComparingTo(BigDecimal.ZERO);
    }

    @Test
    @DisplayName("Should pass through zero rate unchanged")
    void shouldPassThroughZeroRate() throws Exception {
        // Given
        HourTimecardDto hourTimecardDto = createBaseHourTimecardDto(0);
        ImportTimecardDeductionDto deduction = createImportDeduction(DEDUCTION_TYPE_ID_ADV, "ADV", BigDecimal.ZERO);
        hourTimecardDto.setImportTimecardDeduction(Collections.singletonList(deduction));
        when(batchDeductionService.getDeductionTypeComboList(isNull(), eq(0), isNull(), isNull(), isNull()))
                .thenReturn(allowedListSingle);
        when(commonDao.getEntityById(DeductionType.class, DEDUCTION_TYPE_ID_ADV))
                .thenReturn(testDeductionTypeAdv);

        // When
        timecardImportService.saveDeductions(hourTimecardDto);

        // Then
        ArgumentCaptor<TimecardDeductionDto> captor = ArgumentCaptor.forClass(TimecardDeductionDto.class);
        verify(deductionService, times(1)).saveOrUpdateTimecardDeduction(captor.capture());

        assertThat(captor.getValue().getCalculateRate()).isEqualByComparingTo(BigDecimal.ZERO);
    }

    @Test
    @DisplayName("Should convert all negative rates to positive across multiple deduction types")
    void shouldConvertAllNegativeRatesForMultipleTypes() throws Exception {
        // Given
        HourTimecardDto hourTimecardDto = createBaseHourTimecardDto(0);
        ImportTimecardDeductionDto deduction1 = createImportDeduction(DEDUCTION_TYPE_ID_ADV, "ADV", new BigDecimal("-500.00"));
        ImportTimecardDeductionDto deduction2 = createImportDeduction(DEDUCTION_TYPE_ID_MISC, "MISC", new BigDecimal("-250.00"));
        ImportTimecardDeductionDto deduction3 = createImportDeduction(DEDUCTION_TYPE_ID_LOAN, "LOAN", new BigDecimal("-100.00"));
        hourTimecardDto.setImportTimecardDeduction(Arrays.asList(deduction1, deduction2, deduction3));
        when(batchDeductionService.getDeductionTypeComboList(isNull(), eq(0), isNull(), isNull(), isNull()))
                .thenReturn(allowedListMultiple);
        when(commonDao.getEntityById(DeductionType.class, DEDUCTION_TYPE_ID_ADV))
                .thenReturn(testDeductionTypeAdv);
        when(commonDao.getEntityById(DeductionType.class, DEDUCTION_TYPE_ID_MISC))
                .thenReturn(testDeductionTypeMisc);
        when(commonDao.getEntityById(DeductionType.class, DEDUCTION_TYPE_ID_LOAN))
                .thenReturn(testDeductionTypeLoan);

        // When
        timecardImportService.saveDeductions(hourTimecardDto);

        // Then
        ArgumentCaptor<TimecardDeductionDto> captor = ArgumentCaptor.forClass(TimecardDeductionDto.class);
        verify(deductionService, times(3)).saveOrUpdateTimecardDeduction(captor.capture());

        List<TimecardDeductionDto> savedList = captor.getAllValues();
        assertThat(savedList).hasSize(3);
        assertThat(savedList.get(0).getCalculateRate()).isEqualByComparingTo(new BigDecimal("500.00"));
        assertThat(savedList.get(1).getCalculateRate()).isEqualByComparingTo(new BigDecimal("250.00"));
        assertThat(savedList.get(2).getCalculateRate()).isEqualByComparingTo(new BigDecimal("100.00"));

        assertThat(savedList.get(0).getDeductionTypeId()).isEqualTo(DEDUCTION_TYPE_ID_ADV);
        assertThat(savedList.get(1).getDeductionTypeId()).isEqualTo(DEDUCTION_TYPE_ID_MISC);
        assertThat(savedList.get(2).getDeductionTypeId()).isEqualTo(DEDUCTION_TYPE_ID_LOAN);
    }

    // ==================== EOR Path Tests ====================

    @Test
    @DisplayName("Should convert negative rate to positive when deduction not on EOR")
    void shouldConvertNegativeRateWhenNotOnEor() throws Exception {
        // Given
        HourTimecardDto hourTimecardDto = createBaseHourTimecardDto(EOR_EMPLOYEE_ID);
        ImportTimecardDeductionDto deduction = createImportDeduction(DEDUCTION_TYPE_ID_ADV, "ADV", new BigDecimal("-300.00"));
        hourTimecardDto.setImportTimecardDeduction(Collections.singletonList(deduction));

        when(eorEmployeeService.getEorEmployeeDeductionByEorEmployeeId(EOR_EMPLOYEE_ID))
                .thenReturn(Collections.emptyList());
        when(batchDeductionService.getDeductionTypeComboList(isNull(), eq(0), isNull(), isNull(), isNull()))
                .thenReturn(allowedListSingle);
        when(commonDao.getEntityById(DeductionType.class, DEDUCTION_TYPE_ID_ADV))
                .thenReturn(testDeductionTypeAdv);

        // When
        timecardImportService.saveDeductions(hourTimecardDto);

        // Then
        ArgumentCaptor<TimecardDeductionDto> captor = ArgumentCaptor.forClass(TimecardDeductionDto.class);
        verify(deductionService, times(1)).saveOrUpdateTimecardDeduction(captor.capture());

        TimecardDeductionDto saved = captor.getValue();
        assertThat(saved.getCalculateRate()).isEqualByComparingTo(new BigDecimal("300.00"));
        assertThat(saved.getDeductionTypeId()).isEqualTo(DEDUCTION_TYPE_ID_ADV);
    }

    @Test
    @DisplayName("Should correctly skip when negative rate matches EOR positive rate after normalization")
    void shouldSkipWhenNormalizedRateMatchesEor() throws Exception {
        // Given
        HourTimecardDto hourTimecardDto = createBaseHourTimecardDto(EOR_EMPLOYEE_ID);
        ImportTimecardDeductionDto deduction = createImportDeduction(DEDUCTION_TYPE_ID_ADV, "ADV", new BigDecimal("-500.00"));
        hourTimecardDto.setImportTimecardDeduction(Collections.singletonList(deduction));
        EorEmployeeDeductionDto eorDeduction = createEorEmployeeDeduction(DEDUCTION_TYPE_ID_ADV, new BigDecimal("500.00"), "F");
        when(eorEmployeeService.getEorEmployeeDeductionByEorEmployeeId(EOR_EMPLOYEE_ID))
                .thenReturn(Collections.singletonList(eorDeduction));
        when(batchDeductionService.getDeductionTypeComboList(isNull(), eq(0), isNull(), isNull(), isNull()))
                .thenReturn(allowedListSingle);
        when(commonDao.getEntityById(DeductionType.class, DEDUCTION_TYPE_ID_ADV))
                .thenReturn(testDeductionTypeAdv);

        // When
        timecardImportService.saveDeductions(hourTimecardDto);

        // Then
        verify(deductionService, never()).saveOrUpdateTimecardDeduction(any(TimecardDeductionDto.class));
    }

    @Test
    @DisplayName("Should skip with warning when normalized rate mismatches EOR rate")
    void shouldSkipWhenNormalizedRateMismatchesEor() throws Exception {
        // Given
        HourTimecardDto hourTimecardDto = createBaseHourTimecardDto(EOR_EMPLOYEE_ID);
        ImportTimecardDeductionDto deduction = createImportDeduction(DEDUCTION_TYPE_ID_ADV, "ADV", new BigDecimal("-300.00"));
        hourTimecardDto.setImportTimecardDeduction(Collections.singletonList(deduction));
        EorEmployeeDeductionDto eorDeduction = createEorEmployeeDeduction(DEDUCTION_TYPE_ID_ADV, new BigDecimal("500.00"), "F");
        when(eorEmployeeService.getEorEmployeeDeductionByEorEmployeeId(EOR_EMPLOYEE_ID))
                .thenReturn(Collections.singletonList(eorDeduction));
        when(batchDeductionService.getDeductionTypeComboList(isNull(), eq(0), isNull(), isNull(), isNull()))
                .thenReturn(allowedListSingle);
        when(commonDao.getEntityById(DeductionType.class, DEDUCTION_TYPE_ID_ADV))
                .thenReturn(testDeductionTypeAdv);

        // When
        timecardImportService.saveDeductions(hourTimecardDto);

        // Then
        verify(deductionService, never()).saveOrUpdateTimecardDeduction(any(TimecardDeductionDto.class));
    }


    @Test
    @DisplayName("Should convert all negative rates to positive across multiple EOR deduction types")
    void shouldConvertAllNegativeRatesForMultipleEorTypes() throws Exception {
        // Given
        HourTimecardDto hourTimecardDto = createBaseHourTimecardDto(EOR_EMPLOYEE_ID);
        ImportTimecardDeductionDto deduction1 = createImportDeduction(DEDUCTION_TYPE_ID_ADV, "ADV", new BigDecimal("-500.00"));
        ImportTimecardDeductionDto deduction2 = createImportDeduction(DEDUCTION_TYPE_ID_MISC, "MISC", new BigDecimal("-250.00"));
        ImportTimecardDeductionDto deduction3 = createImportDeduction(DEDUCTION_TYPE_ID_LOAN, "LOAN", new BigDecimal("-100.00"));
        hourTimecardDto.setImportTimecardDeduction(Arrays.asList(deduction1, deduction2, deduction3));
        when(eorEmployeeService.getEorEmployeeDeductionByEorEmployeeId(EOR_EMPLOYEE_ID))
                .thenReturn(Collections.emptyList());
        when(batchDeductionService.getDeductionTypeComboList(isNull(), eq(0), isNull(), isNull(), isNull()))
                .thenReturn(allowedListMultiple);
        when(commonDao.getEntityById(DeductionType.class, DEDUCTION_TYPE_ID_ADV))
                .thenReturn(testDeductionTypeAdv);
        when(commonDao.getEntityById(DeductionType.class, DEDUCTION_TYPE_ID_MISC))
                .thenReturn(testDeductionTypeMisc);
        when(commonDao.getEntityById(DeductionType.class, DEDUCTION_TYPE_ID_LOAN))
                .thenReturn(testDeductionTypeLoan);

        // When
        timecardImportService.saveDeductions(hourTimecardDto);

        // Then
        ArgumentCaptor<TimecardDeductionDto> captor = ArgumentCaptor.forClass(TimecardDeductionDto.class);
        verify(deductionService, times(3)).saveOrUpdateTimecardDeduction(captor.capture());

        List<TimecardDeductionDto> savedList = captor.getAllValues();
        assertThat(savedList).hasSize(3);
        assertThat(savedList.get(0).getCalculateRate()).isEqualByComparingTo(new BigDecimal("500.00"));
        assertThat(savedList.get(1).getCalculateRate()).isEqualByComparingTo(new BigDecimal("250.00"));
        assertThat(savedList.get(2).getCalculateRate()).isEqualByComparingTo(new BigDecimal("100.00"));

        assertThat(savedList.get(0).getDeductionTypeId()).isEqualTo(DEDUCTION_TYPE_ID_ADV);
        assertThat(savedList.get(1).getDeductionTypeId()).isEqualTo(DEDUCTION_TYPE_ID_MISC);
        assertThat(savedList.get(2).getDeductionTypeId()).isEqualTo(DEDUCTION_TYPE_ID_LOAN);
    }
}
