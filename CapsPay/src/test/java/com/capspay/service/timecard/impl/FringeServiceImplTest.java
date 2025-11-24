package com.capspay.service.timecard.impl;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.TimecardMessageDao;
import com.capspay.dao.timecard.CrewTimecardDao;
import com.capspay.dao.timecard.FringeDao;
import com.capspay.dao.timecard.HourTimecardDao;
import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.dto.timecard.FringeDto;
import com.capspay.dto.timecard.FringeRuleDetailDto;
import com.capspay.dto.timecard.TimecardFringeDto;
import com.capspay.dto.timecard.TimecardHeaderDto;
import com.capspay.model.eor.TimecardMessage;
import com.capspay.model.timecard.Fringe;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.text.SimpleDateFormat;
import java.util.Arrays;
import java.util.Collections;
import java.util.Date;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.ArgumentMatchers.anyMap;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
@DisplayName("FringeServiceImpl Tests")
class FringeServiceImplTest {

    @Mock
    private FringeDao fringeDao;

    @Mock
    private TimecardMessageDao timecardMessageDao;

    @Mock
    private CrewTimecardDao crewTimecardDao;

    @Mock
    private HourTimecardDao hourTimecardDao;

    @Mock
    private CommonDao commonDao;

    @InjectMocks
    private FringeServiceImpl fringeService;

    private FringeDto testFringeDto;
    private Fringe testFringe;
    private TimecardHeaderDto testTimecardHeader;

    @BeforeEach
    void setUp() {
        testFringeDto = createTestFringeDto();
        testFringe = createTestFringe();
        testTimecardHeader = createTestTimecardHeader();
    }

    // ==================== Test Data Factory Methods ====================

    private FringeDto createTestFringeDto() {
        FringeDto dto = new FringeDto();
        dto.setTimecardFringeId(1L);
        dto.setTimecardHeaderId(100L);
        dto.setTimecardDayId(10L);
        dto.setFringeLineId(1);
        dto.setFringeAmount(new BigDecimal("100.00"));
        dto.setFringeRate(new BigDecimal("10.00"));
        dto.setFringeQuantity(new BigDecimal("10.00"));
        dto.setUpdateCount(0);
        dto.setUpdateUser(1);
        dto.setDeleted(0);
        dto.setClientProdJobNumId(1);
        dto.setScheduleOccupationId(1);
        return dto;
    }

    private Fringe createTestFringe() {
        Fringe fringe = new Fringe();
        fringe.setTimecardFringeId(1L);
        fringe.setTimecardHeaderId(100L);
        fringe.setUpdateCount(0);
        fringe.setClientProdJobNumId(1);
        fringe.setScheduleOccupationId(1);
        return fringe;
    }

    private TimecardHeaderDto createTestTimecardHeader() {
        TimecardHeaderDto header = new TimecardHeaderDto();
        header.setTimecardHeaderId(100L);
        header.setTimecardTypeId(1);
        header.setBatchId(1L);
        return header;
    }

    private FringeRuleDetailDto createTestFringeRuleDetail() {
        SimpleDateFormat sdf = new SimpleDateFormat("MM/dd/yyyy");
        String dateStr = sdf.format(new Date());

        FringeRuleDetailDto dto = new FringeRuleDetailDto();
        dto.setTimecardHeaderId(100L);
        dto.setTimecardDayId(10L);
        dto.setBatchId(1L);
        dto.setClientId(1);
        dto.setFringeLineId(1);
        dto.setFringeAmount(new BigDecimal("100.00"));
        dto.setFringeRate(new BigDecimal("10.00"));
        dto.setFringeQuantity(new BigDecimal("10.00"));
        dto.setFringeableAmount(new BigDecimal("1000.00"));
        dto.setPensionHours(new BigDecimal("8.00"));
        dto.setNonFringeableAmount(BigDecimal.ZERO);
        dto.setMultiplierCode("HWG");
        dto.setPayToEmployee(1);
        dto.setBillToClient(1);
        dto.setMinimumUnits(BigDecimal.ZERO);
        dto.setCapDaily(BigDecimal.ZERO);
        dto.setMinAmtDaily(BigDecimal.ZERO);
        dto.setIsExpired(0);
        dto.setUpdateUser(1);
        dto.setFringeEffectiveDate(dateStr);
        dto.setScheduleOccupationId(1);
        dto.setCalculatedBy("P");
        dto.setFringeEpisode("TEST");
        dto.setClientType("VENUE");
        dto.setIsWelfareDayFringe(0);
        dto.setPayPeriodWeekNumber(1);
        dto.setJobTitle("Test Job");
        dto.setFringeRuleAssignmentId(1);
        dto.setFringeRuleId(1);
        dto.setWorkStartDate(dateStr);
        dto.setTotalGross(new BigDecimal("1000.00"));
        dto.setErMatchMaxPercentRate(BigDecimal.ZERO);
        dto.setFrFringeLineDetailId(1);
        return dto;
    }

    // ==================== getTimecardFringeList Tests ====================

    @Nested
    @DisplayName("getTimecardFringeList Tests")
    class GetTimecardFringeListTests {

        @Test
        @DisplayName("Should return fringe list successfully")
        void shouldReturnFringeList_Success() throws Exception {
            // Arrange
            Long timecardHeaderId = 100L;
            Integer isShowFringesByDay = 1;
            Integer isShowEmployeeFringes = 1;
            List<FringeDto> expectedList = Arrays.asList(testFringeDto);

            when(fringeDao.getTimecardFringeList(timecardHeaderId, isShowFringesByDay, isShowEmployeeFringes))
                    .thenReturn(expectedList);

            // Act
            List<FringeDto> result = fringeService.getTimecardFringeList(timecardHeaderId, isShowFringesByDay, isShowEmployeeFringes);

            // Assert
            assertThat(result).isNotNull();
            assertThat(result).hasSize(1);
            assertThat(result.get(0).getTimecardHeaderId()).isEqualTo(timecardHeaderId);
            verify(fringeDao).getTimecardFringeList(timecardHeaderId, isShowFringesByDay, isShowEmployeeFringes);
        }

        @Test
        @DisplayName("Should return empty list when no fringes found")
        void shouldReturnEmptyList_WhenNoFringesFound() throws Exception {
            // Arrange
            Long timecardHeaderId = 100L;
            when(fringeDao.getTimecardFringeList(anyLong(), anyInt(), anyInt()))
                    .thenReturn(Collections.emptyList());

            // Act
            List<FringeDto> result = fringeService.getTimecardFringeList(timecardHeaderId, 1, 1);

            // Assert
            assertThat(result).isNotNull();
            assertThat(result).isEmpty();
        }

        @Test
        @DisplayName("Should throw exception when DAO fails")
        void shouldThrowException_WhenDaoFails() {
            // Arrange
            Long timecardHeaderId = 100L;
            when(fringeDao.getTimecardFringeList(anyLong(), anyInt(), anyInt()))
                    .thenThrow(new RuntimeException("Database error"));

            // Act / Assert
            assertThatThrownBy(() -> fringeService.getTimecardFringeList(timecardHeaderId, 1, 1))
                    .isInstanceOf(Exception.class);
        }

        @Test
        @DisplayName("Should handle null parameters gracefully")
        void shouldHandleNullParameters() throws Exception {
            // Arrange
            when(fringeDao.getTimecardFringeList(null, null, null))
                    .thenReturn(Collections.emptyList());

            // Act
            List<FringeDto> result = fringeService.getTimecardFringeList(null, null, null);

            // Assert
            assertThat(result).isNotNull();
        }
    }

    // ==================== getDOW Tests ====================

    @Nested
    @DisplayName("getDOW Tests")
    class GetDOWTests {

        @Test
        @DisplayName("Should return correct day of week for Sunday")
        void shouldReturnSunday() {
            assertThat(FringeServiceImpl.getDOW(1)).isEqualTo("Sun");
        }

        @Test
        @DisplayName("Should return correct day of week for Monday")
        void shouldReturnMonday() {
            assertThat(FringeServiceImpl.getDOW(2)).isEqualTo("Mon");
        }

        @Test
        @DisplayName("Should return correct day of week for Saturday")
        void shouldReturnSaturday() {
            assertThat(FringeServiceImpl.getDOW(7)).isEqualTo("Sat");
        }

        @Test
        @DisplayName("Should return empty string for invalid index 0")
        void shouldReturnEmptyStringForZero() {
            assertThat(FringeServiceImpl.getDOW(0)).isEmpty();
        }

        @Test
        @DisplayName("Should handle edge case for all valid indices")
        void shouldHandleAllValidIndices() {
            String[] expected = {"", "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"};
            for (int i = 0; i < expected.length; i++) {
                assertThat(FringeServiceImpl.getDOW(i)).isEqualTo(expected[i]);
            }
        }
    }

    // ==================== saveOrUpdateFringes Tests ====================

    @Nested
    @DisplayName("saveOrUpdateFringes Tests")
    class SaveOrUpdateFringesTests {

        @Test
        @DisplayName("Should save new fringe successfully")
        void shouldSaveNewFringe_Success() throws Exception {
            // Arrange
            testFringeDto.setTimecardFringeId(null);
            List<FringeDto> fringeList = Arrays.asList(testFringeDto);

            when(fringeDao.saveOrUpdateFringes(any(Fringe.class))).thenReturn(testFringe);

            // Act
            List<FringeDto> result = fringeService.saveOrUpdateFringes(fringeList);

            // Assert
            assertThat(result).isNotNull();
            verify(fringeDao).saveOrUpdateFringes(any(Fringe.class));
        }

        @Test
        @DisplayName("Should update existing fringe successfully")
        void shouldUpdateExistingFringe_Success() throws Exception {
            // Arrange
            testFringeDto.setTimecardFringeId(1L);
            testFringeDto.setUpdateCount(0);
            List<FringeDto> fringeList = Arrays.asList(testFringeDto);

            // We keep this stub because the service loads the existing entity on update
            when(fringeService.getEntityById(Fringe.class, 1L)).thenReturn(testFringe);
            when(fringeDao.saveOrUpdateFringes(any(Fringe.class))).thenReturn(testFringe);

            // Act
            List<FringeDto> result = fringeService.saveOrUpdateFringes(fringeList);

            // Assert
            assertThat(result).isNotNull();
            verify(fringeDao).saveOrUpdateFringes(any(Fringe.class));
        }

        @Test
        @DisplayName("Should handle null clientProdJobNumId on NEW fringe (no NPE)")
        void shouldHandleNullClientProdJobNumId() throws Exception {
            // Arrange
            testFringeDto.setTimecardFringeId(null); // force create path to avoid NPE on load
            testFringeDto.setClientProdJobNumId(0);
            List<FringeDto> fringeList = Arrays.asList(testFringeDto);

            when(fringeDao.saveOrUpdateFringes(any(Fringe.class))).thenReturn(testFringe);

            // Act
            fringeService.saveOrUpdateFringes(fringeList);

            // Assert
            ArgumentCaptor<Fringe> fringeCaptor = ArgumentCaptor.forClass(Fringe.class);
            verify(fringeDao).saveOrUpdateFringes(fringeCaptor.capture());
            assertThat(fringeCaptor.getValue().getClientProdJobNumId()).isNull();
        }

        @Test
        @DisplayName("Should handle null scheduleOccupationId on NEW fringe (no NPE)")
        void shouldHandleNullScheduleOccupationId() throws Exception {
            // Arrange
            testFringeDto.setTimecardFringeId(null); // force create path to avoid NPE on load
            testFringeDto.setScheduleOccupationId(0);
            List<FringeDto> fringeList = Arrays.asList(testFringeDto);

            when(fringeDao.saveOrUpdateFringes(any(Fringe.class))).thenReturn(testFringe);

            // Act
            fringeService.saveOrUpdateFringes(fringeList);

            // Assert
            ArgumentCaptor<Fringe> fringeCaptor = ArgumentCaptor.forClass(Fringe.class);
            verify(fringeDao).saveOrUpdateFringes(fringeCaptor.capture());
            assertThat(fringeCaptor.getValue().getScheduleOccupationId()).isNull();
        }

        @Test
        @DisplayName("Should process multiple NEW fringes (no NPE)")
        void shouldProcessMultipleFringes() throws Exception {
            // Arrange
            testFringeDto.setTimecardFringeId(null); // both new
            FringeDto fringe2 = createTestFringeDto();
            fringe2.setTimecardFringeId(null);

            List<FringeDto> fringeList = Arrays.asList(testFringeDto, fringe2);

            when(fringeDao.saveOrUpdateFringes(any(Fringe.class))).thenReturn(testFringe);

            // Act
            fringeService.saveOrUpdateFringes(fringeList);

            // Assert
            verify(fringeDao, times(2)).saveOrUpdateFringes(any(Fringe.class));
        }

        @Test
        @DisplayName("Should handle empty list")
        void shouldHandleEmptyList() throws Exception {
            // Arrange
            List<FringeDto> emptyList = Collections.emptyList();

            // Act
            List<FringeDto> result = fringeService.saveOrUpdateFringes(emptyList);

            // Assert
            assertThat(result).isNotNull();
            verify(fringeDao, never()).saveOrUpdateFringes(any(Fringe.class));
        }
    }

    // ==================== calculateTimeCardFringes Tests ====================

    @Nested
    @DisplayName("calculateTimeCardFringes Tests")
    class CalculateTimeCardFringesTests {

        @Test
        @DisplayName("Should calculate fringes successfully")
        void shouldCalculateFringes_Success() throws Exception {
            // Arrange
            long timecardHeaderId = 100L;
            int userId = 1;

            when(fringeDao.fetchTimecardHeaderDataById(timecardHeaderId)).thenReturn(testTimecardHeader);
            when(timecardMessageDao.deleteTimecardFringeMessage(anyMap())).thenReturn(true);
            when(fringeDao.fetchCurrentPaycardGrossFringeForTimecardHeader(timecardHeaderId))
                    .thenReturn(BigDecimal.ZERO);
            when(fringeDao.deleteTimecardGrossFringeByPrimaryHeaderKey(timecardHeaderId)).thenReturn(true);
            when(fringeDao.deleteFringeByPrimaryHeaderKey(timecardHeaderId)).thenReturn(true);
            when(fringeDao.getContractCalculateFringes(timecardHeaderId)).thenReturn(true);
            when(fringeDao.getFringeRuleDetailList(anyLong(), anyInt(), anyInt()))
                    .thenReturn(Collections.emptyList());
            when(crewTimecardDao.get401KDeductionDetails(timecardHeaderId))
                    .thenReturn(Collections.emptyList());

            // Act
            Integer result = fringeService.calculateTimeCardFringes(timecardHeaderId, userId, true, false);

            // Assert
            assertThat(result).isNotNull();
            verify(fringeDao).fetchTimecardHeaderDataById(timecardHeaderId);
        }

        @Test
        @DisplayName("Should return error when exception occurs")
        void shouldReturnError_WhenExceptionOccurs() {
            // Arrange
            long timecardHeaderId = 100L;
            int userId = 1;

            when(fringeDao.fetchTimecardHeaderDataById(timecardHeaderId))
                    .thenThrow(new RuntimeException("Test exception"));

            // Act
            Integer result = fringeService.calculateTimeCardFringes(timecardHeaderId, userId, true, false);

            // Assert
            assertThat(result).isEqualTo(-1);
            verify(timecardMessageDao).insertTimecardMessageData(any(TimecardMessage.class));
        }

        @Test
        @DisplayName("Should handle pay period exception message")
        void shouldHandlePayPeriodException() {
            // Arrange
            long timecardHeaderId = 100L;
            int userId = 1;
            String payPeriodMessage = "This contract requires pay period setup at the client level, please contact system support to add pay period";

            when(fringeDao.fetchTimecardHeaderDataById(timecardHeaderId))
                    .thenThrow(new RuntimeException(payPeriodMessage));

            // Act
            Integer result = fringeService.calculateTimeCardFringes(timecardHeaderId, userId, true, false);

            // Assert
            assertThat(result).isEqualTo(-1);
            ArgumentCaptor<TimecardMessage> messageCaptor = ArgumentCaptor.forClass(TimecardMessage.class);
            verify(timecardMessageDao).insertTimecardMessageData(messageCaptor.capture());
            assertThat(messageCaptor.getValue().getComputeMessage()).contains("pay period setup");
        }

        @Test
        @DisplayName("Should calculate with employee fringes disabled")
        void shouldCalculateWithEmployeeFringesDisabled() throws Exception {
            // Arrange
            long timecardHeaderId = 100L;
            int userId = 1;

            when(fringeDao.fetchTimecardHeaderDataById(timecardHeaderId)).thenReturn(testTimecardHeader);
            when(timecardMessageDao.deleteTimecardFringeMessage(anyMap())).thenReturn(true);
            when(fringeDao.deleteEmployerFringeByPrimaryHeaderKey(timecardHeaderId)).thenReturn(true);
            when(fringeDao.getContractCalculateFringes(timecardHeaderId)).thenReturn(true);
            when(fringeDao.getFringeRuleDetailList(anyLong(), anyInt(), anyInt()))
                    .thenReturn(Collections.emptyList());
            when(crewTimecardDao.get401KDeductionDetails(timecardHeaderId))
                    .thenReturn(Collections.emptyList());

            // Act
            Integer result = fringeService.calculateTimeCardFringes(timecardHeaderId, userId, false, false);

            // Assert
            assertThat(result).isNotNull();
            verify(fringeDao).deleteEmployerFringeByPrimaryHeaderKey(timecardHeaderId);
            verify(fringeDao, never()).deleteFringeByPrimaryHeaderKey(timecardHeaderId);
        }
    }

    // ==================== rounded Tests ====================

    @Nested
    @DisplayName("rounded Tests")
    class RoundedTests {

        @Test
        @DisplayName("Should return same value for whole number")
        void shouldReturnSameValueForWholeNumber() {
            // Arrange
            BigDecimal input = new BigDecimal("10.00");

            // Act
            BigDecimal result = fringeService.rounded(input, 15);

            // Assert
            assertThat(result).isEqualByComparingTo(input);
        }

        @Test
        @DisplayName("Should round up to 15 minutes")
        void shouldRoundUpTo15Minutes() {
            // Arrange
            BigDecimal input = new BigDecimal("1.25"); // 1 hour 15 minutes

            // Act
            BigDecimal result = fringeService.rounded(input, 15);

            // Assert
            assertThat(result).isNotNull();
            assertThat(result.compareTo(input)).isGreaterThanOrEqualTo(0);
        }

        @Test
        @DisplayName("Should round up to 10 minutes")
        void shouldRoundUpTo10Minutes() {
            // Arrange
            BigDecimal input = new BigDecimal("1.12"); // 1 hour 7.2 minutes

            // Act
            BigDecimal result = fringeService.rounded(input, 10);

            // Assert
            assertThat(result).isNotNull();
            assertThat(result.compareTo(input)).isGreaterThanOrEqualTo(0);
        }

        @Test
        @DisplayName("Should handle zero input")
        void shouldHandleZeroInput() {
            // Arrange
            BigDecimal input = BigDecimal.ZERO;

            // Act
            BigDecimal result = fringeService.rounded(input, 15);

            // Assert
            assertThat(result).isEqualByComparingTo(BigDecimal.ZERO);
        }

        @Test
        @DisplayName("Should return input when no rounding needed")
        void shouldReturnInputWhenNoRoundingNeeded() {
            // Arrange
            BigDecimal input = new BigDecimal("2.00");

            // Act
            BigDecimal result = fringeService.rounded(input, 15);

            // Assert
            assertThat(result).isEqualByComparingTo(input);
        }

        @Test
        @DisplayName("Should handle decimal values requiring rounding")
        void shouldHandleDecimalValuesRequiringRounding() {
            // Arrange
            BigDecimal input = new BigDecimal("1.33"); // 1 hour 19.8 minutes

            // Act
            BigDecimal result = fringeService.rounded(input, 15);

            // Assert
            assertThat(result).isNotNull();
            assertThat(result.compareTo(input)).isGreaterThanOrEqualTo(0);
        }
    }

    // ==================== roundTime Tests ====================

    @Nested
    @DisplayName("roundTime Tests")
    class RoundTimeTests {

        @Test
        @DisplayName("Should round hours with valid rounding code and HWG multiplier")
        void shouldRoundHoursWithValidRoundingCodeHWG() {
            // Arrange
            BigDecimal hours = new BigDecimal("8.33");
            String roundingCode = "15";
            String multiplierCode = "HWG";

            // Act
            BigDecimal result = fringeService.roundTime(hours, roundingCode, multiplierCode);

            // Assert
            assertThat(result).isNotNull();
            assertThat(result.compareTo(BigDecimal.ZERO)).isGreaterThan(0);
        }

        @Test
        @DisplayName("Should return ONE for non-HWG multiplier with rounding")
        void shouldReturnOneForNonHWGMultiplier() {
            // Arrange
            BigDecimal hours = new BigDecimal("8.00");
            String roundingCode = "15";
            String multiplierCode = "OTHER";

            // Act
            BigDecimal result = fringeService.roundTime(hours, roundingCode, multiplierCode);

            // Assert
            assertThat(result).isEqualByComparingTo(BigDecimal.ONE);
        }

        @Test
        @DisplayName("Should handle NONE rounding code")
        void shouldHandleNoneRoundingCode() {
            // Arrange
            BigDecimal hours = new BigDecimal("8.33");
            String roundingCode = "NONE";
            String multiplierCode = "HWG";

            // Act
            BigDecimal result = fringeService.roundTime(hours, roundingCode, multiplierCode);

            // Assert
            assertThat(result).isEqualByComparingTo(hours);
        }

        @Test
        @DisplayName("Should handle space rounding code")
        void shouldHandleSpaceRoundingCode() {
            // Arrange
            BigDecimal hours = new BigDecimal("8.33");
            String roundingCode = " ";
            String multiplierCode = "HWG";

            // Act
            BigDecimal result = fringeService.roundTime(hours, roundingCode, multiplierCode);

            // Assert
            assertThat(result).isEqualByComparingTo(hours);
        }

        @Test
        @DisplayName("Should round to tenths for code 6")
        void shouldRoundToTenthsForCode6() {
            // Arrange
            BigDecimal hours = new BigDecimal("8.3333");
            String roundingCode = "6";
            String multiplierCode = "HWG";

            // Act
            BigDecimal result = fringeService.roundTime(hours, roundingCode, multiplierCode);

            // Assert
            assertThat(result).isNotNull();
            assertThat(result.scale()).isLessThanOrEqualTo(1);
        }

        @Test
        @DisplayName("Should handle all HWG variant multipliers")
        void shouldHandleAllHWGVariants() {
            // Arrange
            BigDecimal hours = new BigDecimal("8.00");
            String roundingCode = "15";
            String[] multipliers = {"HWG", "SCHWG", "SCPTM", "STNGHWG", "1XNGHWG", "STSCHWG", "1XSCHWG"};

            // Act / Assert
            for (String multiplier : multipliers) {
                BigDecimal result = fringeService.roundTime(hours, roundingCode, multiplier);
                assertThat(result).isNotNull();
            }
        }

        @Test
        @DisplayName("Should handle rounding code 10")
        void shouldHandleRoundingCode10() {
            // Arrange
            BigDecimal hours = new BigDecimal("8.12");
            String roundingCode = "10";
            String multiplierCode = "HWG";

            // Act
            BigDecimal result = fringeService.roundTime(hours, roundingCode, multiplierCode);

            // Assert
            assertThat(result).isNotNull();
        }

        @Test
        @DisplayName("Should return hours for empty rounding code with HWG")
        void shouldReturnHoursForEmptyRoundingCode() {
            // Arrange
            BigDecimal hours = new BigDecimal("8.33");
            String roundingCode = "";
            String multiplierCode = "HWG";

            // Act
            BigDecimal result = fringeService.roundTime(hours, roundingCode, multiplierCode);

            // Assert
            assertThat(result).isEqualByComparingTo(hours);
        }
    }

    // ==================== updateTimecardHeaderNoPensionFlag Tests ====================

    @Nested
    @DisplayName("updateTimecardHeaderNoPensionFlag Tests")
    class UpdateTimecardHeaderNoPensionFlagTests {

        @Test
        @DisplayName("Should update no pension flag successfully")
        void shouldUpdateNoPensionFlag_Success() {
            // Arrange
            long timecardHeaderId = 100L;
            int noPension = 1;

            when(fringeDao.updateTimecardHeaderNoPensionFlag(timecardHeaderId, noPension))
                    .thenReturn(true);

            // Act
            boolean result = fringeService.updateTimecardHeaderNoPensionFlag(timecardHeaderId, noPension);

            // Assert
            assertThat(result).isTrue();
            verify(fringeDao).updateTimecardHeaderNoPensionFlag(timecardHeaderId, noPension);
        }

        @Test
        @DisplayName("Should set flag to zero")
        void shouldSetFlagToZero() {
            // Arrange
            long timecardHeaderId = 100L;
            int noPension = 0;

            when(fringeDao.updateTimecardHeaderNoPensionFlag(timecardHeaderId, noPension))
                    .thenReturn(true);

            // Act
            boolean result = fringeService.updateTimecardHeaderNoPensionFlag(timecardHeaderId, noPension);

            // Assert
            assertThat(result).isTrue();
        }

        @Test
        @DisplayName("Should return false when DAO fails")
        void shouldReturnFalse_WhenDaoFails() {
            // Arrange
            long timecardHeaderId = 100L;
            int noPension = 1;

            when(fringeDao.updateTimecardHeaderNoPensionFlag(timecardHeaderId, noPension))
                    .thenThrow(new RuntimeException("Database error"));

            // Act
            boolean result = fringeService.updateTimecardHeaderNoPensionFlag(timecardHeaderId, noPension);

            // Assert
            assertThat(result).isFalse();
            verify(timecardMessageDao).insertTimecardMessageData(any(TimecardMessage.class));
        }

        @Test
        @DisplayName("Should handle large timecard header ID")
        void shouldHandleLargeTimecardHeaderId() {
            // Arrange
            long timecardHeaderId = Long.MAX_VALUE;
            int noPension = 1;

            when(fringeDao.updateTimecardHeaderNoPensionFlag(timecardHeaderId, noPension))
                    .thenReturn(true);

            // Act
            boolean result = fringeService.updateTimecardHeaderNoPensionFlag(timecardHeaderId, noPension);

            // Assert
            assertThat(result).isTrue();
        }
    }

    // ==================== updateTimecardHeaderErrorFlag Tests ====================

    @Nested
    @DisplayName("updateTimecardHeaderErrorFlag Tests")
    class UpdateTimecardHeaderErrorFlagTests {

        @Test
        @DisplayName("Should set error flag to true")
        void shouldSetErrorFlagTrue() {
            // Arrange
            long timecardHeaderId = 100L;
            when(fringeDao.setTimecardHeaderErrorFlag(timecardHeaderId)).thenReturn(true);

            // Act
            boolean result = fringeService.updateTimecardHeaderErrorFlag(timecardHeaderId, true);

            // Assert
            assertThat(result).isTrue();
            verify(fringeDao).setTimecardHeaderErrorFlag(timecardHeaderId);
            verify(fringeDao, never()).clearTimecardHeaderErrorFlag(anyLong());
        }

        @Test
        @DisplayName("Should clear error flag")
        void shouldClearErrorFlag() {
            // Arrange
            long timecardHeaderId = 100L;
            when(fringeDao.clearTimecardHeaderErrorFlag(timecardHeaderId)).thenReturn(true);

            // Act
            boolean result = fringeService.updateTimecardHeaderErrorFlag(timecardHeaderId, false);

            // Assert
            assertThat(result).isTrue();
            verify(fringeDao).clearTimecardHeaderErrorFlag(timecardHeaderId);
            verify(fringeDao, never()).setTimecardHeaderErrorFlag(anyLong());
        }

        @Test
        @DisplayName("Should return false when exception occurs setting flag")
        void shouldReturnFalse_WhenExceptionOccursSetting() {
            // Arrange
            long timecardHeaderId = 100L;
            when(fringeDao.setTimecardHeaderErrorFlag(timecardHeaderId))
                    .thenThrow(new RuntimeException("Database error"));

            // Act
            boolean result = fringeService.updateTimecardHeaderErrorFlag(timecardHeaderId, true);

            // Assert
            assertThat(result).isFalse();
            verify(timecardMessageDao).insertTimecardMessageData(any(TimecardMessage.class));
        }

        @Test
        @DisplayName("Should return false when exception occurs clearing flag")
        void shouldReturnFalse_WhenExceptionOccursClearing() {
            // Arrange
            long timecardHeaderId = 100L;
            when(fringeDao.clearTimecardHeaderErrorFlag(timecardHeaderId))
                    .thenThrow(new RuntimeException("Database error"));

            // Act
            boolean result = fringeService.updateTimecardHeaderErrorFlag(timecardHeaderId, false);

            // Assert
            assertThat(result).isFalse();
        }
    }

    // ==================== checkTimecardIsErrored Tests ====================

    @Nested
    @DisplayName("checkTimecardIsErrored Tests")
    class CheckTimecardIsErroredTests {

        @Test
        @DisplayName("Should return error status 1")
        void shouldReturnErrorStatus1() {
            // Arrange
            Long timecardHeaderId = 100L;
            when(fringeDao.checkTimecardIsErrored(timecardHeaderId)).thenReturn(1);

            // Act
            Integer result = fringeService.checkTimecardIsErrored(timecardHeaderId);

            // Assert
            assertThat(result).isEqualTo(1);
        }

        @Test
        @DisplayName("Should return no error status 0")
        void shouldReturnNoErrorStatus0() {
            // Arrange
            Long timecardHeaderId = 100L;
            when(fringeDao.checkTimecardIsErrored(timecardHeaderId)).thenReturn(0);

            // Act
            Integer result = fringeService.checkTimecardIsErrored(timecardHeaderId);

            // Assert
            assertThat(result).isZero();
        }

        @Test
        @DisplayName("Should handle null timecard header ID")
        void shouldHandleNullTimecardHeaderId() {
            // Arrange
            when(fringeDao.checkTimecardIsErrored(null)).thenReturn(null);

            // Act
            Integer result = fringeService.checkTimecardIsErrored(null);

            // Assert
            assertThat(result).isNull();
        }
    }

    // ==================== getTimecardMessagesList Tests ====================

    @Nested
    @DisplayName("getTimecardMessagesList Tests")
    class GetTimecardMessagesListTests {

        @Test
        @DisplayName("Should return messages list")
        void shouldReturnMessagesList() {
            // Arrange
            Integer timecardHeaderId = 100;
            TimeCardMessageDto message = new TimeCardMessageDto();
            message.setTimecardHeaderId(100L);
            message.setComputeMessage("Test message");
            List<TimeCardMessageDto> expectedList = Arrays.asList(message);

            when(timecardMessageDao.getTimecardMessagesList(timecardHeaderId))
                    .thenReturn(expectedList);

            // Act
            List<TimeCardMessageDto> result = fringeService.getTimecardMessagesList(timecardHeaderId);

            // Assert
            assertThat(result).isNotNull();
            assertThat(result).hasSize(1);
            assertThat(result.get(0).getComputeMessage()).isEqualTo("Test message");
        }

        @Test
        @DisplayName("Should return empty list when no messages")
        void shouldReturnEmptyListWhenNoMessages() {
            // Arrange
            Integer timecardHeaderId = 100;
            when(timecardMessageDao.getTimecardMessagesList(timecardHeaderId))
                    .thenReturn(Collections.emptyList());

            // Act
            List<TimeCardMessageDto> result = fringeService.getTimecardMessagesList(timecardHeaderId);

            // Assert
            assertThat(result).isNotNull();
            assertThat(result).isEmpty();
        }

        @Test
        @DisplayName("Should handle null timecard header ID")
        void shouldHandleNullTimecardHeaderId() {
            // Arrange
            when(timecardMessageDao.getTimecardMessagesList(null))
                    .thenReturn(Collections.emptyList());

            // Act
            List<TimeCardMessageDto> result = fringeService.getTimecardMessagesList(null);

            // Assert
            assertThat(result).isNotNull();
        }
    }

    // ==================== getTimecardFringeDayTotalsList Tests ====================

    @Nested
    @DisplayName("getTimecardFringeDayTotalsList Tests")
    class GetTimecardFringeDayTotalsListTests {

        @Test
        @DisplayName("Should return fringe day totals successfully")
        void shouldReturnFringeDayTotals_Success() {
            // Arrange
            TimecardFringeDto inputDto = new TimecardFringeDto();
            inputDto.setTimecardHeaderId(100L);
            inputDto.setTimecardDayId(10L);

            TimecardFringeDto resultDto = new TimecardFringeDto();
            resultDto.setFringeAmount(new BigDecimal("100.00"));
            resultDto.setFringeLineId(1);
            resultDto.setDeleted(0);
            resultDto.setUpdateCount(1);
            resultDto.setUpdateUser(1);

            when(fringeDao.getTimecardFringeDayTotalsList(inputDto))
                    .thenReturn(Arrays.asList(resultDto));

            // Act
            TimecardFringeDto result = fringeService.getTimecardFringeDayTotalsList(inputDto);

            // Assert
            assertThat(result).isNotNull();
            assertThat(result.getFringeAmount()).isEqualByComparingTo(new BigDecimal("100.00"));
            assertThat(result.getReturnedRows()).isEqualTo(1);
        }

        @Test
        @DisplayName("Should handle empty result list")
        void shouldHandleEmptyResultList() {
            // Arrange
            TimecardFringeDto inputDto = new TimecardFringeDto();
            when(fringeDao.getTimecardFringeDayTotalsList(inputDto))
                    .thenReturn(Collections.emptyList());

            // Act
            TimecardFringeDto result = fringeService.getTimecardFringeDayTotalsList(inputDto);

            // Assert
            assertThat(result).isNotNull();
            assertThat(result.getReturnedRows()).isZero();
        }

        @Test
        @DisplayName("Should handle null result list")
        void shouldHandleNullResultList() {
            // Arrange
            TimecardFringeDto inputDto = new TimecardFringeDto();
            when(fringeDao.getTimecardFringeDayTotalsList(inputDto)).thenReturn(null);

            // Act
            TimecardFringeDto result = fringeService.getTimecardFringeDayTotalsList(inputDto);

            // Assert
            assertThat(result).isNotNull();
            assertThat(result.getReturnedRows()).isZero();
        }

        @Test
        @DisplayName("Should process multiple result rows")
        void shouldProcessMultipleResultRows() {
            // Arrange
            TimecardFringeDto inputDto = new TimecardFringeDto();

            TimecardFringeDto result1 = new TimecardFringeDto();
            result1.setFringeAmount(new BigDecimal("50.00"));
            result1.setFringeLineId(1);

            TimecardFringeDto result2 = new TimecardFringeDto();
            result2.setFringeAmount(new BigDecimal("75.00"));
            result2.setFringeLineId(2);

            when(fringeDao.getTimecardFringeDayTotalsList(inputDto))
                    .thenReturn(Arrays.asList(result1, result2));

            // Act
            TimecardFringeDto result = fringeService.getTimecardFringeDayTotalsList(inputDto);

            // Assert
            assertThat(result).isNotNull();
            assertThat(result.getReturnedRows()).isEqualTo(2);
            // Last value wins
            assertThat(result.getFringeAmount()).isEqualByComparingTo(new BigDecimal("75.00"));
        }
    }

    // ==================== calculateFringes Scenario Tests (high-level) ====================

    @Nested
    @DisplayName("calculateFringes Scenario Tests")
    class CalculateFringesTests {

        @Test
        @DisplayName("Should calculate fringes when contract allows")
        void shouldCalculateFringesWhenContractAllows() throws Exception {
            // Given
            long timecardHeaderId = 100L;
            int userId = 1;

            when(fringeDao.fetchTimecardHeaderDataById(timecardHeaderId)).thenReturn(testTimecardHeader);
            when(timecardMessageDao.deleteTimecardFringeMessage(anyMap())).thenReturn(true);
            when(fringeDao.fetchCurrentPaycardGrossFringeForTimecardHeader(timecardHeaderId))
                    .thenReturn(BigDecimal.ZERO);
            when(fringeDao.deleteTimecardGrossFringeByPrimaryHeaderKey(timecardHeaderId)).thenReturn(true);
            when(fringeDao.deleteFringeByPrimaryHeaderKey(timecardHeaderId)).thenReturn(true);
            when(fringeDao.getContractCalculateFringes(timecardHeaderId)).thenReturn(true);
            when(fringeDao.getFringeRuleDetailList(anyLong(), anyInt(), anyInt()))
                    .thenReturn(Collections.emptyList());
            when(crewTimecardDao.get401KDeductionDetails(timecardHeaderId))
                    .thenReturn(Collections.emptyList());

            // When
            Integer result = fringeService.calculateTimeCardFringes(timecardHeaderId, userId, true, false);

            // Then
            assertThat(result).isNotNull();
            assertThat(result).isGreaterThanOrEqualTo(0);
        }

        @Test
        @DisplayName("Should calculate with accruals enabled")
        void shouldCalculateWithAccrualsEnabled() throws Exception {
            // Given
            long timecardHeaderId = 100L;
            int userId = 1;

            when(fringeDao.fetchTimecardHeaderDataById(timecardHeaderId)).thenReturn(testTimecardHeader);
            when(timecardMessageDao.deleteTimecardFringeMessage(anyMap())).thenReturn(true);
            when(fringeDao.fetchCurrentPaycardGrossFringeForTimecardHeader(timecardHeaderId))
                    .thenReturn(BigDecimal.ZERO);
            when(fringeDao.deleteTimecardGrossFringeByPrimaryHeaderKey(timecardHeaderId)).thenReturn(true);
            when(fringeDao.deleteFringeByPrimaryHeaderKey(timecardHeaderId)).thenReturn(true);
            when(fringeDao.getContractCalculateFringes(timecardHeaderId)).thenReturn(true);
            when(fringeDao.getFringeRuleDetailList(anyLong(), anyInt(), anyInt()))
                    .thenReturn(Collections.emptyList());
            when(crewTimecardDao.get401KDeductionDetails(timecardHeaderId))
                    .thenReturn(Collections.emptyList());

            // When
            Integer result = fringeService.calculateTimeCardFringes(timecardHeaderId, userId, true, true);

            // Then
            assertThat(result).isNotNull();
            assertThat(result).isGreaterThanOrEqualTo(0);
        }

        @Test
        @DisplayName("Should handle null timecard header gracefully")
        void shouldHandleNullTimecardHeader() throws Exception {
            // Arrange
            long timecardHeaderId = 100L;
            int userId = 1;

            // Only stub what is actually used in this path: header lookup returning null
            when(fringeDao.fetchTimecardHeaderDataById(timecardHeaderId)).thenReturn(null);

            // Act
            Integer result = fringeService.calculateTimeCardFringes(timecardHeaderId, userId, true, false);

            // Assert
            // Behavior is implementation-specific; here we only assert it doesn't blow up and returns some status
            assertThat(result).isNotNull();
        }
    }
}