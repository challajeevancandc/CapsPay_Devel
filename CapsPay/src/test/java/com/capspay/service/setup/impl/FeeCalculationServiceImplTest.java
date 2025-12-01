package com.capspay.service.setup.impl;

import com.capspay.dao.common.CommonDao;
import com.capspay.dto.client.ClientFeesDto;
import com.capspay.dto.setup.FeePeriodDto;
import com.capspay.dto.setup.FeeTypeGroupDto;
import com.capspay.model.projects.Batch;
import com.capspay.service.client.ClientFeesService;
import com.capspay.service.projects.BatchService;
import com.capspay.service.setup.FeePeriodService;
import com.capspay.service.setup.FeeTypeGroupService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.MethodSource;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.util.Date;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
@DisplayName("FeeCalculationServiceImpl Tests")
class FeeCalculationServiceImplTest {


    @Mock
    private FeePeriodService feePeriodService;
    @Mock
    private FeeTypeGroupService feeTypeGroupService;
    @Mock
    private ClientFeesService clientFeesService;
    @Mock
    private BatchService batchService;
    @Mock
    private CommonDao commonDao;
    @InjectMocks
    private FeeCalculationServiceImpl feeCalculationService;

    private ClientFeesDto clientFeesDto;
    private FeeTypeGroupDto feeTypeGroupDto;
    private Batch batch;
    private FeePeriodDto feePeriodDto;

    private static final Long BATCH_ID = 1L;
    private static final Integer CLIENT_ID = 100;
    private static final Integer FEE_TYPE_ID = 200;
    private static final String VALID_ARRIVAL_DATE = "2023-10-15 10:30:00.000";
    private static final BigDecimal CAP_AMOUNT = new BigDecimal("1000.00");

    private static Object[] provideNullParameters() {
        return new Object[]{
                new Object[]{null, CLIENT_ID, FEE_TYPE_ID},
                new Object[]{BATCH_ID, null, FEE_TYPE_ID},
                new Object[]{BATCH_ID, CLIENT_ID, null}
        };
    }

    @BeforeEach
    void setUp() {
        // Initialize test data
        clientFeesDto = new ClientFeesDto();
        clientFeesDto.setIsDefault(1);

        feeTypeGroupDto = new FeeTypeGroupDto();
        feeTypeGroupDto.setFeeTypeId(FEE_TYPE_ID);

        batch = new Batch();
        batch.setArrivalDate(VALID_ARRIVAL_DATE);

        feePeriodDto = new FeePeriodDto();
        feePeriodDto.setCapAmount(CAP_AMOUNT);
    }

    @Test
    @DisplayName("Should return cap amount when all validations pass")
    void shouldReturnCapAmountWhenAllValidationsPass() throws Exception {
        // Given
        when(clientFeesService.getClientFeeByClientIdAndFeeTypeId(CLIENT_ID, FEE_TYPE_ID))
                .thenReturn(clientFeesDto);
        when(feeTypeGroupService.getFeeTypeGroupByFeeTypeId(FEE_TYPE_ID))
                .thenReturn(feeTypeGroupDto);
        when(batchService.getBatchById(BATCH_ID))
                .thenReturn(batch);
        when(feePeriodService.getFeePeriodByDate(any(Date.class)))
                .thenReturn(Optional.of(feePeriodDto));

        // When
        Optional<BigDecimal> result = feeCalculationService.getFeePeriodCapAmount(BATCH_ID, CLIENT_ID, FEE_TYPE_ID);

        // Then
        assertThat(result).isPresent();
        assertThat(result.get()).isEqualByComparingTo(CAP_AMOUNT);
        verify(commonDao, times(2)).saveAPILog(anyString(), anyString(), anyString(), any());
    }

    @ParameterizedTest
    @MethodSource("provideNullParameters")
    @DisplayName("Should return empty when any required parameter is null")
    void shouldReturnEmptyWhenAnyParameterIsNull(Long batchId, Integer clientId, Integer feeTypeId) {
        // When
        Optional<BigDecimal> result = feeCalculationService.getFeePeriodCapAmount(batchId, clientId, feeTypeId);

        // Then
        assertThat(result).isEmpty();
    }

    @Test
    @DisplayName("Should return empty when client fee is not configured as default")
    void shouldReturnEmptyWhenClientFeeIsNotConfiguredAsDefault() throws Exception {
        // Given
        clientFeesDto.setIsDefault(0);
        when(clientFeesService.getClientFeeByClientIdAndFeeTypeId(CLIENT_ID, FEE_TYPE_ID))
                .thenReturn(clientFeesDto);

        // When
        Optional<BigDecimal> result = feeCalculationService.getFeePeriodCapAmount(BATCH_ID, CLIENT_ID, FEE_TYPE_ID);

        // Then
        assertThat(result).isEmpty();
        verify(feeTypeGroupService, never()).getFeeTypeGroupByFeeTypeId(any());
    }

    @Test
    @DisplayName("Should return empty when client fee is null")
    void shouldReturnEmptyWhenClientFeeIsNull() throws Exception {
        // Given
        when(clientFeesService.getClientFeeByClientIdAndFeeTypeId(CLIENT_ID, FEE_TYPE_ID))
                .thenReturn(null);

        // When
        Optional<BigDecimal> result = feeCalculationService.getFeePeriodCapAmount(BATCH_ID, CLIENT_ID, FEE_TYPE_ID);

        // Then
        assertThat(result).isEmpty();
        verify(feeTypeGroupService, never()).getFeeTypeGroupByFeeTypeId(any());
    }

    @Test
    @DisplayName("Should return empty when client fee service throws exception")
    void shouldReturnEmptyWhenClientFeeServiceThrowsException() throws Exception {
        // Given
        when(clientFeesService.getClientFeeByClientIdAndFeeTypeId(CLIENT_ID, FEE_TYPE_ID))
                .thenThrow(new RuntimeException("Database error"));

        // When
        Optional<BigDecimal> result = feeCalculationService.getFeePeriodCapAmount(BATCH_ID, CLIENT_ID, FEE_TYPE_ID);

        // Then
        assertThat(result).isEmpty();
        verify(feeTypeGroupService, never()).getFeeTypeGroupByFeeTypeId(any());
    }

    @Test
    @DisplayName("Should return empty when fee type group is null")
    void shouldReturnEmptyWhenFeeTypeGroupIsNull() throws Exception {
        // Given
        when(clientFeesService.getClientFeeByClientIdAndFeeTypeId(CLIENT_ID, FEE_TYPE_ID))
                .thenReturn(clientFeesDto);
        when(feeTypeGroupService.getFeeTypeGroupByFeeTypeId(FEE_TYPE_ID))
                .thenReturn(null);

        // When
        Optional<BigDecimal> result = feeCalculationService.getFeePeriodCapAmount(BATCH_ID, CLIENT_ID, FEE_TYPE_ID);

        // Then
        assertThat(result).isEmpty();
        verify(batchService, never()).getBatchById(any());
    }

    @Test
    @DisplayName("Should return empty when fee type group is marked as deleted")
    void shouldReturnEmptyWhenFeeTypeGroupIsDeleted() throws Exception {
        // Given
        feeTypeGroupDto.setDeleted(1);
        when(clientFeesService.getClientFeeByClientIdAndFeeTypeId(CLIENT_ID, FEE_TYPE_ID))
                .thenReturn(clientFeesDto);
        when(feeTypeGroupService.getFeeTypeGroupByFeeTypeId(FEE_TYPE_ID))
                .thenReturn(feeTypeGroupDto);

        // When
        Optional<BigDecimal> result = feeCalculationService.getFeePeriodCapAmount(BATCH_ID, CLIENT_ID, FEE_TYPE_ID);

        // Then
        assertThat(result).isEmpty();
        verify(batchService, never()).getBatchById(any());
    }

    @Test
    @DisplayName("Should succeed when fee type group deleted flag is null")
    void shouldSucceedWhenFeeTypeGroupDeletedFlagIsNull() throws Exception {
        // Given
        feeTypeGroupDto.setDeleted(null);
        when(clientFeesService.getClientFeeByClientIdAndFeeTypeId(CLIENT_ID, FEE_TYPE_ID))
                .thenReturn(clientFeesDto);
        when(feeTypeGroupService.getFeeTypeGroupByFeeTypeId(FEE_TYPE_ID))
                .thenReturn(feeTypeGroupDto);
        when(batchService.getBatchById(BATCH_ID))
                .thenReturn(batch);
        when(feePeriodService.getFeePeriodByDate(any(Date.class)))
                .thenReturn(Optional.of(feePeriodDto));

        // When
        Optional<BigDecimal> result = feeCalculationService.getFeePeriodCapAmount(BATCH_ID, CLIENT_ID, FEE_TYPE_ID);

        // Then
        assertThat(result).isPresent();
        assertThat(result.get()).isEqualByComparingTo(CAP_AMOUNT);
    }

    @Test
    @DisplayName("Should succeed when fee type group deleted flag is zero")
    void shouldSucceedWhenFeeTypeGroupDeletedFlagIsZero() throws Exception {
        // Given
        feeTypeGroupDto.setDeleted(0);
        when(clientFeesService.getClientFeeByClientIdAndFeeTypeId(CLIENT_ID, FEE_TYPE_ID))
                .thenReturn(clientFeesDto);
        when(feeTypeGroupService.getFeeTypeGroupByFeeTypeId(FEE_TYPE_ID))
                .thenReturn(feeTypeGroupDto);
        when(batchService.getBatchById(BATCH_ID))
                .thenReturn(batch);
        when(feePeriodService.getFeePeriodByDate(any(Date.class)))
                .thenReturn(Optional.of(feePeriodDto));

        // When
        Optional<BigDecimal> result = feeCalculationService.getFeePeriodCapAmount(BATCH_ID, CLIENT_ID, FEE_TYPE_ID);

        // Then
        assertThat(result).isPresent();
        assertThat(result.get()).isEqualByComparingTo(CAP_AMOUNT);
    }

    @Test
    @DisplayName("Should return empty when fee type group service throws exception")
    void shouldReturnEmptyWhenFeeTypeGroupServiceThrowsException() throws Exception {
        // Given
        when(clientFeesService.getClientFeeByClientIdAndFeeTypeId(CLIENT_ID, FEE_TYPE_ID))
                .thenReturn(clientFeesDto);
        when(feeTypeGroupService.getFeeTypeGroupByFeeTypeId(FEE_TYPE_ID))
                .thenThrow(new RuntimeException("Database error"));

        // When
        Optional<BigDecimal> result = feeCalculationService.getFeePeriodCapAmount(BATCH_ID, CLIENT_ID, FEE_TYPE_ID);

        // Then
        assertThat(result).isEmpty();
    }

    @Test
    @DisplayName("Should return empty when batch arrival date is null")
    void shouldReturnEmptyWhenBatchArrivalDateIsNull() throws Exception {
        // Given
        batch.setArrivalDate(null);
        when(clientFeesService.getClientFeeByClientIdAndFeeTypeId(CLIENT_ID, FEE_TYPE_ID))
                .thenReturn(clientFeesDto);
        when(feeTypeGroupService.getFeeTypeGroupByFeeTypeId(FEE_TYPE_ID))
                .thenReturn(feeTypeGroupDto);
        when(batchService.getBatchById(BATCH_ID))
                .thenReturn(batch);

        // When
        Optional<BigDecimal> result = feeCalculationService.getFeePeriodCapAmount(BATCH_ID, CLIENT_ID, FEE_TYPE_ID);

        // Then
        assertThat(result).isEmpty();
        verify(feePeriodService, never()).getFeePeriodByDate(any());
    }

    @Test
    @DisplayName("Should return empty when batch arrival date is empty string")
    void shouldReturnEmptyWhenBatchArrivalDateIsEmpty() throws Exception {
        // Given
        batch.setArrivalDate("   ");
        when(clientFeesService.getClientFeeByClientIdAndFeeTypeId(CLIENT_ID, FEE_TYPE_ID))
                .thenReturn(clientFeesDto);
        when(feeTypeGroupService.getFeeTypeGroupByFeeTypeId(FEE_TYPE_ID))
                .thenReturn(feeTypeGroupDto);
        when(batchService.getBatchById(BATCH_ID))
                .thenReturn(batch);

        // When
        Optional<BigDecimal> result = feeCalculationService.getFeePeriodCapAmount(BATCH_ID, CLIENT_ID, FEE_TYPE_ID);

        // Then
        assertThat(result).isEmpty();
        verify(feePeriodService, never()).getFeePeriodByDate(any());
    }

    @Test
    @DisplayName("Should return empty when batch arrival date has invalid format")
    void shouldReturnEmptyWhenBatchArrivalDateHasInvalidFormat() throws Exception {
        // Given
        batch.setArrivalDate("invalid-date-format");
        when(clientFeesService.getClientFeeByClientIdAndFeeTypeId(CLIENT_ID, FEE_TYPE_ID))
                .thenReturn(clientFeesDto);
        when(feeTypeGroupService.getFeeTypeGroupByFeeTypeId(FEE_TYPE_ID))
                .thenReturn(feeTypeGroupDto);
        when(batchService.getBatchById(BATCH_ID))
                .thenReturn(batch);

        // When
        Optional<BigDecimal> result = feeCalculationService.getFeePeriodCapAmount(BATCH_ID, CLIENT_ID, FEE_TYPE_ID);

        // Then
        assertThat(result).isEmpty();
        verify(feePeriodService, never()).getFeePeriodByDate(any());
    }

    @Test
    @DisplayName("Should return empty when batch service throws exception")
    void shouldReturnEmptyWhenBatchServiceThrowsException() throws Exception {
        // Given
        when(clientFeesService.getClientFeeByClientIdAndFeeTypeId(CLIENT_ID, FEE_TYPE_ID))
                .thenReturn(clientFeesDto);
        when(feeTypeGroupService.getFeeTypeGroupByFeeTypeId(FEE_TYPE_ID))
                .thenReturn(feeTypeGroupDto);
        when(batchService.getBatchById(BATCH_ID))
                .thenThrow(new RuntimeException("Database error"));

        // When
        Optional<BigDecimal> result = feeCalculationService.getFeePeriodCapAmount(BATCH_ID, CLIENT_ID, FEE_TYPE_ID);

        // Then
        assertThat(result).isEmpty();
    }

    @Test
    @DisplayName("Should return empty when fee period is not found for date")
    void shouldReturnEmptyWhenFeePeriodIsNotFoundForDate() throws Exception {
        // Given
        when(clientFeesService.getClientFeeByClientIdAndFeeTypeId(CLIENT_ID, FEE_TYPE_ID))
                .thenReturn(clientFeesDto);
        when(feeTypeGroupService.getFeeTypeGroupByFeeTypeId(FEE_TYPE_ID))
                .thenReturn(feeTypeGroupDto);
        when(batchService.getBatchById(BATCH_ID))
                .thenReturn(batch);
        when(feePeriodService.getFeePeriodByDate(any(Date.class)))
                .thenReturn(Optional.empty());

        // When
        Optional<BigDecimal> result = feeCalculationService.getFeePeriodCapAmount(BATCH_ID, CLIENT_ID, FEE_TYPE_ID);

        // Then
        assertThat(result).isEmpty();
    }

    @Test
    @DisplayName("Should return empty when fee period service throws exception")
    void shouldReturnEmptyWhenFeePeriodServiceThrowsException() throws Exception {
        // Given
        when(clientFeesService.getClientFeeByClientIdAndFeeTypeId(CLIENT_ID, FEE_TYPE_ID))
                .thenReturn(clientFeesDto);
        when(feeTypeGroupService.getFeeTypeGroupByFeeTypeId(FEE_TYPE_ID))
                .thenReturn(feeTypeGroupDto);
        when(batchService.getBatchById(BATCH_ID))
                .thenReturn(batch);
        when(feePeriodService.getFeePeriodByDate(any(Date.class)))
                .thenThrow(new RuntimeException("Database error"));

        // When
        Optional<BigDecimal> result = feeCalculationService.getFeePeriodCapAmount(BATCH_ID, CLIENT_ID, FEE_TYPE_ID);

        // Then
        assertThat(result).isEmpty();
    }

    @Test
    @DisplayName("Should return cap amount with different date formats")
    void shouldReturnCapAmountWithDifferentValidDateFormat() throws Exception {
        // Given
        batch.setArrivalDate("2023-01-01 00:00:00.000");
        when(clientFeesService.getClientFeeByClientIdAndFeeTypeId(CLIENT_ID, FEE_TYPE_ID))
                .thenReturn(clientFeesDto);
        when(feeTypeGroupService.getFeeTypeGroupByFeeTypeId(FEE_TYPE_ID))
                .thenReturn(feeTypeGroupDto);
        when(batchService.getBatchById(BATCH_ID))
                .thenReturn(batch);
        when(feePeriodService.getFeePeriodByDate(any(Date.class)))
                .thenReturn(Optional.of(feePeriodDto));

        // When
        Optional<BigDecimal> result = feeCalculationService.getFeePeriodCapAmount(BATCH_ID, CLIENT_ID, FEE_TYPE_ID);

        // Then
        assertThat(result).isPresent();
        assertThat(result.get()).isEqualByComparingTo(CAP_AMOUNT);
    }

}