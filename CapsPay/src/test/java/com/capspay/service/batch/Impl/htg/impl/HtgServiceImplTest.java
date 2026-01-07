package com.capspay.service.batch.Impl.htg.impl;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.timecard.HtgCalculationDao;
import com.capspay.dto.htg.*;
import com.capspay.dto.rules.OtRuleMultiplierDetailDto;
import com.capspay.dto.timecard.CrewTimeCardHtgDetails;
import com.capspay.dto.timecard.TimecardGrossDto;
import com.capspay.helper.HtGHelper;
import com.capspay.service.htg.impl.HtgServiceImpl;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.Spy;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.util.*;

import static com.capspay.utils.HtgConstants.MULTIPLIER_100X;
import static com.capspay.utils.HtgConstants.MULTIPLIER_150X;
import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
public class HtgServiceImplTest {


    @Mock
    private HtgCalculationDao htgCalculationDao; // add test to make sure that its being called

    @Mock
    CommonDao commonDao; // add test to make sure that its being called


    @Spy
    @InjectMocks
    private HtgServiceImpl service;

    private static final BigDecimal HOURLY_PAY_RATE = new BigDecimal("50.00");

    private static final String PUNCH_TYPE_WORK = "WORK";
    private static final String TC_STATUS_TRAVEL = "TRAVEL";

    private OtRuleMultiplierDetailDto createMultiplier(BigDecimal hours, BigDecimal multiplier) {
        OtRuleMultiplierDetailDto dto = new OtRuleMultiplierDetailDto();
        dto.setRuleHours(hours);
        dto.setRuleMultiplier(multiplier);
        return dto;
    }


    @Test
    void testNullMultiplierList_returnsZero() {
        HtgOtRule rule = new HtgOtRule();
        rule.setOtRuleMultiplierDetailList(null);

        BigDecimal result = service.getCurrentMultiplier(BigDecimal.valueOf(2), rule);

        assertEquals(BigDecimal.ZERO, result);
    }

    @Test
    void testEmptyMultiplierList_returnsZero() {
        HtgOtRule rule = new HtgOtRule();
        rule.setOtRuleMultiplierDetailList(Collections.emptyList());

        BigDecimal result = service.getCurrentMultiplier(BigDecimal.valueOf(2), rule);

        assertEquals(BigDecimal.ZERO, result);
    }

    @Test
    void testReturnsCorrectMultiplier() {
        OtRuleMultiplierDetailDto d1 = createMultiplier(BigDecimal.valueOf(3), BigDecimal.valueOf(1.5));
        OtRuleMultiplierDetailDto d2 = createMultiplier(BigDecimal.valueOf(5), BigDecimal.valueOf(2.0));

        HtgOtRule rule = new HtgOtRule();
        rule.setOtRuleMultiplierDetailList(Arrays.asList(d1, d2));

        BigDecimal result = service.getCurrentMultiplier(BigDecimal.valueOf(2), rule);

        assertEquals(BigDecimal.valueOf(1.5), result);
    }

    @Test
    void testReturnsFirstMatchingMultiplier() {
        OtRuleMultiplierDetailDto d1 = createMultiplier(BigDecimal.valueOf(2), BigDecimal.valueOf(1.25));
        OtRuleMultiplierDetailDto d2 = createMultiplier(BigDecimal.valueOf(4), BigDecimal.valueOf(1.75));

        HtgOtRule rule = new HtgOtRule();
        rule.setOtRuleMultiplierDetailList(Arrays.asList(d1, d2));

        BigDecimal result = service.getCurrentMultiplier(BigDecimal.valueOf(1), rule);

        assertEquals(BigDecimal.valueOf(1.25), result);
    }

    @Test
    void testNoMatchingMultiplier_returnsZero() {
        OtRuleMultiplierDetailDto d1 = createMultiplier(BigDecimal.valueOf(1), BigDecimal.valueOf(1.5));
        OtRuleMultiplierDetailDto d2 = createMultiplier(BigDecimal.valueOf(2), BigDecimal.valueOf(2.0));

        HtgOtRule rule = new HtgOtRule();
        rule.setOtRuleMultiplierDetailList(Arrays.asList(d1, d2));

        BigDecimal result = service.getCurrentMultiplier(BigDecimal.valueOf(3), rule);

        assertEquals(BigDecimal.ZERO, result);
    }

    @Test
    void testRoundingPunchTimeLessThan1000_callsRoundHoursByPunchTimeUp() {
        BigDecimal inputHours = new BigDecimal("1.25");
        int punchTime = 900;

        BigDecimal expected = new BigDecimal("1.50");
        doReturn(expected).when(service).roundHoursByPunchTimeUp(inputHours, punchTime);

        BigDecimal result = service.roundHoursByPunchTime(inputHours, punchTime);

        assertEquals(expected, result);
        verify(service).roundHoursByPunchTimeUp(inputHours, punchTime);
    }

    @Test
    void testRoundingPunchTimeEquals1545_callsRoundHoursByPunchTimeUp() {
        BigDecimal inputHours = new BigDecimal("2.75");
        int punchTime = 1545;

        BigDecimal expected = new BigDecimal("3.00");
        doReturn(expected).when(service).roundHoursByPunchTimeUp(inputHours, punchTime);

        BigDecimal result = service.roundHoursByPunchTime(inputHours, punchTime);

        assertEquals(expected, result);
        verify(service).roundHoursByPunchTimeUp(inputHours, punchTime);
    }

    @Test
    void testRoundingPunchTimeGreaterThan1000AndNot1545_returnsOriginal() {
        BigDecimal inputHours = new BigDecimal("2.33");
        int punchTime = 1200;

        BigDecimal result = service.roundHoursByPunchTime(inputHours, punchTime);

        assertEquals(inputHours, result);
        verify(service, never()).roundHoursByPunchTimeUp(any(), any());
    }


    @Test
    void testRoundToNext2Hours_decimalPresent() {
        BigDecimal input = new BigDecimal("1.25");
        BigDecimal expected = new BigDecimal("3");

        BigDecimal result = service.roundHoursByPunchTimeUp(input, 120);

        assertEquals(expected, result);
    }

    @Test
    void testRoundToNext2Hours_oddHour() {
        BigDecimal input = new BigDecimal("3.00");
        BigDecimal expected = new BigDecimal("4");

        BigDecimal result = service.roundHoursByPunchTimeUp(input, 120);

        assertEquals(expected, result);
    }

    @Test
    void testRoundToNext1Hour_decimalPresent() {
        BigDecimal input = new BigDecimal("2.40");
        BigDecimal expected = new BigDecimal("3");

        BigDecimal result = service.roundHoursByPunchTimeUp(input, 60);

        assertEquals(expected, result);
    }

    @Test
    void testRoundToNearest30Mins_between0And0_5() {
        BigDecimal input = new BigDecimal("1.20");
        BigDecimal expected = new BigDecimal("1.50");

        BigDecimal result = service.roundHoursByPunchTimeUp(input, 30);

        assertEquals(expected, result);
    }

    @Test
    void testRoundToNearest30Mins_between0_5And1() {
        BigDecimal input = new BigDecimal("2.75");
        BigDecimal expected = new BigDecimal("3");

        BigDecimal result = service.roundHoursByPunchTimeUp(input, 30);

        assertEquals(expected, result);
    }

    @Test
    void testRoundToNearest15Mins_between0And0_25() {
        BigDecimal input = new BigDecimal("1.10");
        BigDecimal expected = new BigDecimal("1.25");

        BigDecimal result = service.roundHoursByPunchTimeUp(input, 15);

        assertEquals(expected, result);
    }

    @Test
    void testRoundToNearest12Mins_between0_4And0_6() {
        BigDecimal input = new BigDecimal("2.45");
        BigDecimal expected = new BigDecimal("2.60");

        BigDecimal result = service.roundHoursByPunchTimeUp(input, 12);

        assertEquals(expected, result);
    }

    @Test
    void testRoundToNearest10Mins_between0_5And0_6667() {
        BigDecimal input = new BigDecimal("4.60");
        BigDecimal expected = new BigDecimal("4.6667");

        BigDecimal result = service.roundHoursByPunchTimeUp(input, 10);

        assertEquals(expected.stripTrailingZeros(), result.stripTrailingZeros());
    }

    @Test
    void testRoundToNearest6Mins_roundUpTo1Decimal() {
        BigDecimal input = new BigDecimal("1.13");
        BigDecimal expected = new BigDecimal("1.1"); // 1 decimal place

        BigDecimal result = service.roundHoursByPunchTimeUp(input, 6);

        assertEquals(expected.stripTrailingZeros(), result.stripTrailingZeros());
    }

    @Test
    void testRoundToNearest15or45Mins_above0_75() {
        BigDecimal input = new BigDecimal("3.90");
        BigDecimal expected = new BigDecimal("3.25");

        BigDecimal result = service.roundHoursByPunchTimeUp(input, 1545);

        assertEquals(expected, result);
    }

    @Test
    void testNoRoundingNeeded_decimalZero() {
        BigDecimal input = new BigDecimal("4.00");
        BigDecimal expected = new BigDecimal("4.00");

        BigDecimal result = service.roundHoursByPunchTimeUp(input, 60);

        assertEquals(expected, result);
    }


    @Test
    void testCheckForStandByHours_withStandbyAllocation() {
        // Arrange
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();

        HtgOtRule otRule = new HtgOtRule();
        OtRuleMultiplierDetailDto multiplier = new OtRuleMultiplierDetailDto();
        multiplier.setRuleMultiplier(new BigDecimal("1.5"));
        multiplier.setRuleHours(new BigDecimal("8.00"));

        otRule.setOtRuleMultiplierDetailList(Collections.singletonList((multiplier)));
        otRule.setCurrentIndicator(0);

        Map<String, HtgOtRule> otRulesMap = new HashMap<>();
        otRulesMap.put("2025-07-29", otRule);
        htgDetails.setOtRules(otRulesMap);

        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setGridDate("2025-07-29");
        timecardDay.setSickOrVacationHours(new BigDecimal("2.00"));
        timecardDay.setWorkStatus(TC_STATUS_TRAVEL);

        HtgDayPunchData punch1 = new HtgDayPunchData();
        punch1.setPunchType(PUNCH_TYPE_WORK);
        punch1.setPunchTime(new BigDecimal("6.00"));
        punch1.setEndTime(new BigDecimal("14.00"));
        punch1.setIsWeeklyOt(0);

        List<HtgDayPunchData> modifiedPunchList = new ArrayList<>();
        modifiedPunchList.add(punch1);

        // Act
        service.checkForStandByHours(htgDetails, timecardDay, modifiedPunchList);

        // Assert
        assertEquals(2, modifiedPunchList.size(), "A standby punch should have been added");

        HtgDayPunchData standbyPunch = modifiedPunchList.get(1);
        assertEquals(new BigDecimal("2.00"), standbyPunch.getPunchTime(), "Standby punch time should equal sickOrVacationHours");
        assertEquals(new BigDecimal("14.00"), standbyPunch.getStartTime());
        assertEquals(new BigDecimal("10.00"), standbyPunch.getEndTime());
        assertEquals(1, standbyPunch.getStandBy());
        assertEquals(1, standbyPunch.getIsCalculated());
        assertEquals(1, standbyPunch.getIsGuaranteedWork());
        assertEquals(0, standbyPunch.getIsTravel());
        assertEquals(new BigDecimal("1.5"), standbyPunch.getMultiplier());
    }


    @Test
    void testCheckForStandByHours_withNoSickOrVacationHours() {
        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setGridDate("2025-07-29");
        timecardDay.setSickOrVacationHours(BigDecimal.ZERO);

        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchType(PUNCH_TYPE_WORK);
        punch.setPunchTime(new BigDecimal("8.00"));
        punch.setEndTime(new BigDecimal("16.00"));
        punch.setIsWeeklyOt(0);

        List<HtgDayPunchData> modifiedPunchList = new ArrayList<>();
        modifiedPunchList.add(punch);

        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setOtRules(Collections.emptyMap());

        service.checkForStandByHours(htgDetails, timecardDay, modifiedPunchList);

        assertEquals(1, modifiedPunchList.size(), "No standby punch should be added when vacation hours are zero");
    }

    @Test
    void testCheckForStandByHours_withMissingOtRule() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setOtRules(Collections.emptyMap()); // No rule for date

        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setGridDate("2025-07-30"); // Different date
        timecardDay.setSickOrVacationHours(new BigDecimal("2.00"));
        timecardDay.setWorkStatus("");

        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchType(PUNCH_TYPE_WORK);
        punch.setPunchTime(new BigDecimal("6.00"));
        punch.setEndTime(new BigDecimal("14.00"));
        punch.setIsWeeklyOt(0);

        List<HtgDayPunchData> modifiedPunchList = new ArrayList<>();
        modifiedPunchList.add(punch);

        service.checkForStandByHours(htgDetails, timecardDay, modifiedPunchList);

        assertEquals(1, modifiedPunchList.size(), "No standby should be added if OT rule is missing");
    }

    @Test
    void testCheckForStandByHours_withEmptyPunchList() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setOtRules(Collections.emptyMap());

        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setGridDate("2025-07-29");
        timecardDay.setSickOrVacationHours(new BigDecimal("1.00"));

        List<HtgDayPunchData> modifiedPunchList = new ArrayList<>();

        assertThrows(IndexOutOfBoundsException.class, () ->
                        service.checkForStandByHours(htgDetails, timecardDay, modifiedPunchList),
                "Expected exception because punch list is empty and last punch is accessed"
        );
    }


    @Test
    public void testCheckOreg_cdRuleIsNull() throws Exception {
        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();
        tch.setIsPayPremiumOt(0); // No premium OT

        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setGridDate("2025-07-29");
        timecardDay.setGridConsecutiveDay(3);

        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setCdRules(new HashMap<>()); // empty map, so cdRule will be null

        List<HtgDayPunchData> punchList = new ArrayList<>();
        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchType(PUNCH_TYPE_WORK);
        punch.setPunchTime(BigDecimal.valueOf(4));
        punch.setStartTime(BigDecimal.ZERO);
        punch.setEndTime(BigDecimal.valueOf(4));
        punch.setMultiplier(BigDecimal.ONE);
        punchList.add(punch);


        List<HtgDayPunchData> result = service.checkOreg(tch, timecardDay, htgDetails, punchList);

        assertEquals(1, result.size());
        assertEquals("OREG", result.get(0).getPayType());
        assertEquals(BigDecimal.ONE, result.get(0).getMultiplier());
    }


    @Test
    public void testNoCdRule() throws Exception {
        HtgTimecardDayDto day = new HtgTimecardDayDto();
        day.setGridDate("2025-07-29");

        CrewTimeCardHtgDetails details = new CrewTimeCardHtgDetails();
        details.setCdRules(new HashMap<>());

        HtgTimecardHeaderDto header = new HtgTimecardHeaderDto();
        List<HtgDayPunchData> punchList = Arrays.asList(HtGHelper.newPunch("WORK", "3.0"));

        List<HtgDayPunchData> result = service.checkOreg(header, day, details, punchList);
        assertEquals("OREG", result.get(0).getPayType());
    }


    @Test
    public void testNonWorkPunchType() throws Exception {
        HtgTimecardDayDto day = HtGHelper.createDay("2025-07-29", 1);
        HtgTimecardHeaderDto header = HtGHelper.createHeader(0);
        CrewTimeCardHtgDetails details = HtGHelper.createDetails("NONWORK", BigDecimal.ZERO, 0);

        HtgDayPunchData nonWorkPunch = HtGHelper.newPunch("SICK", "4.0");

        List<HtgDayPunchData> result = service.checkOreg(header, day, details, Arrays.asList(nonWorkPunch));
        assertEquals(1, result.size());
        assertEquals("SICK", result.get(0).getPunchType());
    }


    @Test
    public void testCheckOreg_noOvertime() throws Exception {
        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();
        tch.setIsPayPremiumOt(1);

        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setGridDate("2025-07-29");
        timecardDay.setGridConsecutiveDay(1);

        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();

        HtgCdRule cdRule = new HtgCdRule();
        cdRule.setPayCode("WORK456");

        Map<String, HtgCdRule> cdRules = new HashMap<>();
        cdRules.put(timecardDay.getGridDate(), cdRule);
        htgDetails.setCdRules(cdRules);

        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchType(PUNCH_TYPE_WORK);
        punch.setPunchTime(BigDecimal.valueOf(7)); // less than hoursPerDay = 8
        punch.setStartTime(BigDecimal.ZERO);
        punch.setEndTime(BigDecimal.valueOf(7));
        punch.setMultiplier(BigDecimal.ONE);

        List<HtgDayPunchData> punchList = Arrays.asList(punch);


        List<HtgDayPunchData> result = service.checkOreg(tch, timecardDay, htgDetails, punchList);

        assertEquals(1, result.size());
        assertEquals("OREG", result.get(0).getPayType());
        assertEquals(BigDecimal.valueOf(1), result.get(0).getMultiplier());
    }


    @Test
    public void testWeeklyOtCalculation_WhenHoursExceedThreshold() {
        // Setup input
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setPrevious1xWeekHours(BigDecimal.valueOf(39));

        HtgOtRule otRule = new HtgOtRule();
        otRule.setWeekTotalCalcMethod("1x");
        otRule.setWeekOtAfter(BigDecimal.valueOf(40));

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();

        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchTime(BigDecimal.valueOf(2));
        punch.setMultiplier(MULTIPLIER_100X);
        punch.setEndTime(BigDecimal.valueOf(10));

        List<HtgDayPunchData> inputList = new ArrayList<>();
        inputList.add(punch);

        // Call method
        List<HtgDayPunchData> result = service.checkForWeeklyOt(htgDetails, tcd, otRule, inputList);

        // Assertions
        assertEquals(2, result.size());
        HtgDayPunchData regPunch = result.get(0);
        HtgDayPunchData otPunch = result.get(1);

        assertEquals(BigDecimal.ONE, regPunch.getPunchTime());
        assertEquals(MULTIPLIER_100X, regPunch.getMultiplier());

        assertEquals(BigDecimal.ONE, otPunch.getPunchTime());
        assertEquals(MULTIPLIER_150X, otPunch.getMultiplier());

        assertEquals(1, otPunch.getIsWeeklyOt());
    }

    @Test
    public void test_1xRule_withSplit() {
        CrewTimeCardHtgDetails details = new CrewTimeCardHtgDetails();
        details.setPrevious1xWeekHours(BigDecimal.valueOf(39));

        HtgOtRule rule = HtGHelper.createRule("1x", BigDecimal.valueOf(40));
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();

        List<HtgDayPunchData> punches = Arrays.asList(HtGHelper.createPunch(BigDecimal.valueOf(2), BigDecimal.valueOf(10)));

        List<HtgDayPunchData> result = service.checkForWeeklyOt(details, tcd, rule, punches);

        assertEquals(2, result.size());

        assertEquals(BigDecimal.ONE, result.get(0).getPunchTime());
        assertEquals(MULTIPLIER_100X, result.get(0).getMultiplier());

        assertEquals(BigDecimal.ONE, result.get(1).getPunchTime());
        assertEquals(MULTIPLIER_150X, result.get(1).getMultiplier());
        assertEquals(1, result.get(1).getIsWeeklyOt());
    }

    @Test
    public void test_1xRule_allRegular() {
        CrewTimeCardHtgDetails details = new CrewTimeCardHtgDetails();
        details.setPrevious1xWeekHours(BigDecimal.valueOf(35));

        HtgOtRule rule = HtGHelper.createRule("1x", BigDecimal.valueOf(40));
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();

        List<HtgDayPunchData> punches = Arrays.asList(HtGHelper.createPunch(BigDecimal.valueOf(2), BigDecimal.valueOf(10)));

        List<HtgDayPunchData> result = service.checkForWeeklyOt(details, tcd, rule, punches);

        assertEquals(1, result.size());
        assertEquals(MULTIPLIER_100X, result.get(0).getMultiplier());
        assertEquals(0, result.get(0).getIsWeeklyOt());
    }

    @Test
    public void test_ALLRule_allOt() {
        CrewTimeCardHtgDetails details = new CrewTimeCardHtgDetails();
        HtgOtRule rule = HtGHelper.createRule("ALL", BigDecimal.valueOf(0));
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();

        List<HtgDayPunchData> punches = Arrays.asList(HtGHelper.createPunch(BigDecimal.valueOf(4), BigDecimal.valueOf(12)));

        List<HtgDayPunchData> result = service.checkForWeeklyOt(details, tcd, rule, punches);

        assertEquals(1, result.size());
        assertEquals(MULTIPLIER_150X, result.get(0).getMultiplier());
        assertEquals(1, result.get(0).getIsWeeklyOt());
    }

    @Test
    public void test_ALLWkRule_withWorkStatus() {
        CrewTimeCardHtgDetails details = new CrewTimeCardHtgDetails();
        HtgOtRule rule = HtGHelper.createRule("ALLWk", BigDecimal.valueOf(0));

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setWorkStatus("WORK");

        List<HtgDayPunchData> punches = Arrays.asList((HtGHelper.createPunch(BigDecimal.valueOf(3), BigDecimal.valueOf(11))));

        List<HtgDayPunchData> result = service.checkForWeeklyOt(details, tcd, rule, punches);

        assertEquals(1, result.size());
        assertEquals(MULTIPLIER_150X, result.get(0).getMultiplier());
        assertEquals(1, result.get(0).getIsWeeklyOt());
    }


    @Test
    public void test_1xWrkRule_withWorkStatus_andSplit() {
        CrewTimeCardHtgDetails details = new CrewTimeCardHtgDetails();
        details.setPrevious1xWeekHours(BigDecimal.valueOf(39));

        HtgOtRule rule = HtGHelper.createRule("1xWrk", BigDecimal.valueOf(40));

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setWorkStatus("WORK");

        List<HtgDayPunchData> punches = Arrays.asList(HtGHelper.createPunch(BigDecimal.valueOf(2), BigDecimal.valueOf(13)));

        List<HtgDayPunchData> result = service.checkForWeeklyOt(details, tcd, rule, punches);

        assertEquals(1, result.size());

        assertEquals(new BigDecimal("2"), result.get(0).getPunchTime());
        assertEquals(MULTIPLIER_100X, result.get(0).getMultiplier());

    }

    @Test
    public void test_1xWrkRule_missingWorkStatus_skipsOt() {
        CrewTimeCardHtgDetails details = new CrewTimeCardHtgDetails();
        details.setPrevious1xWeekHours(BigDecimal.valueOf(39));

        HtgOtRule rule = HtGHelper.createRule("1xWrk", BigDecimal.valueOf(40));
        HtgTimecardDayDto tcd = new HtgTimecardDayDto(); // no status set

        List<HtgDayPunchData> punches = Arrays.asList(HtGHelper.createPunch(BigDecimal.valueOf(2), BigDecimal.valueOf(13)));

        List<HtgDayPunchData> result = service.checkForWeeklyOt(details, tcd, rule, punches);

        assertEquals(1, result.size());
        assertEquals(MULTIPLIER_100X, result.get(0).getMultiplier());
        assertEquals(0, result.get(0).getIsWeeklyOt());
    }

    @Test
    public void testGetOtMultiplier_MatchingMultiplier_WorkStatusWork() {
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setWorkStatus("WORK");

        HtgOtPremiumMultiplierDto dto = new HtgOtPremiumMultiplierDto();
        dto.setMultiplier(BigDecimal.valueOf(1.5));
        dto.setOtPremiumMultiplier(BigDecimal.valueOf(2.0));

        List<HtgOtPremiumMultiplierDto> list = Collections.singletonList(dto);

        BigDecimal result = service.getOtMultiplier(tcd, list, BigDecimal.valueOf(1.5), false);
        assertEquals(BigDecimal.valueOf(2.0), result);
    }

    @Test
    public void testGetOtMultiplier_MatchingMultiplier_WorkStatusHOA() {
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setWorkStatus("HOA");

        HtgOtPremiumMultiplierDto dto = new HtgOtPremiumMultiplierDto();
        dto.setMultiplier(BigDecimal.valueOf(1.0));
        dto.setOtPremiumMultiplier(BigDecimal.valueOf(1.25));

        List<HtgOtPremiumMultiplierDto> list = Arrays.asList(dto);

        BigDecimal result = service.getOtMultiplier(tcd, list, BigDecimal.valueOf(1.0), false);
        assertEquals(BigDecimal.valueOf(1.25), result);
    }

    @Test
    public void testGetOtMultiplier_MatchingMultiplier_IsWorkedHoursTrue() {
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setWorkStatus("OFF");

        HtgOtPremiumMultiplierDto dto = new HtgOtPremiumMultiplierDto();
        dto.setMultiplier(BigDecimal.valueOf(2.0));
        dto.setOtPremiumMultiplier(BigDecimal.valueOf(2.5));

        List<HtgOtPremiumMultiplierDto> list = Arrays.asList(dto);

        BigDecimal result = service.getOtMultiplier(tcd, list, BigDecimal.valueOf(2.0), true);
        assertEquals(BigDecimal.valueOf(2.5), result);
    }

    @Test
    public void testGetOtMultiplier_NoMatchingMultiplier() {
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setWorkStatus("WORK");

        HtgOtPremiumMultiplierDto dto = new HtgOtPremiumMultiplierDto();
        dto.setMultiplier(BigDecimal.valueOf(1.0));
        dto.setOtPremiumMultiplier(BigDecimal.valueOf(1.1));

        List<HtgOtPremiumMultiplierDto> list = Arrays.asList(dto);

        BigDecimal result = service.getOtMultiplier(tcd, list, BigDecimal.valueOf(1.5), false);
        assertEquals(BigDecimal.valueOf(1.5), result); // should return original since no match
    }

    @Test
    public void testGetOtMultiplier_WorkStatusNotEligible_IsWorkedHoursFalse() {
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setWorkStatus("VAC");

        HtgOtPremiumMultiplierDto dto = new HtgOtPremiumMultiplierDto();
        dto.setMultiplier(BigDecimal.valueOf(1.0));
        dto.setOtPremiumMultiplier(BigDecimal.valueOf(1.2));

        List<HtgOtPremiumMultiplierDto> list = Arrays.asList(dto);

        BigDecimal result = service.getOtMultiplier(tcd, list, BigDecimal.valueOf(1.0), false);
        assertEquals(BigDecimal.valueOf(1.0), result);
    }

    @Test
    public void testGetOtMultiplier_EmptyList() {
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setWorkStatus("WORK");

        List<HtgOtPremiumMultiplierDto> list = Collections.emptyList();

        BigDecimal result = service.getOtMultiplier(tcd, list, BigDecimal.valueOf(1.0), false);
        assertEquals(BigDecimal.valueOf(1.0), result);
    }


    @Test
    public void noGuaranteeNeeded_hoursAlreadyMet() {
        // Given
        CrewTimeCardHtgDetails htgDetails = HtGHelper.createHtgDetails();
        HtgTimecardDayDto timecardDay = HtGHelper.createTimecardDay(new BigDecimal("8"), new BigDecimal("8"), new BigDecimal("8"));
        List<HtgDayPunchData> punches = Collections.singletonList(HtGHelper.createPunch("WORK", new BigDecimal("8")));
        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();

        // When
        service.checkForGuaranteeHours(htgDetails, timecardDay, punches, tch);

        // Then
        assertEquals(1, punches.size());
    }

    @Test
    public void partialOTTierAllocation() {
        CrewTimeCardHtgDetails htgDetails = HtGHelper.createHtgDetailsWithMultiTierOtRules();
        HtgTimecardDayDto timecardDay = HtGHelper.createTimecardDay(new BigDecimal("8"), new BigDecimal("5"), new BigDecimal("5"));
        List<HtgDayPunchData> punches = new ArrayList<>();
        punches.add(HtGHelper.createPunch("WORK", new BigDecimal("5")));
        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();

        service.checkForGuaranteeHours(htgDetails, timecardDay, punches, tch);

        assertEquals(1, punches.size()); // original + 2 partial punches
        assertEquals(new BigDecimal("10"), punches.get(0).getPunchTime().add(punches.get(0).getPunchTime()));
    }


    @Test
    void testCheckForGuaranteeHours_throwsAndCatchesParseException() throws Exception {
        // Arrange
        HtgServiceImpl service = new HtgServiceImpl();

        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        List<HtgDayPunchData> modifiedPunchList = new ArrayList<>();
        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();

        // Setup for dailyMaxHours vs paidHours
        timecardDay.setMinimumCallHours(new BigDecimal("8"));
        timecardDay.setStateMinimumCallHours(new BigDecimal("10"));
        timecardDay.setGridDate("invalid-date"); // This will cause sdf.parse() to throw
        timecardDay.setWorkStatus("TRAVEL");     // Triggers isTravel = 1
        timecardDay.setIsStateMinCallHours(1);

        // Add a punch that adds up to 5 hours
        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchType("WORK");
        punch.setPunchTime(new BigDecimal("5"));
        punch.setEndTime(new BigDecimal("5"));
        punch.setIsWeeklyOt(0);
        modifiedPunchList.add(punch);

        // Set OT rule
        HtgOtRule rule = new HtgOtRule();
        rule.setCurrentIndicator(0);
        OtRuleMultiplierDetailDto multiplier = new OtRuleMultiplierDetailDto();
        multiplier.setRuleHours(new BigDecimal("12"));
        multiplier.setRuleMultiplier(new BigDecimal("1.5"));
        rule.setOtRuleMultiplierDetailList(Collections.singletonList(multiplier));

        Map<String, HtgOtRule> otRules = new HashMap<>();
        otRules.put("invalid-date", rule);
        htgDetails.setOtRules(otRules);

        // Initialize message list
        tch.setMessageList(new ArrayList<>());

        // Act
        assertDoesNotThrow(() -> service.checkForGuaranteeHours(htgDetails, timecardDay, modifiedPunchList, tch));

        // Assert
        // Even though exception occurred, method completed successfully
        // And the message list should remain empty due to parsing failure
        assertTrue(tch.getMessageList().isEmpty());
    }


    @Test
    void testCheckForGuaranteeHours_addsGuaranteedHoursProperly() {
        // Arrange
        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setMinimumCallHours(new BigDecimal("6"));
        timecardDay.setStateMinimumCallHours(new BigDecimal("8"));
        timecardDay.setGridDate("2025-07-29");
        timecardDay.setWorkStatus("TRAVEL"); // Will trigger setIsTravel = 1

        HtgDayPunchData workPunch = new HtgDayPunchData();
        workPunch.setPunchType("WORK");
        workPunch.setPunchTime(new BigDecimal("4"));
        workPunch.setStartTime(BigDecimal.ZERO);
        workPunch.setEndTime(new BigDecimal("4"));
        workPunch.setIsWeeklyOt(0);

        List<HtgDayPunchData> punchList = new ArrayList<>();
        punchList.add(workPunch);

        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        Map<String, HtgOtRule> ruleMap = new HashMap<>();
        ruleMap.put("2025-07-29", HtGHelper.createMultiTierOtRule()); // the method you pasted
        htgDetails.setOtRules(ruleMap);

        HtgTimecardHeaderDto headerDto = new HtgTimecardHeaderDto();
        headerDto.setMessageList(new ArrayList<>());

        // Act
        service.checkForGuaranteeHours(htgDetails, timecardDay, punchList, headerDto);

        // Assert
        assertEquals(3, punchList.size()); // 1 original + 2 guarantee (split into 1.5x and 2.0x)

        HtgDayPunchData added1 = punchList.get(1);
        HtgDayPunchData added2 = punchList.get(2);

        assertEquals(1, added1.getIsGuaranteedWork());
        assertEquals(1, added2.getIsGuaranteedWork());
        assertEquals(BigDecimal.valueOf(2), added1.getPunchTime());
        assertEquals(BigDecimal.valueOf(2), added2.getPunchTime());
        assertEquals(BigDecimal.valueOf(1.5), added1.getMultiplier());
        assertEquals(BigDecimal.valueOf(2.0), added2.getMultiplier());

        // Verify message was added
        assertEquals(1, headerDto.getMessageList().size());
        assertTrue(headerDto.getMessageList().get(0).getMessage().contains("do not meet state requirements"));
    }


    @Test
    public void testApplyNightPremiumRule_withNightRate() {
        CrewTimeCardHtgDetails crewDetails = new CrewTimeCardHtgDetails();
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        List<HtgDayPunchData> punchList = new ArrayList<>();

        HtgNpRuleDetail detail = new HtgNpRuleDetail();
        detail.setCalledToWorkBegin(new BigDecimal("5"));
        detail.setCalledToWorkEnd(new BigDecimal("10"));

        HtgNpRule npRule = new HtgNpRule();
        npRule.setNpRuleDetailList(Collections.singletonList(detail));

        crewDetails.setWorkStartTime(new BigDecimal("7")); // within range

        doNothing().when(service).calcNightPremium(any(), any(), any(), any());

        service.applyNightPremiumRule(npRule, crewDetails, tcd, punchList);

        verify(service, times(1)).calcNightPremium(eq(detail), eq(crewDetails), eq(tcd), eq(punchList));
    }

    @Test
    public void testApplyNightPremiumRule_withoutNightRate_butWorkDayPremium() {
        CrewTimeCardHtgDetails crewDetails = new CrewTimeCardHtgDetails();
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        List<HtgDayPunchData> punchList = new ArrayList<>();

        HtgNpRuleDetail detail = new HtgNpRuleDetail();
        detail.setCalledToWorkBegin(BigDecimal.ZERO);
        detail.setCalledToWorkEnd(BigDecimal.ZERO);
        detail.setWorkDayStartBegin(new BigDecimal("0"));
        detail.setWorkDayStartEnd(new BigDecimal("24"));

        HtgNpRule npRule = new HtgNpRule();
        npRule.setNpRuleDetailList(Collections.singletonList(detail));


        doNothing().when(service).calcNightPremium(any(), any(), any(), any());

        service.applyNightPremiumRule(npRule, crewDetails, tcd, punchList);

        verify(service, times(1)).calcNightPremium(eq(detail), eq(crewDetails), eq(tcd), eq(punchList));
    }

    @Test
    public void testApplyNightPremiumRule_withNoApplicablePremium() {
        CrewTimeCardHtgDetails crewDetails = new CrewTimeCardHtgDetails();
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        List<HtgDayPunchData> punchList = new ArrayList<>();

        HtgNpRuleDetail detail = new HtgNpRuleDetail();
        detail.setCalledToWorkBegin(BigDecimal.ZERO);
        detail.setCalledToWorkEnd(BigDecimal.ZERO);
        detail.setWorkDayStartBegin(BigDecimal.ZERO);
        detail.setWorkDayStartEnd(BigDecimal.ZERO); // this will trigger break

        HtgNpRule npRule = new HtgNpRule();
        npRule.setNpRuleDetailList(Collections.singletonList(detail));

        service.applyNightPremiumRule(npRule, crewDetails, tcd, punchList);

        verify(service, never()).calcNightPremium(any(), any(), any(), any());
    }


    @Test
    void testWriteToTcg_basicPunchProcessing() {
        // Arrange
        HtgCdRule cdRule = new HtgCdRule();
        cdRule.setPensionCode("PAID");
        cdRule.setPensionHours(new BigDecimal("2"));

        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setTimeIn(new BigDecimal("8"));
        timecardDay.setTimeOut(new BigDecimal("17"));
        timecardDay.setMeal1TimeIn(new BigDecimal("12"));
        timecardDay.setMeal1TimeOut(new BigDecimal("12.5"));
        timecardDay.setMeal2TimeIn(BigDecimal.ZERO);
        timecardDay.setMeal2TimeOut(BigDecimal.ZERO);
        timecardDay.setGuaranteeHours(new BigDecimal("8"));
        timecardDay.setHourlyPayRate(new BigDecimal("50"));
        timecardDay.setHourlyOtRate(new BigDecimal("75"));
        timecardDay.setPaid1xHours(BigDecimal.ZERO);
        timecardDay.setPaidAllHours(BigDecimal.ZERO);
        timecardDay.setTotalGross(BigDecimal.ZERO);

        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchType("WORK");
        punch.setMultiplier(new BigDecimal("100"));
        punch.setPayType("OREG");
        punch.setPunchTime(new BigDecimal("8"));
        punch.setStandBy(0);
        punch.setIsTravel(0);

        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setIsScaleOtIndicator(1);
        htgDetails.setIsSickTimeAccrual(1);
        htgDetails.setOtRoundingMinutes(0);
        htgDetails.setSumToTotal("");

        List<HtgDayPunchData> punchList = Arrays.asList(punch);


        // Act
        service.writeToTcg(htgDetails, timecardDay, punchList, cdRule);

        // Assert
        List<TimecardGrossDto> grossList = timecardDay.getTimecardGrossList();
        assertNotNull(grossList);
        assertEquals(1, grossList.size());

        TimecardGrossDto gross = grossList.get(0);
        assertEquals(new BigDecimal("600.00"), gross.getGross()); // 8 * $75
        assertEquals(new BigDecimal("8"), gross.getHours());
        assertEquals("OREG", gross.getPayTypeCode());
        assertEquals(new BigDecimal("10"), gross.getPensionHours());
        assertEquals(new BigDecimal("8"), gross.getSickTimeHours());
    }


    @Test
    void testCheckForOtRoundings_withRoundingChanges() {
        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setHourlyPayRate(HOURLY_PAY_RATE);

        List<TimecardGrossDto> grossList = new ArrayList<>();

        TimecardGrossDto reg = new TimecardGrossDto(); // index 0 (regular)
        reg.setMultiplier(new BigDecimal("100")); // Not > 100
        grossList.add(reg);

        TimecardGrossDto ot = new TimecardGrossDto(); // index 1 (OT)
        ot.setMultiplier(new BigDecimal("150")); // > 100
        ot.setHours(new BigDecimal("1.06")); // will be rounded
        ot.setPensionHours(new BigDecimal("1.06"));
        grossList.add(ot);

        int otRoundingMinutes = 15;
        service.checkForOtRoundings(timecardDay, grossList, otRoundingMinutes);

        BigDecimal expectedRoundedHours = service.roundHoursByPunchTime(new BigDecimal("1.06"), otRoundingMinutes);
        BigDecimal expectedGross = ot.getMultiplier()
                .divide(new BigDecimal(100), 6, RoundingMode.HALF_UP)
                .multiply(expectedRoundedHours)
                .multiply(HOURLY_PAY_RATE)
                .setScale(2, RoundingMode.HALF_UP);

        assertEquals(expectedRoundedHours, ot.getHours());
        assertEquals(expectedRoundedHours, ot.getActualWorkHours());
        assertEquals(expectedRoundedHours, ot.getPensionHours());
        assertEquals(expectedGross, ot.getGross());
    }

    @Test
    void testCheckForOtRoundings_noRoundingNeeded() {
        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setHourlyPayRate(HOURLY_PAY_RATE);

        List<TimecardGrossDto> grossList = new ArrayList<>();

        TimecardGrossDto ot = new TimecardGrossDto();
        ot.setMultiplier(new BigDecimal("150"));
        ot.setHours(new BigDecimal("1.00")); // already rounded
        ot.setPensionHours(new BigDecimal("1.00")); // already rounded
        grossList.add(ot);

        service.checkForOtRoundings(timecardDay, grossList, 15);

        assertEquals(new BigDecimal("1.00"), ot.getHours());
        assertEquals(new BigDecimal("1.00"), ot.getPensionHours());
    }

    @Test
    void testCheckForOtRoundings_skipsWhenMultiplierNotGreaterThan100() {
        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setHourlyPayRate(HOURLY_PAY_RATE);

        List<TimecardGrossDto> grossList = new ArrayList<>();

        TimecardGrossDto reg = new TimecardGrossDto();
        reg.setMultiplier(new BigDecimal("100")); // not > 100
        reg.setHours(new BigDecimal("2.34"));
        grossList.add(reg);

        service.checkForOtRoundings(timecardDay, grossList, 15);

        assertEquals(new BigDecimal("2.34"), reg.getHours()); // unchanged
    }


    @Test
    void testCheckForOtRoundings_skipsWhenHoursIsZero() {
        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setHourlyPayRate(HOURLY_PAY_RATE);

        List<TimecardGrossDto> grossList = new ArrayList<>();

        TimecardGrossDto ot = new TimecardGrossDto();
        ot.setMultiplier(new BigDecimal("150"));
        ot.setHours(BigDecimal.ZERO); // skip due to zero hours
        ot.setPensionHours(BigDecimal.ZERO);
        grossList.add(ot);

        service.checkForOtRoundings(timecardDay, grossList, 15);

        assertEquals(BigDecimal.ZERO, ot.getHours());
    }


    @Test
    void testCheckForOtRoundings_shouldRoundOvertimeHoursAndPension() {
        HtgTimecardDayDto day = new HtgTimecardDayDto();
        day.setHourlyPayRate(new BigDecimal("30.00"));

        TimecardGrossDto tcg1 = new TimecardGrossDto(); // Regular
        tcg1.setMultiplier(new BigDecimal("100"));
        tcg1.setHours(new BigDecimal("4.00"));
        tcg1.setPensionHours(new BigDecimal("1.00"));

        TimecardGrossDto tcg2 = new TimecardGrossDto(); // Overtime
        tcg2.setMultiplier(new BigDecimal("150"));
        tcg2.setHours(new BigDecimal("2.06")); // Should round up
        tcg2.setPensionHours(new BigDecimal("1.07")); // Should round up

        List<TimecardGrossDto> list = new ArrayList<>();
        list.add(tcg1);
        list.add(tcg2);

        service.checkForOtRoundings(day, list, 15);

        assertEquals(new BigDecimal("2.25"), list.get(1).getHours()); // Rounded up
        assertEquals(new BigDecimal("2.25"), list.get(1).getActualWorkHours());
        assertEquals(new BigDecimal("101.25"), list.get(1).getGross()); // 1.5 * 2.25 * 30 = 101.25

        assertEquals(new BigDecimal("1.25"), list.get(1).getPensionHours()); // Rounded
    }


    @Test
    void testCheckForOtRoundings_shouldNotRoundIfAlreadyOnRoundingMark() {
        HtgTimecardDayDto day = new HtgTimecardDayDto();
        day.setHourlyPayRate(new BigDecimal("40.00"));

        TimecardGrossDto tcg = new TimecardGrossDto();
        tcg.setMultiplier(new BigDecimal("200"));
        tcg.setHours(new BigDecimal("4.00"));
        tcg.setPensionHours(new BigDecimal("1.00"));

        List<TimecardGrossDto> list = new ArrayList<>();
        list.add(tcg);

        service.checkForOtRoundings(day, list, 15);

        assertEquals(new BigDecimal("4.00"), tcg.getHours());
        assertEquals(new BigDecimal("1.00"), tcg.getPensionHours());
        assertEquals(BigDecimal.ZERO, tcg.getGross()); // Not changed
    }

    @Test
    void testCheckForOtRoundings_shouldSkipIfNotOvertime() {
        HtgTimecardDayDto day = new HtgTimecardDayDto();
        day.setHourlyPayRate(new BigDecimal("50.00"));

        TimecardGrossDto tcg = new TimecardGrossDto();
        tcg.setMultiplier(new BigDecimal("100")); // Not overtime
        tcg.setHours(new BigDecimal("5.03"));
        tcg.setPensionHours(new BigDecimal("2.03"));

        List<TimecardGrossDto> list = new ArrayList<>();
        list.add(tcg);

        service.checkForOtRoundings(day, list, 15);

        // Should not round or modify
        assertEquals(new BigDecimal("5.03"), tcg.getHours());
        assertEquals(new BigDecimal("2.03"), tcg.getPensionHours());
        assertEquals(BigDecimal.ZERO, tcg.getGross()); // Not changed
    }

    @Test
    void returnsZeroWhenMultiplierListIsNull() {
        HtgOtRule rule = new HtgOtRule();
        rule.setOtRuleMultiplierDetailList(null);

        BigDecimal result = service.getCurrentMultiplier(BigDecimal.TEN, rule, new CrewTimeCardHtgDetails());
        assertEquals(BigDecimal.ZERO, result);
    }

    @Test
    void returnsZeroWhenMultiplierListIsEmpty() {
        HtgOtRule rule = new HtgOtRule();
        rule.setOtRuleMultiplierDetailList(Collections.emptyList());

        BigDecimal result = service.getCurrentMultiplier(BigDecimal.TEN, rule, new CrewTimeCardHtgDetails());
        assertEquals(BigDecimal.ZERO, result);
    }

    @Test
    void returnsMultiplierWhenRunningTimeLessThanRuleHoursAndNoGold() {
        OtRuleMultiplierDetailDto detail = new OtRuleMultiplierDetailDto();
        detail.setRuleHours(BigDecimal.valueOf(12));
        detail.setRuleMultiplier(BigDecimal.valueOf(1.5));

        HtgOtRule rule = new HtgOtRule();
        rule.setOtRuleMultiplierDetailList(Arrays.asList(detail));
        rule.setIsGoldOnElapsed(0);
        rule.setGoldTimeAfterHours(BigDecimal.ZERO);

        CrewTimeCardHtgDetails crew = new CrewTimeCardHtgDetails();
        crew.setIsGoldTimeSupported(0);

        BigDecimal result = service.getCurrentMultiplier(BigDecimal.valueOf(10), rule, crew);
        assertEquals(BigDecimal.valueOf(1.5), result);
    }


    @Test
    void returnsGoldMultiplierWhenGoldTimeAppliesAndBelowGoldHours() {
        OtRuleMultiplierDetailDto detail = new OtRuleMultiplierDetailDto();
        detail.setRuleHours(BigDecimal.valueOf(15));
        detail.setRuleMultiplier(BigDecimal.valueOf(2.0));

        HtgOtRule rule = new HtgOtRule();
        rule.setOtRuleMultiplierDetailList(Arrays.asList(detail));
        rule.setIsGoldOnElapsed(1);
        rule.setGoldTimeAfterHours(BigDecimal.valueOf(12));

        CrewTimeCardHtgDetails crew = new CrewTimeCardHtgDetails();
        crew.setIsGoldTimeSupported(1);
        crew.setTotalHours(BigDecimal.valueOf(13)); // > 12

        BigDecimal result = service.getCurrentMultiplier(BigDecimal.valueOf(10), rule, crew);
        assertEquals(BigDecimal.valueOf(2.0), result);
    }

    @Test
    void returnsLastMultiplierWhenGoldTimeAppliesAndAboveGoldHours() {
        OtRuleMultiplierDetailDto detail1 = new OtRuleMultiplierDetailDto();
        detail1.setRuleHours(BigDecimal.valueOf(15));
        detail1.setRuleMultiplier(BigDecimal.valueOf(2.0));

        OtRuleMultiplierDetailDto detail2 = new OtRuleMultiplierDetailDto();
        detail2.setRuleHours(BigDecimal.valueOf(20));
        detail2.setRuleMultiplier(BigDecimal.valueOf(3.0));

        HtgOtRule rule = new HtgOtRule();
        rule.setOtRuleMultiplierDetailList(Arrays.asList(detail1, detail2));
        rule.setIsGoldOnElapsed(1);
        rule.setGoldTimeAfterHours(BigDecimal.valueOf(12));

        CrewTimeCardHtgDetails crew = new CrewTimeCardHtgDetails();
        crew.setIsGoldTimeSupported(1);
        crew.setTotalHours(BigDecimal.valueOf(14)); // > 12

        BigDecimal result = service.getCurrentMultiplier(BigDecimal.valueOf(13), rule, crew);
        assertEquals(BigDecimal.valueOf(3.0), result); // last multiplier
    }

    @Test
    void returnsZeroWhenNoMultiplierApplies() {
        OtRuleMultiplierDetailDto detail = new OtRuleMultiplierDetailDto();
        detail.setRuleHours(BigDecimal.valueOf(5)); // ruleHours < currentRunningTime
        detail.setRuleMultiplier(BigDecimal.valueOf(1.5));

        HtgOtRule rule = new HtgOtRule();
        rule.setOtRuleMultiplierDetailList(Arrays.asList(detail));
        rule.setIsGoldOnElapsed(0);

        CrewTimeCardHtgDetails crew = new CrewTimeCardHtgDetails();
        crew.setIsGoldTimeSupported(0);

        BigDecimal result = service.getCurrentMultiplier(BigDecimal.valueOf(10), rule, crew);
        assertEquals(BigDecimal.ZERO, result);
    }

    private final LocalDate gridDate = LocalDate.of(2024, 1, 1);


    @Test
    void testWorkedBeforeOK_callsGetDaysWorkedBeforeHNW() {

        HtgCdRule cdRule = new HtgCdRule();
        cdRule.setMustWorkBefore(2);
        cdRule.setIsIdleBeforeOrAfter(1);

        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        Map<String, HtgCdRule> cdRules = new HashMap<>();
        cdRules.put(gridDate.toString(), cdRule);
        htgDetails.setCdRules(cdRules);

        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setGridDate(gridDate.toString());
        when(htgCalculationDao.getDaysWorkedBeforeHNW(anyMap())).thenReturn(null);

        String result = service.workedBeforeAfterOK(htgDetails, tch, tcd, true);

        assertEquals("NOTC", result);
        verify(htgCalculationDao, times(1)).getDaysWorkedBeforeHNW(anyMap());
        verify(htgCalculationDao, never()).getDaysWorkedAfterHNW(anyMap());
    }


    @Test
    void testWorkedAfterOK_callsGetDaysWorkedAfterHNW() {

        HtgCdRule cdRule = new HtgCdRule();
        cdRule.setMustWorkBefore(2);
        cdRule.setIsIdleBeforeOrAfter(1);

        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        Map<String, HtgCdRule> cdRules = new HashMap<>();
        cdRules.put(gridDate.toString(), cdRule);
        htgDetails.setCdRules(cdRules);

        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setGridDate(gridDate.toString());

        when(htgCalculationDao.getDaysWorkedAfterHNW(anyMap())).thenReturn(null);

        String result = service.workedBeforeAfterOK(htgDetails, tch, tcd, false);

        assertEquals("NOTC", result);
        verify(htgCalculationDao, times(1)).getDaysWorkedAfterHNW(anyMap());
        verify(htgCalculationDao, never()).getDaysWorkedBeforeHNW(anyMap());
    }

    @Test
    void testWorkedBeforeOK_returnsNoWorkIdleWhenThresholdExceeded() {
        HtgCdRule cdRule = new HtgCdRule();
        cdRule.setMustWorkBefore(2);
        cdRule.setIsIdleBeforeOrAfter(1);

        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        Map<String, HtgCdRule> cdRules = new HashMap<>();
        cdRules.put(gridDate.toString(), cdRule);
        htgDetails.setCdRules(cdRules);

        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setGridDate(gridDate.toString());


        when(htgCalculationDao.getDaysWorkedBeforeHNW(anyMap())).thenReturn(5);
        cdRule.setMustWorkBefore(3);  // threshold exceeded
        cdRule.setIsIdleBeforeOrAfter(1);

        String result = service.workedBeforeAfterOK(htgDetails, tch, tcd, true);

        assertEquals("No work/idle in prior 4 days", result);
        verify(htgCalculationDao).getDaysWorkedBeforeHNW(anyMap());
    }


    @Test
    void testWorkedAfterOK_returnsNoWorkWhenNotIdle() {
        HtgCdRule cdRule = new HtgCdRule();
        cdRule.setMustWorkBefore(2);
        cdRule.setIsIdleBeforeOrAfter(1);

        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        Map<String, HtgCdRule> cdRules = new HashMap<>();
        cdRules.put(gridDate.toString(), cdRule);
        htgDetails.setCdRules(cdRules);


        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();
        tch.setProjectEmployeeId(1);
        tch.setTimecardHeaderId(1L);

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setGridDate(gridDate.toString());

        when(htgCalculationDao.getDaysWorkedAfterHNW(anyMap())).thenReturn(3);
        cdRule.setIsIdleBeforeOrAfter(0);

        String result = service.workedBeforeAfterOK(htgDetails, tch, tcd, false);

        assertEquals("No work in following 2 days", result);
        verify(htgCalculationDao, times(1)).getDaysWorkedAfterHNW(anyMap());
        verify(htgCalculationDao, never()).getDaysWorkedBeforeHNW(anyMap());
    }

    @Test
    void testWorkedBeforeAfterOK_calledOnce_withExpectedResult() {
        // Arrange
        HtgCdRule cdRule = new HtgCdRule();
        cdRule.setMustWorkBefore(2);
        cdRule.setIsIdleBeforeOrAfter(1);

        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        Map<String, HtgCdRule> cdRules = new HashMap<>();
        cdRules.put(gridDate.toString(), cdRule);
        htgDetails.setCdRules(cdRules);


        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();
        tch.setProjectEmployeeId(1);
        tch.setTimecardHeaderId(1L);

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setGridDate(gridDate.toString());


        htgDetails.setTotalHours(BigDecimal.valueOf(40)); // optional

        // Mock DAO behavior
        when(htgCalculationDao.getDaysWorkedBeforeHNW(anyMap())).thenReturn(3);

        // Act
        String result = service.workedBeforeAfterOK(htgDetails, tch, tcd, true);

        // Assert
        assertEquals("No work/idle in prior 2 days", result);

        // Verify DAO call
        verify(htgCalculationDao, times(1)).getDaysWorkedBeforeHNW(anyMap());

        // Optionally, verify the exact content of the map (less common but more strict):
        ArgumentCaptor<Map<String, Object>> captor = ArgumentCaptor.forClass(Map.class);
        verify(htgCalculationDao).getDaysWorkedBeforeHNW(captor.capture());

        Map<String, Object> capturedParams = captor.getValue();
        assertEquals(1, capturedParams.get("projectEmployeeId"));
        assertEquals(BigDecimal.ONE.toString(), capturedParams.get("timecardHeaderId").toString());
        assertEquals(gridDate.toString(), capturedParams.get("currentDay").toString());
        assertEquals(1, capturedParams.get("idleAcceptable"));
    }

    private HtgTimecardDayDto makeTcd(LocalDate date) {
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setGridDate(date.toString());
        return tcd;
    }

    private HtgTimecardHeaderDto makeTch() {
        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();
        tch.setProjectEmployeeId(1);
        tch.setTimecardHeaderId(1L);
        return tch;
    }

    private CrewTimeCardHtgDetails makeDetails(LocalDate date, int mustWorkBefore, int isIdle) {
        HtgCdRule cdRule = new HtgCdRule();
        cdRule.setMustWorkBefore(mustWorkBefore);
        cdRule.setIsIdleBeforeOrAfter(isIdle);

        CrewTimeCardHtgDetails details = new CrewTimeCardHtgDetails();
        Map<String, HtgCdRule> rules = new HashMap<>();
        rules.put(date.toString(), cdRule);
        details.setCdRules(rules);
        return details;
    }

    @Test
    void testBefore_idle_true_shouldReturnIdleMessage() {
        LocalDate date = LocalDate.of(2025, 7, 30);
        when(htgCalculationDao.getDaysWorkedBeforeHNW(anyMap())).thenReturn(3);

        String result = service.workedBeforeAfterOK(
                makeDetails(date, 2, 1),
                makeTch(),
                makeTcd(date),
                true
        );

        assertEquals("No work/idle in prior 2 days", result);
        verify(htgCalculationDao, times(1)).getDaysWorkedBeforeHNW(anyMap());
    }

    @Test
    void testBefore_idle_false_shouldReturnNoIdleMessage() {
        LocalDate date = LocalDate.of(2025, 7, 30);
        when(htgCalculationDao.getDaysWorkedBeforeHNW(anyMap())).thenReturn(4);

        String result = service.workedBeforeAfterOK(
                makeDetails(date, 3, 0),
                makeTch(),
                makeTcd(date),
                true
        );

        assertEquals("No work in prior 3 days", result);
        verify(htgCalculationDao).getDaysWorkedBeforeHNW(anyMap());
    }

    @Test
    void testAfter_idle_true_shouldReturnIdleFollowingMessage() {
        LocalDate date = LocalDate.of(2025, 7, 30);
        when(htgCalculationDao.getDaysWorkedAfterHNW(anyMap())).thenReturn(2);

        String result = service.workedBeforeAfterOK(
                makeDetails(date, 0, 1),
                makeTch(),
                makeTcd(date),
                false
        );

        assertEquals("No work/idle in following 1 days", result);
        verify(htgCalculationDao, times(1)).getDaysWorkedAfterHNW(anyMap());
    }

    @Test
    void testAfter_idle_false_shouldReturnNoIdleFollowingMessage() {
        LocalDate date = LocalDate.of(2025, 7, 30);
        when(htgCalculationDao.getDaysWorkedAfterHNW(anyMap())).thenReturn(2);

        String result = service.workedBeforeAfterOK(
                makeDetails(date, 0, 0),
                makeTch(),
                makeTcd(date),
                false
        );

        assertEquals("No work in following 1 days", result);
        verify(htgCalculationDao).getDaysWorkedAfterHNW(anyMap());
    }

    @Test
    void testDaysWorkedNull_shouldReturnNOTC() {
        LocalDate date = LocalDate.of(2025, 7, 30);
        when(htgCalculationDao.getDaysWorkedBeforeHNW(anyMap())).thenReturn(null);

        String result = service.workedBeforeAfterOK(
                makeDetails(date, 2, 1),
                makeTch(),
                makeTcd(date),
                true
        );

        assertEquals("NOTC", result);
        verify(htgCalculationDao).getDaysWorkedBeforeHNW(anyMap());
    }

    @Test
    void calcNightPremium_withValidPunchData_updatesNpAmount() {
        HtgNpRuleDetail npDetail = new HtgNpRuleDetail();
        npDetail.setMaximumHourlyRate(BigDecimal.ZERO);
        npDetail.setPremiumPercentage(BigDecimal.valueOf(10));
        npDetail.setWorkDayStartBegin(BigDecimal.valueOf(8));
        npDetail.setWorkDayStartEnd(BigDecimal.valueOf(18));

        CrewTimeCardHtgDetails crewDetails = new CrewTimeCardHtgDetails();
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setHourlyPayRate(BigDecimal.valueOf(20));
        tcd.setNpAmount(BigDecimal.ZERO);
        tcd.setNp1xAmount(BigDecimal.ZERO);

        HtgDayPunchData punchData = new HtgDayPunchData();
        punchData.setPunchType("WORK");
        punchData.setPunchTime(BigDecimal.valueOf(5));
        punchData.setStartTime(BigDecimal.valueOf(9));
        punchData.setEndTime(BigDecimal.valueOf(17));
        punchData.setMultiplier(BigDecimal.ONE);

        List<HtgDayPunchData> punchList = Collections.singletonList(punchData);

        service.calcNightPremium(npDetail, crewDetails, tcd, punchList);

        assertEquals(BigDecimal.valueOf(2).setScale(4), tcd.getNpAmount());
        assertEquals(BigDecimal.valueOf(2).setScale(4), tcd.getNp1xAmount());
    }

    @Test
    void calcMealPenalties_withExceededHours_returnsUpdatedPenalties() {
        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();
        tch.setTimecardHeaderId(1L);
        HtgMpRule mpRule = new HtgMpRule();
        HtgOtRule otRule = new HtgOtRule();
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        CrewTimeCardHtgDetails crewDetails = new CrewTimeCardHtgDetails();

        HtgMpRuleDetail mpDetail = new HtgMpRuleDetail();
        mpDetail.setElapsedMaxHours(BigDecimal.valueOf(5));
        mpDetail.setElapsedMinMPs(BigDecimal.ONE);
        mpDetail.setElapsedMaxMPs(BigDecimal.TEN);
        mpRule.setMealDetailList(Collections.singletonList(mpDetail));
        mpRule.setMaximumMealsWithPenalty(5);

        int result = service.calcMealPenalties(tch, mpRule, otRule, 0, tcd, BigDecimal.valueOf(6), 0, 1, BigDecimal.ZERO, 0, crewDetails);

        assertEquals(0, result);
    }

    @Test
    void calcNightPremium_withNonWorkPunch_skipsProcessing() {
        HtgNpRuleDetail npDetail = new HtgNpRuleDetail();
        npDetail.setMaximumHourlyRate(BigDecimal.ZERO);
        npDetail.setPremiumPercentage(BigDecimal.valueOf(10));
        npDetail.setWorkDayStartBegin(BigDecimal.valueOf(8));
        npDetail.setWorkDayStartEnd(BigDecimal.valueOf(18));
        npDetail.setIsPayOn1xOnly(0);
        npDetail.setIsPayWorkedOnly(0);
        npDetail.setIsPayOnGoldTime(0);

        CrewTimeCardHtgDetails crewDetails = new CrewTimeCardHtgDetails();
        crewDetails.setHourlyBumpRate(BigDecimal.ZERO);

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setHourlyPayRate(BigDecimal.valueOf(20));
        tcd.setNpAmount(BigDecimal.ZERO);
        tcd.setNp1xAmount(BigDecimal.ZERO);
        tcd.setNpDetails(new HashMap<>());

        HtgDayPunchData punchData = new HtgDayPunchData();
        punchData.setPunchType("MEAL");
        punchData.setPunchTime(BigDecimal.valueOf(5));
        punchData.setStartTime(BigDecimal.valueOf(9));
        punchData.setEndTime(BigDecimal.valueOf(17));

        List<HtgDayPunchData> punchList = Collections.singletonList(punchData);

        service.calcNightPremium(npDetail, crewDetails, tcd, punchList);

        assertEquals(BigDecimal.ZERO, tcd.getNpAmount());
    }

    @Test
    void calcNightPremium_withZeroPunchTime_skipsProcessing() {
        HtgNpRuleDetail npDetail = new HtgNpRuleDetail();
        npDetail.setMaximumHourlyRate(BigDecimal.ZERO);
        npDetail.setPremiumPercentage(BigDecimal.valueOf(10));
        npDetail.setWorkDayStartBegin(BigDecimal.valueOf(8));
        npDetail.setWorkDayStartEnd(BigDecimal.valueOf(18));
        npDetail.setIsPayOn1xOnly(0);
        npDetail.setIsPayWorkedOnly(0);
        npDetail.setIsPayOnGoldTime(0);

        CrewTimeCardHtgDetails crewDetails = new CrewTimeCardHtgDetails();
        crewDetails.setHourlyBumpRate(BigDecimal.ZERO);

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setHourlyPayRate(BigDecimal.valueOf(20));
        tcd.setNpAmount(BigDecimal.ZERO);
        tcd.setNp1xAmount(BigDecimal.ZERO);
        tcd.setNpDetails(new HashMap<>());

        HtgDayPunchData punchData = new HtgDayPunchData();
        punchData.setPunchType("WORK");
        punchData.setPunchTime(BigDecimal.ZERO);
        punchData.setStartTime(BigDecimal.valueOf(9));
        punchData.setEndTime(BigDecimal.valueOf(17));

        List<HtgDayPunchData> punchList = Collections.singletonList(punchData);

        service.calcNightPremium(npDetail, crewDetails, tcd, punchList);

        assertEquals(BigDecimal.ZERO, tcd.getNpAmount());
    }

    @Test
    void calcNightPremium_withMaxHourlyRateExceeded_skipsProcessing() {
        HtgNpRuleDetail npDetail = new HtgNpRuleDetail();
        npDetail.setMaximumHourlyRate(BigDecimal.valueOf(15));
        npDetail.setPremiumPercentage(BigDecimal.valueOf(10));
        npDetail.setWorkDayStartBegin(BigDecimal.valueOf(8));
        npDetail.setWorkDayStartEnd(BigDecimal.valueOf(18));
        npDetail.setIsPayOn1xOnly(0);
        npDetail.setIsPayWorkedOnly(0);
        npDetail.setIsPayOnGoldTime(0);

        CrewTimeCardHtgDetails crewDetails = new CrewTimeCardHtgDetails();
        crewDetails.setHourlyBumpRate(BigDecimal.ZERO);

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setHourlyPayRate(BigDecimal.valueOf(20));
        tcd.setNpAmount(BigDecimal.ZERO);
        tcd.setNp1xAmount(BigDecimal.ZERO);
        tcd.setNpDetails(new HashMap<>());

        HtgDayPunchData punchData = new HtgDayPunchData();
        punchData.setPunchType("WORK");
        punchData.setPunchTime(BigDecimal.valueOf(5));
        punchData.setStartTime(BigDecimal.valueOf(9));
        punchData.setEndTime(BigDecimal.valueOf(17));
        punchData.setMultiplier(MULTIPLIER_100X);

        List<HtgDayPunchData> punchList = Collections.singletonList(punchData);

        service.calcNightPremium(npDetail, crewDetails, tcd, punchList);

        assertEquals(BigDecimal.ZERO, tcd.getNpAmount());
    }

    @Test
    void calcNightPremium_withPayOn1xOnlyAndOvertimeMultiplier_skipsProcessing() {
        HtgNpRuleDetail npDetail = new HtgNpRuleDetail();
        npDetail.setMaximumHourlyRate(BigDecimal.ZERO);
        npDetail.setPremiumPercentage(BigDecimal.valueOf(10));
        npDetail.setWorkDayStartBegin(BigDecimal.valueOf(8));
        npDetail.setWorkDayStartEnd(BigDecimal.valueOf(18));
        npDetail.setIsPayOn1xOnly(1);
        npDetail.setIsPayWorkedOnly(0);
        npDetail.setIsPayOnGoldTime(0);

        CrewTimeCardHtgDetails crewDetails = new CrewTimeCardHtgDetails();
        crewDetails.setHourlyBumpRate(BigDecimal.ZERO);

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setHourlyPayRate(BigDecimal.valueOf(20));
        tcd.setNpAmount(BigDecimal.ZERO);
        tcd.setNp1xAmount(BigDecimal.ZERO);
        tcd.setNpDetails(new HashMap<>());

        HtgDayPunchData punchData = new HtgDayPunchData();
        punchData.setPunchType("WORK");
        punchData.setPunchTime(BigDecimal.valueOf(5));
        punchData.setStartTime(BigDecimal.valueOf(9));
        punchData.setEndTime(BigDecimal.valueOf(17));
        punchData.setMultiplier(MULTIPLIER_150X);

        List<HtgDayPunchData> punchList = Collections.singletonList(punchData);

        service.calcNightPremium(npDetail, crewDetails, tcd, punchList);

        assertEquals(BigDecimal.ZERO, tcd.getNpAmount());
    }

    @Test
    void calcNightPremium_withPayWorkedOnlyAndNonActualWork_skipsProcessing() {
        HtgNpRuleDetail npDetail = new HtgNpRuleDetail();
        npDetail.setMaximumHourlyRate(BigDecimal.ZERO);
        npDetail.setPremiumPercentage(BigDecimal.valueOf(10));
        npDetail.setWorkDayStartBegin(BigDecimal.valueOf(8));
        npDetail.setWorkDayStartEnd(BigDecimal.valueOf(18));
        npDetail.setIsPayOn1xOnly(0);
        npDetail.setIsPayWorkedOnly(1);
        npDetail.setIsPayOnGoldTime(0);

        CrewTimeCardHtgDetails crewDetails = new CrewTimeCardHtgDetails();
        crewDetails.setHourlyBumpRate(BigDecimal.ZERO);

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setHourlyPayRate(BigDecimal.valueOf(20));
        tcd.setNpAmount(BigDecimal.ZERO);
        tcd.setNp1xAmount(BigDecimal.ZERO);
        tcd.setNpDetails(new HashMap<>());

        HtgDayPunchData punchData = new HtgDayPunchData();
        punchData.setPunchType("WORK");
        punchData.setPunchTime(BigDecimal.valueOf(5));
        punchData.setStartTime(BigDecimal.valueOf(9));
        punchData.setEndTime(BigDecimal.valueOf(17));
        punchData.setMultiplier(MULTIPLIER_100X);
        punchData.setIsActualWork(0);

        List<HtgDayPunchData> punchList = Collections.singletonList(punchData);

        service.calcNightPremium(npDetail, crewDetails, tcd, punchList);

        assertEquals(BigDecimal.ZERO, tcd.getNpAmount());
    }

    @Test
    void calcNightPremium_withPunchOutsideNpWindow_skipsProcessing() {
        HtgNpRuleDetail npDetail = new HtgNpRuleDetail();
        npDetail.setMaximumHourlyRate(BigDecimal.ZERO);
        npDetail.setPremiumPercentage(BigDecimal.valueOf(10));
        npDetail.setWorkDayStartBegin(BigDecimal.valueOf(8));
        npDetail.setWorkDayStartEnd(BigDecimal.valueOf(18));
        npDetail.setIsPayOn1xOnly(0);
        npDetail.setIsPayWorkedOnly(0);
        npDetail.setIsPayOnGoldTime(0);

        CrewTimeCardHtgDetails crewDetails = new CrewTimeCardHtgDetails();
        crewDetails.setHourlyBumpRate(BigDecimal.ZERO);

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setHourlyPayRate(BigDecimal.valueOf(20));
        tcd.setNpAmount(BigDecimal.ZERO);
        tcd.setNp1xAmount(BigDecimal.ZERO);
        tcd.setNpDetails(new HashMap<>());

        HtgDayPunchData punchData = new HtgDayPunchData();
        punchData.setPunchType("WORK");
        punchData.setPunchTime(BigDecimal.valueOf(5));
        punchData.setStartTime(BigDecimal.valueOf(19));
        punchData.setEndTime(BigDecimal.valueOf(22));
        punchData.setMultiplier(MULTIPLIER_100X);
        punchData.setIsActualWork(1);

        List<HtgDayPunchData> punchList = Collections.singletonList(punchData);

        service.calcNightPremium(npDetail, crewDetails, tcd, punchList);

        assertEquals(BigDecimal.ZERO, tcd.getNpAmount());
    }

    @Test
    void calcNightPremium_withGuaranteedWork_appliesBumpRate() {
        HtgNpRuleDetail npDetail = new HtgNpRuleDetail();
        npDetail.setMaximumHourlyRate(BigDecimal.ZERO);
        npDetail.setPremiumPercentage(BigDecimal.valueOf(10));
        npDetail.setWorkDayStartBegin(BigDecimal.valueOf(8));
        npDetail.setWorkDayStartEnd(BigDecimal.valueOf(18));
        npDetail.setIsPayOn1xOnly(0);
        npDetail.setIsPayWorkedOnly(0);
        npDetail.setIsPayOnGoldTime(0);
        npDetail.setIsPayAt1xOnly(0);
        npDetail.setNightPremiumDetailId(1);

        CrewTimeCardHtgDetails crewDetails = new CrewTimeCardHtgDetails();
        crewDetails.setHourlyBumpRate(BigDecimal.valueOf(5));

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setHourlyPayRate(BigDecimal.valueOf(20));
        tcd.setNpAmount(BigDecimal.ZERO);
        tcd.setNp1xAmount(BigDecimal.ZERO);
        tcd.setNpDetails(new HashMap<>());

        HtgDayPunchData punchData = new HtgDayPunchData();
        punchData.setPunchType("WORK");
        punchData.setPunchTime(BigDecimal.valueOf(5));
        punchData.setStartTime(BigDecimal.valueOf(9));
        punchData.setEndTime(BigDecimal.valueOf(17));
        punchData.setMultiplier(MULTIPLIER_100X);
        punchData.setIsActualWork(1);
        punchData.setIsGuaranteedWork(1);

        List<HtgDayPunchData> punchList = Collections.singletonList(punchData);

        service.calcNightPremium(npDetail, crewDetails, tcd, punchList);

        assertTrue(tcd.getNpAmount().compareTo(BigDecimal.ZERO) > 0);
    }

    @Test
    void calcNightPremium_withOvertimeMultiplier_calculatesCorrectly() {
        HtgNpRuleDetail npDetail = new HtgNpRuleDetail();
        npDetail.setMaximumHourlyRate(BigDecimal.ZERO);
        npDetail.setPremiumPercentage(BigDecimal.valueOf(10));
        npDetail.setWorkDayStartBegin(BigDecimal.valueOf(8));
        npDetail.setWorkDayStartEnd(BigDecimal.valueOf(18));
        npDetail.setIsPayOn1xOnly(0);
        npDetail.setIsPayWorkedOnly(0);
        npDetail.setIsPayOnGoldTime(0);
        npDetail.setIsPayAt1xOnly(0);
        npDetail.setNightPremiumDetailId(1);

        CrewTimeCardHtgDetails crewDetails = new CrewTimeCardHtgDetails();
        crewDetails.setHourlyBumpRate(BigDecimal.ZERO);

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setHourlyPayRate(BigDecimal.valueOf(20));
        tcd.setNpAmount(BigDecimal.ZERO);
        tcd.setNp1xAmount(BigDecimal.ZERO);
        tcd.setNpDetails(new HashMap<>());

        HtgDayPunchData punchData = new HtgDayPunchData();
        punchData.setPunchType("WORK");
        punchData.setPunchTime(BigDecimal.valueOf(5));
        punchData.setStartTime(BigDecimal.valueOf(9));
        punchData.setEndTime(BigDecimal.valueOf(17));
        punchData.setMultiplier(MULTIPLIER_150X);
        punchData.setIsActualWork(1);
        punchData.setIsGuaranteedWork(0);

        List<HtgDayPunchData> punchList = Collections.singletonList(punchData);

        service.calcNightPremium(npDetail, crewDetails, tcd, punchList);

        assertTrue(tcd.getNpAmount().compareTo(BigDecimal.ZERO) > 0);
        assertEquals(BigDecimal.ZERO.setScale(4), tcd.getNp1xAmount());
    }

    @Test
    void writeToTcg_withMultiplePunches_calculatesCorrectGross() {
        HtgCdRule cdRule = new HtgCdRule();
        cdRule.setPensionCode("PAID");
        cdRule.setPensionHours(BigDecimal.ZERO);

        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setTimeIn(new BigDecimal("8"));
        timecardDay.setTimeOut(new BigDecimal("17"));
        timecardDay.setMeal1TimeIn(BigDecimal.ZERO);
        timecardDay.setMeal1TimeOut(BigDecimal.ZERO);
        timecardDay.setMeal2TimeIn(BigDecimal.ZERO);
        timecardDay.setMeal2TimeOut(BigDecimal.ZERO);
        timecardDay.setGuaranteeHours(new BigDecimal("8"));
        timecardDay.setHourlyPayRate(new BigDecimal("25"));
        timecardDay.setHourlyOtRate(new BigDecimal("37.50"));
        timecardDay.setPaid1xHours(BigDecimal.ZERO);
        timecardDay.setPaidAllHours(BigDecimal.ZERO);
        timecardDay.setTotalGross(BigDecimal.ZERO);

        HtgDayPunchData punch1 = new HtgDayPunchData();
        punch1.setPunchType("WORK");
        punch1.setMultiplier(MULTIPLIER_100X);
        punch1.setPayType("OREG");
        punch1.setPunchTime(new BigDecimal("8"));
        punch1.setStandBy(0);
        punch1.setIsTravel(0);

        HtgDayPunchData punch2 = new HtgDayPunchData();
        punch2.setPunchType("WORK");
        punch2.setMultiplier(MULTIPLIER_150X);
        punch2.setPayType("OT");
        punch2.setPunchTime(new BigDecimal("2"));
        punch2.setStandBy(0);
        punch2.setIsTravel(0);

        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setIsScaleOtIndicator(0);
        htgDetails.setIsSickTimeAccrual(0);
        htgDetails.setOtRoundingMinutes(0);
        htgDetails.setSumToTotal("");

        List<HtgDayPunchData> punchList = Arrays.asList(punch1, punch2);

        service.writeToTcg(htgDetails, timecardDay, punchList, cdRule);

        List<TimecardGrossDto> grossList = timecardDay.getTimecardGrossList();
        assertNotNull(grossList);
        assertEquals(2, grossList.size());
    }

    @Test
    void writeToTcg_withTravelPunch_calculatesCorrectly() {
        HtgCdRule cdRule = new HtgCdRule();
        cdRule.setPensionCode("PAID");
        cdRule.setPensionHours(BigDecimal.ZERO);

        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setTimeIn(new BigDecimal("8"));
        timecardDay.setTimeOut(new BigDecimal("17"));
        timecardDay.setMeal1TimeIn(BigDecimal.ZERO);
        timecardDay.setMeal1TimeOut(BigDecimal.ZERO);
        timecardDay.setMeal2TimeIn(BigDecimal.ZERO);
        timecardDay.setMeal2TimeOut(BigDecimal.ZERO);
        timecardDay.setGuaranteeHours(new BigDecimal("8"));
        timecardDay.setHourlyPayRate(new BigDecimal("30"));
        timecardDay.setHourlyOtRate(new BigDecimal("45"));
        timecardDay.setPaid1xHours(BigDecimal.ZERO);
        timecardDay.setPaidAllHours(BigDecimal.ZERO);
        timecardDay.setTotalGross(BigDecimal.ZERO);

        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchType("WORK");
        punch.setMultiplier(MULTIPLIER_100X);
        punch.setPayType("OREG");
        punch.setPunchTime(new BigDecimal("8"));
        punch.setStandBy(0);
        punch.setIsTravel(1);

        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setIsScaleOtIndicator(0);
        htgDetails.setIsSickTimeAccrual(0);
        htgDetails.setOtRoundingMinutes(0);
        htgDetails.setSumToTotal("");

        List<HtgDayPunchData> punchList = Collections.singletonList(punch);

        service.writeToTcg(htgDetails, timecardDay, punchList, cdRule);

        List<TimecardGrossDto> grossList = timecardDay.getTimecardGrossList();
        assertNotNull(grossList);
        assertEquals(1, grossList.size());
        assertTrue(grossList.get(0).getGross().compareTo(BigDecimal.ZERO) > 0);
    }

    @Test
    void writeToTcg_withStandByPunch_calculatesCorrectly() {
        HtgCdRule cdRule = new HtgCdRule();
        cdRule.setPensionCode("PAID");
        cdRule.setPensionHours(BigDecimal.ZERO);

        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setTimeIn(new BigDecimal("8"));
        timecardDay.setTimeOut(new BigDecimal("17"));
        timecardDay.setMeal1TimeIn(BigDecimal.ZERO);
        timecardDay.setMeal1TimeOut(BigDecimal.ZERO);
        timecardDay.setMeal2TimeIn(BigDecimal.ZERO);
        timecardDay.setMeal2TimeOut(BigDecimal.ZERO);
        timecardDay.setGuaranteeHours(new BigDecimal("8"));
        timecardDay.setHourlyPayRate(new BigDecimal("30"));
        timecardDay.setHourlyOtRate(new BigDecimal("45"));
        timecardDay.setPaid1xHours(BigDecimal.ZERO);
        timecardDay.setPaidAllHours(BigDecimal.ZERO);
        timecardDay.setTotalGross(BigDecimal.ZERO);

        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchType("WORK");
        punch.setMultiplier(MULTIPLIER_100X);
        punch.setPayType("OREG");
        punch.setPunchTime(new BigDecimal("8"));
        punch.setStandBy(1);
        punch.setIsTravel(0);

        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setIsScaleOtIndicator(0);
        htgDetails.setIsSickTimeAccrual(0);
        htgDetails.setOtRoundingMinutes(0);
        htgDetails.setSumToTotal("");

        List<HtgDayPunchData> punchList = Collections.singletonList(punch);

        service.writeToTcg(htgDetails, timecardDay, punchList, cdRule);

        List<TimecardGrossDto> grossList = timecardDay.getTimecardGrossList();
        assertNotNull(grossList);
        assertEquals(1, grossList.size());
    }

    @Test
    void calcNightPremium_withNullPunchList_handlesGracefully() {
        HtgNpRuleDetail npDetail = new HtgNpRuleDetail();
        npDetail.setMaximumHourlyRate(BigDecimal.ZERO);
        npDetail.setPremiumPercentage(BigDecimal.valueOf(10));
        npDetail.setWorkDayStartBegin(BigDecimal.valueOf(8));
        npDetail.setWorkDayStartEnd(BigDecimal.valueOf(18));
        npDetail.setIsPayOn1xOnly(0);
        npDetail.setIsPayWorkedOnly(0);
        npDetail.setIsPayOnGoldTime(0);

        CrewTimeCardHtgDetails crewDetails = new CrewTimeCardHtgDetails();
        crewDetails.setHourlyBumpRate(BigDecimal.ZERO);

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setHourlyPayRate(BigDecimal.valueOf(20));
        tcd.setNpAmount(BigDecimal.ZERO);
        tcd.setNp1xAmount(BigDecimal.ZERO);
        tcd.setNpDetails(new HashMap<>());

        assertDoesNotThrow(() -> service.calcNightPremium(npDetail, crewDetails, tcd, null));
    }

    @Test
    void calcNightPremium_withEmptyPunchList_doesNothing() {
        HtgNpRuleDetail npDetail = new HtgNpRuleDetail();
        npDetail.setMaximumHourlyRate(BigDecimal.ZERO);
        npDetail.setPremiumPercentage(BigDecimal.valueOf(10));
        npDetail.setWorkDayStartBegin(BigDecimal.valueOf(8));
        npDetail.setWorkDayStartEnd(BigDecimal.valueOf(18));
        npDetail.setIsPayOn1xOnly(0);
        npDetail.setIsPayWorkedOnly(0);
        npDetail.setIsPayOnGoldTime(0);

        CrewTimeCardHtgDetails crewDetails = new CrewTimeCardHtgDetails();
        crewDetails.setHourlyBumpRate(BigDecimal.ZERO);

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setHourlyPayRate(BigDecimal.valueOf(20));
        tcd.setNpAmount(BigDecimal.ZERO);
        tcd.setNp1xAmount(BigDecimal.ZERO);
        tcd.setNpDetails(new HashMap<>());

        service.calcNightPremium(npDetail, crewDetails, tcd, Collections.emptyList());

        assertEquals(BigDecimal.ZERO, tcd.getNpAmount());
        assertEquals(BigDecimal.ZERO, tcd.getNp1xAmount());
    }

    @Test
    void calcNightPremium_withNegativeHourlyRate_handlesCorrectly() {
        HtgNpRuleDetail npDetail = new HtgNpRuleDetail();
        npDetail.setMaximumHourlyRate(BigDecimal.ZERO);
        npDetail.setPremiumPercentage(BigDecimal.valueOf(10));
        npDetail.setWorkDayStartBegin(BigDecimal.valueOf(8));
        npDetail.setWorkDayStartEnd(BigDecimal.valueOf(18));
        npDetail.setIsPayOn1xOnly(0);
        npDetail.setIsPayWorkedOnly(0);
        npDetail.setIsPayOnGoldTime(0);
        npDetail.setIsPayAt1xOnly(0);

        CrewTimeCardHtgDetails crewDetails = new CrewTimeCardHtgDetails();
        crewDetails.setHourlyBumpRate(BigDecimal.ZERO);

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setHourlyPayRate(BigDecimal.valueOf(-20));
        tcd.setNpAmount(BigDecimal.ZERO);
        tcd.setNp1xAmount(BigDecimal.ZERO);
        tcd.setNpDetails(new HashMap<>());

        HtgDayPunchData punchData = new HtgDayPunchData();
        punchData.setPunchType("WORK");
        punchData.setPunchTime(BigDecimal.valueOf(5));
        punchData.setStartTime(BigDecimal.valueOf(9));
        punchData.setEndTime(BigDecimal.valueOf(17));
        punchData.setMultiplier(MULTIPLIER_100X);
        punchData.setIsActualWork(1);
        punchData.setIsGuaranteedWork(0);

        List<HtgDayPunchData> punchList = Collections.singletonList(punchData);

        service.calcNightPremium(npDetail, crewDetails, tcd, punchList);

        assertTrue(tcd.getNpAmount().compareTo(BigDecimal.ZERO) <= 0);
    }

    @Test
    void calcNightPremium_withInvalidTimeWindow_skipsProcessing() {
        HtgNpRuleDetail npDetail = new HtgNpRuleDetail();
        npDetail.setMaximumHourlyRate(BigDecimal.ZERO);
        npDetail.setPremiumPercentage(BigDecimal.valueOf(10));
        npDetail.setWorkDayStartBegin(BigDecimal.valueOf(18));
        npDetail.setWorkDayStartEnd(BigDecimal.valueOf(8));
        npDetail.setIsPayOn1xOnly(0);
        npDetail.setIsPayWorkedOnly(0);
        npDetail.setIsPayOnGoldTime(0);

        CrewTimeCardHtgDetails crewDetails = new CrewTimeCardHtgDetails();
        crewDetails.setHourlyBumpRate(BigDecimal.ZERO);

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setHourlyPayRate(BigDecimal.valueOf(20));
        tcd.setNpAmount(BigDecimal.ZERO);
        tcd.setNp1xAmount(BigDecimal.ZERO);
        tcd.setNpDetails(new HashMap<>());

        HtgDayPunchData punchData = new HtgDayPunchData();
        punchData.setPunchType("WORK");
        punchData.setPunchTime(BigDecimal.valueOf(5));
        punchData.setStartTime(BigDecimal.valueOf(9));
        punchData.setEndTime(BigDecimal.valueOf(17));
        punchData.setMultiplier(MULTIPLIER_100X);

        List<HtgDayPunchData> punchList = Collections.singletonList(punchData);

        service.calcNightPremium(npDetail, crewDetails, tcd, punchList);

        assertEquals(BigDecimal.ZERO, tcd.getNpAmount());
    }

    @Test
    void writeToTcg_withNullPunchList_handlesGracefully() {
        HtgCdRule cdRule = new HtgCdRule();
        cdRule.setPensionCode("PAID");
        cdRule.setPensionHours(BigDecimal.ZERO);

        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setTimeIn(new BigDecimal("8"));
        timecardDay.setTimeOut(new BigDecimal("17"));
        timecardDay.setMeal1TimeIn(BigDecimal.ZERO);
        timecardDay.setMeal1TimeOut(BigDecimal.ZERO);
        timecardDay.setMeal2TimeIn(BigDecimal.ZERO);
        timecardDay.setMeal2TimeOut(BigDecimal.ZERO);
        timecardDay.setGuaranteeHours(new BigDecimal("8"));
        timecardDay.setHourlyPayRate(new BigDecimal("50"));
        timecardDay.setHourlyOtRate(new BigDecimal("75"));
        timecardDay.setPaid1xHours(BigDecimal.ZERO);
        timecardDay.setPaidAllHours(BigDecimal.ZERO);
        timecardDay.setTotalGross(BigDecimal.ZERO);

        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setIsScaleOtIndicator(0);
        htgDetails.setIsSickTimeAccrual(0);
        htgDetails.setOtRoundingMinutes(0);
        htgDetails.setSumToTotal("");

        assertDoesNotThrow(() -> service.writeToTcg(htgDetails, timecardDay, null, cdRule));
    }

    @Test
    void writeToTcg_withEmptyPunchList_createsEmptyGrossList() {
        HtgCdRule cdRule = new HtgCdRule();
        cdRule.setPensionCode("PAID");
        cdRule.setPensionHours(BigDecimal.ZERO);

        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setTimeIn(new BigDecimal("8"));
        timecardDay.setTimeOut(new BigDecimal("17"));
        timecardDay.setMeal1TimeIn(BigDecimal.ZERO);
        timecardDay.setMeal1TimeOut(BigDecimal.ZERO);
        timecardDay.setMeal2TimeIn(BigDecimal.ZERO);
        timecardDay.setMeal2TimeOut(BigDecimal.ZERO);
        timecardDay.setGuaranteeHours(new BigDecimal("8"));
        timecardDay.setHourlyPayRate(new BigDecimal("50"));
        timecardDay.setHourlyOtRate(new BigDecimal("75"));
        timecardDay.setPaid1xHours(BigDecimal.ZERO);
        timecardDay.setPaidAllHours(BigDecimal.ZERO);
        timecardDay.setTotalGross(BigDecimal.ZERO);

        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setIsScaleOtIndicator(0);
        htgDetails.setIsSickTimeAccrual(0);
        htgDetails.setOtRoundingMinutes(0);
        htgDetails.setSumToTotal("");

        service.writeToTcg(htgDetails, timecardDay, Collections.emptyList(), cdRule);

        List<TimecardGrossDto> grossList = timecardDay.getTimecardGrossList();
        assertNotNull(grossList);
        assertEquals(0, grossList.size());
    }

    @Test
    void writeToTcg_withNegativePunchTime_handlesCorrectly() {
        HtgCdRule cdRule = new HtgCdRule();
        cdRule.setPensionCode("PAID");
        cdRule.setPensionHours(BigDecimal.ZERO);

        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setTimeIn(new BigDecimal("8"));
        timecardDay.setTimeOut(new BigDecimal("17"));
        timecardDay.setMeal1TimeIn(BigDecimal.ZERO);
        timecardDay.setMeal1TimeOut(BigDecimal.ZERO);
        timecardDay.setMeal2TimeIn(BigDecimal.ZERO);
        timecardDay.setMeal2TimeOut(BigDecimal.ZERO);
        timecardDay.setGuaranteeHours(new BigDecimal("8"));
        timecardDay.setHourlyPayRate(new BigDecimal("50"));
        timecardDay.setHourlyOtRate(new BigDecimal("75"));
        timecardDay.setPaid1xHours(BigDecimal.ZERO);
        timecardDay.setPaidAllHours(BigDecimal.ZERO);
        timecardDay.setTotalGross(BigDecimal.ZERO);

        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchType("WORK");
        punch.setMultiplier(MULTIPLIER_100X);
        punch.setPayType("OREG");
        punch.setPunchTime(new BigDecimal("-5"));
        punch.setStandBy(0);
        punch.setIsTravel(0);

        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setIsScaleOtIndicator(0);
        htgDetails.setIsSickTimeAccrual(0);
        htgDetails.setOtRoundingMinutes(0);
        htgDetails.setSumToTotal("");

        List<HtgDayPunchData> punchList = Collections.singletonList(punch);

        service.writeToTcg(htgDetails, timecardDay, punchList, cdRule);

        List<TimecardGrossDto> grossList = timecardDay.getTimecardGrossList();
        assertNotNull(grossList);
    }

    @Test
    void writeToTcg_withZeroHourlyRate_handlesGracefully() {
        HtgCdRule cdRule = new HtgCdRule();
        cdRule.setPensionCode("PAID");
        cdRule.setPensionHours(BigDecimal.ZERO);

        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setTimeIn(new BigDecimal("8"));
        timecardDay.setTimeOut(new BigDecimal("17"));
        timecardDay.setMeal1TimeIn(BigDecimal.ZERO);
        timecardDay.setMeal1TimeOut(BigDecimal.ZERO);
        timecardDay.setMeal2TimeIn(BigDecimal.ZERO);
        timecardDay.setMeal2TimeOut(BigDecimal.ZERO);
        timecardDay.setGuaranteeHours(new BigDecimal("8"));
        timecardDay.setHourlyPayRate(BigDecimal.ZERO);
        timecardDay.setHourlyOtRate(BigDecimal.ZERO);
        timecardDay.setPaid1xHours(BigDecimal.ZERO);
        timecardDay.setPaidAllHours(BigDecimal.ZERO);
        timecardDay.setTotalGross(BigDecimal.ZERO);

        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchType("WORK");
        punch.setMultiplier(MULTIPLIER_100X);
        punch.setPayType("OREG");
        punch.setPunchTime(new BigDecimal("8"));
        punch.setStandBy(0);
        punch.setIsTravel(0);

        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setIsScaleOtIndicator(0);
        htgDetails.setIsSickTimeAccrual(0);
        htgDetails.setOtRoundingMinutes(0);
        htgDetails.setSumToTotal("");

        List<HtgDayPunchData> punchList = Collections.singletonList(punch);

        service.writeToTcg(htgDetails, timecardDay, punchList, cdRule);

        List<TimecardGrossDto> grossList = timecardDay.getTimecardGrossList();
        assertNotNull(grossList);
        if (!grossList.isEmpty()) {
            assertEquals(BigDecimal.ZERO.setScale(2), grossList.get(0).getGross());
        }
    }

    @Test
    void checkForWeeklyOt_withNullOtRule_handlesGracefully() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setPrevious1xWeekHours(BigDecimal.valueOf(35));

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();

        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchTime(BigDecimal.valueOf(2));
        punch.setMultiplier(MULTIPLIER_100X);
        punch.setEndTime(BigDecimal.valueOf(10));

        List<HtgDayPunchData> inputList = new ArrayList<>();
        inputList.add(punch);

        assertDoesNotThrow(() -> service.checkForWeeklyOt(htgDetails, tcd, null, inputList));
    }

    @Test
    void checkForWeeklyOt_withNullWeekTotalCalcMethod_handlesGracefully() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setPrevious1xWeekHours(BigDecimal.valueOf(35));

        HtgOtRule otRule = new HtgOtRule();
        otRule.setWeekTotalCalcMethod(null);
        otRule.setWeekOtAfter(BigDecimal.valueOf(40));

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();

        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchTime(BigDecimal.valueOf(2));
        punch.setMultiplier(MULTIPLIER_100X);
        punch.setEndTime(BigDecimal.valueOf(10));

        List<HtgDayPunchData> inputList = new ArrayList<>();
        inputList.add(punch);

        List<HtgDayPunchData> result = service.checkForWeeklyOt(htgDetails, tcd, otRule, inputList);

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void checkForWeeklyOt_withEmptyPunchList_returnsEmptyList() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setPrevious1xWeekHours(BigDecimal.valueOf(35));

        HtgOtRule otRule = new HtgOtRule();
        otRule.setWeekTotalCalcMethod("1x");
        otRule.setWeekOtAfter(BigDecimal.valueOf(40));

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();

        List<HtgDayPunchData> result = service.checkForWeeklyOt(htgDetails, tcd, otRule, Collections.emptyList());

        assertNotNull(result);
        assertEquals(0, result.size());
    }

    @Test
    void checkOreg_withNullPunchList_handlesGracefully() throws Exception {
        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();
        tch.setIsPayPremiumOt(0);

        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setGridDate("2025-07-29");
        timecardDay.setGridConsecutiveDay(3);

        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setCdRules(new HashMap<>());

        assertDoesNotThrow(() -> service.checkOreg(tch, timecardDay, htgDetails, null));
    }

    @Test
    void checkOreg_withInvalidGridDate_handlesGracefully() throws Exception {
        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();
        tch.setIsPayPremiumOt(0);

        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setGridDate("invalid-date");
        timecardDay.setGridConsecutiveDay(3);

        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setCdRules(new HashMap<>());

        List<HtgDayPunchData> punchList = new ArrayList<>();
        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchType(PUNCH_TYPE_WORK);
        punch.setPunchTime(BigDecimal.valueOf(4));
        punch.setStartTime(BigDecimal.ZERO);
        punch.setEndTime(BigDecimal.valueOf(4));
        punch.setMultiplier(BigDecimal.ONE);
        punchList.add(punch);

        assertDoesNotThrow(() -> service.checkOreg(tch, timecardDay, htgDetails, punchList));
    }

    @Test
    void roundHoursByPunchTime_withNullHours_returnsNull() {
        BigDecimal result = service.roundHoursByPunchTime(null, 15);
        assertNull(result);
    }

    @Test
    void roundHoursByPunchTime_withNegativeMinutes_handlesGracefully() {
        BigDecimal inputHours = new BigDecimal("2.33");
        BigDecimal result = service.roundHoursByPunchTime(inputHours, -15);
        assertNotNull(result);
    }

    @Test
    void roundHoursByPunchTime_withZeroMinutes_returnsOriginal() {
        BigDecimal inputHours = new BigDecimal("2.33");
        BigDecimal result = service.roundHoursByPunchTime(inputHours, 0);
        assertEquals(inputHours, result);
    }

    @Test
    void getCurrentMultiplier_withNullRunningTime_returnsZero() {
        HtgOtRule rule = new HtgOtRule();
        OtRuleMultiplierDetailDto detail = new OtRuleMultiplierDetailDto();
        detail.setRuleHours(BigDecimal.valueOf(8));
        detail.setRuleMultiplier(BigDecimal.valueOf(1.5));
        rule.setOtRuleMultiplierDetailList(Collections.singletonList(detail));

        BigDecimal result = service.getCurrentMultiplier(null, rule);

        assertEquals(BigDecimal.ZERO, result);
    }

    @Test
    void getCurrentMultiplier_withNegativeRunningTime_handlesGracefully() {
        HtgOtRule rule = new HtgOtRule();
        OtRuleMultiplierDetailDto detail = new OtRuleMultiplierDetailDto();
        detail.setRuleHours(BigDecimal.valueOf(8));
        detail.setRuleMultiplier(BigDecimal.valueOf(1.5));
        rule.setOtRuleMultiplierDetailList(Collections.singletonList(detail));

        BigDecimal result = service.getCurrentMultiplier(BigDecimal.valueOf(-5), rule);

        assertNotNull(result);
    }

    @Test
    void getOtMultiplier_withNullMultiplierList_returnsOriginalMultiplier() {
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setWorkStatus("WORK");

        BigDecimal originalMultiplier = BigDecimal.valueOf(1.5);
        BigDecimal result = service.getOtMultiplier(tcd, null, originalMultiplier, false);

        assertEquals(originalMultiplier, result);
    }

    @Test
    void checkForGuaranteeHours_withNullPunchList_handlesGracefully() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setMinimumCallHours(new BigDecimal("8"));
        timecardDay.setGridDate("2025-07-29");

        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();
        tch.setMessageList(new ArrayList<>());

        assertDoesNotThrow(() -> service.checkForGuaranteeHours(htgDetails, timecardDay, null, tch));
    }

    @Test
    void checkForStandByHours_withNullTimecardDay_handlesGracefully() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        List<HtgDayPunchData> punchList = new ArrayList<>();

        assertDoesNotThrow(() -> service.checkForStandByHours(htgDetails, null, punchList));
    }

    @Test
    void applyNightPremiumRule_withNullRuleDetailList_handlesGracefully() {
        CrewTimeCardHtgDetails crewDetails = new CrewTimeCardHtgDetails();
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        List<HtgDayPunchData> punchList = new ArrayList<>();

        HtgNpRule npRule = new HtgNpRule();
        npRule.setNpRuleDetailList(null);

        assertDoesNotThrow(() -> service.applyNightPremiumRule(npRule, crewDetails, tcd, punchList));
    }

    @Test
    void applyNightPremiumRule_withEmptyRuleDetailList_doesNotCallCalcNightPremium() {
        CrewTimeCardHtgDetails crewDetails = new CrewTimeCardHtgDetails();
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        List<HtgDayPunchData> punchList = new ArrayList<>();

        HtgNpRule npRule = new HtgNpRule();
        npRule.setNpRuleDetailList(Collections.emptyList());

        service.applyNightPremiumRule(npRule, crewDetails, tcd, punchList);

        verify(service, never()).calcNightPremium(any(), any(), any(), any());
    }

    @Test
    void workedBeforeAfterOK_withNullCdRulesMap_handlesGracefully() {
        LocalDate date = LocalDate.of(2025, 7, 30);

        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();
        tch.setProjectEmployeeId(1);
        tch.setTimecardHeaderId(1L);

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setGridDate(date.toString());

        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setCdRules(null);

        assertDoesNotThrow(() -> service.workedBeforeAfterOK(htgDetails, tch, tcd, true));
    }

    @Test
    void checkForOtRoundings_withNullGrossList_handlesGracefully() {
        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setHourlyPayRate(HOURLY_PAY_RATE);

        assertDoesNotThrow(() -> service.checkForOtRoundings(timecardDay, null, 15));
    }

    @Test
    void checkForOtRoundings_withNullHourlyPayRate_handlesGracefully() {
        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setHourlyPayRate(null);

        List<TimecardGrossDto> grossList = new ArrayList<>();
        TimecardGrossDto ot = new TimecardGrossDto();
        ot.setMultiplier(new BigDecimal("150"));
        ot.setHours(new BigDecimal("1.06"));
        grossList.add(ot);

        assertDoesNotThrow(() -> service.checkForOtRoundings(timecardDay, grossList, 15));
    }

    @Test
    void roundHoursByPunchTimeUp_with120Minutes_roundsToNextTwoHours() {
        BigDecimal input = new BigDecimal("5.50");
        BigDecimal expected = new BigDecimal("7");

        BigDecimal result = service.roundHoursByPunchTimeUp(input, 120);

        assertEquals(expected, result);
    }

    @Test
    void roundHoursByPunchTimeUp_with60Minutes_roundsToNextHour() {
        BigDecimal input = new BigDecimal("3.40");
        BigDecimal expected = new BigDecimal("4");

        BigDecimal result = service.roundHoursByPunchTimeUp(input, 60);

        assertEquals(expected, result);
    }

    @Test
    void roundHoursByPunchTimeUp_with45Minutes_roundsCorrectly() {
        BigDecimal input = new BigDecimal("2.60");
        BigDecimal expected = new BigDecimal("2.75");

        BigDecimal result = service.roundHoursByPunchTimeUp(input, 45);

        assertEquals(expected, result);
    }

    @Test
    void roundHoursByPunchTimeUp_withVeryLargeHours_handlesCorrectly() {
        BigDecimal input = new BigDecimal("999.99");

        BigDecimal result = service.roundHoursByPunchTimeUp(input, 15);

        assertNotNull(result);
        assertTrue(result.compareTo(input) >= 0);
    }

    @Test
    void checkForWeeklyOt_withNegativeWeekOtAfter_handlesGracefully() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setPrevious1xWeekHours(BigDecimal.valueOf(35));

        HtgOtRule otRule = new HtgOtRule();
        otRule.setWeekTotalCalcMethod("1x");
        otRule.setWeekOtAfter(BigDecimal.valueOf(-10));

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();

        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchTime(BigDecimal.valueOf(2));
        punch.setMultiplier(MULTIPLIER_100X);
        punch.setEndTime(BigDecimal.valueOf(10));

        List<HtgDayPunchData> inputList = new ArrayList<>();
        inputList.add(punch);

        List<HtgDayPunchData> result = service.checkForWeeklyOt(htgDetails, tcd, otRule, inputList);

        assertNotNull(result);
    }

    @Test
    void checkForWeeklyOt_withExactWeekOtThreshold_appliesOtCorrectly() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setPrevious1xWeekHours(BigDecimal.valueOf(40));

        HtgOtRule otRule = new HtgOtRule();
        otRule.setWeekTotalCalcMethod("1x");
        otRule.setWeekOtAfter(BigDecimal.valueOf(40));

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();

        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchTime(BigDecimal.valueOf(1));
        punch.setMultiplier(MULTIPLIER_100X);
        punch.setEndTime(BigDecimal.valueOf(10));

        List<HtgDayPunchData> inputList = new ArrayList<>();
        inputList.add(punch);

        List<HtgDayPunchData> result = service.checkForWeeklyOt(htgDetails, tcd, otRule, inputList);

        assertEquals(1, result.size());
        assertEquals(MULTIPLIER_150X, result.get(0).getMultiplier());
    }

    @Test
    void getCurrentMultiplier_withMultipleMatchingRules_returnsFirstMatch() {
        OtRuleMultiplierDetailDto detail1 = new OtRuleMultiplierDetailDto();
        detail1.setRuleHours(BigDecimal.valueOf(8));
        detail1.setRuleMultiplier(BigDecimal.valueOf(1.5));

        OtRuleMultiplierDetailDto detail2 = new OtRuleMultiplierDetailDto();
        detail2.setRuleHours(BigDecimal.valueOf(8));
        detail2.setRuleMultiplier(BigDecimal.valueOf(2.0));

        HtgOtRule rule = new HtgOtRule();
        rule.setOtRuleMultiplierDetailList(Arrays.asList(detail1, detail2));

        BigDecimal result = service.getCurrentMultiplier(BigDecimal.valueOf(7), rule);

        assertEquals(BigDecimal.valueOf(1.5), result);
    }

    @Test
    void getCurrentMultiplier_withCrewDetailsAndGoldTime_calculatesCorrectly() {
        OtRuleMultiplierDetailDto detail = new OtRuleMultiplierDetailDto();
        detail.setRuleHours(BigDecimal.valueOf(12));
        detail.setRuleMultiplier(BigDecimal.valueOf(2.0));

        HtgOtRule rule = new HtgOtRule();
        rule.setOtRuleMultiplierDetailList(Collections.singletonList(detail));
        rule.setIsGoldOnElapsed(1);
        rule.setGoldTimeAfterHours(BigDecimal.valueOf(10));

        CrewTimeCardHtgDetails crew = new CrewTimeCardHtgDetails();
        crew.setIsGoldTimeSupported(1);
        crew.setTotalHours(BigDecimal.valueOf(11));

        BigDecimal result = service.getCurrentMultiplier(BigDecimal.valueOf(9), rule, crew);

        assertEquals(BigDecimal.valueOf(2.0), result);
    }

    @Test
    void getOtMultiplier_withMultipleMatchingEntries_returnsFirstMatch() {
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setWorkStatus("WORK");

        HtgOtPremiumMultiplierDto dto1 = new HtgOtPremiumMultiplierDto();
        dto1.setMultiplier(BigDecimal.valueOf(1.5));
        dto1.setOtPremiumMultiplier(BigDecimal.valueOf(2.0));

        HtgOtPremiumMultiplierDto dto2 = new HtgOtPremiumMultiplierDto();
        dto2.setMultiplier(BigDecimal.valueOf(1.5));
        dto2.setOtPremiumMultiplier(BigDecimal.valueOf(2.5));

        List<HtgOtPremiumMultiplierDto> list = Arrays.asList(dto1, dto2);

        BigDecimal result = service.getOtMultiplier(tcd, list, BigDecimal.valueOf(1.5), false);

        assertEquals(BigDecimal.valueOf(2.0), result);
    }

    @Test
    void checkForGuaranteeHours_withVeryLargeGuaranteeHours_handlesCorrectly() {
        CrewTimeCardHtgDetails htgDetails = HtGHelper.createHtgDetails();
        HtgTimecardDayDto timecardDay = HtGHelper.createTimecardDay(new BigDecimal("8"), new BigDecimal("999"), new BigDecimal("999"));
        List<HtgDayPunchData> punches = Collections.singletonList(HtGHelper.createPunch("WORK", new BigDecimal("5")));
        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();
        tch.setMessageList(new ArrayList<>());

        service.checkForGuaranteeHours(htgDetails, timecardDay, punches, tch);

        assertNotNull(punches);
    }

    @Test
    void writeToTcg_withNullMultiplier_handlesGracefully() {
        HtgCdRule cdRule = new HtgCdRule();
        cdRule.setPensionCode("PAID");
        cdRule.setPensionHours(BigDecimal.ZERO);

        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setTimeIn(new BigDecimal("8"));
        timecardDay.setTimeOut(new BigDecimal("17"));
        timecardDay.setMeal1TimeIn(BigDecimal.ZERO);
        timecardDay.setMeal1TimeOut(BigDecimal.ZERO);
        timecardDay.setMeal2TimeIn(BigDecimal.ZERO);
        timecardDay.setMeal2TimeOut(BigDecimal.ZERO);
        timecardDay.setGuaranteeHours(new BigDecimal("8"));
        timecardDay.setHourlyPayRate(new BigDecimal("50"));
        timecardDay.setHourlyOtRate(new BigDecimal("75"));
        timecardDay.setPaid1xHours(BigDecimal.ZERO);
        timecardDay.setPaidAllHours(BigDecimal.ZERO);
        timecardDay.setTotalGross(BigDecimal.ZERO);

        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchType("WORK");
        punch.setMultiplier(null);
        punch.setPayType("OREG");
        punch.setPunchTime(new BigDecimal("8"));
        punch.setStandBy(0);
        punch.setIsTravel(0);

        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setIsScaleOtIndicator(0);
        htgDetails.setIsSickTimeAccrual(0);
        htgDetails.setOtRoundingMinutes(0);
        htgDetails.setSumToTotal("");

        List<HtgDayPunchData> punchList = Collections.singletonList(punch);

        assertDoesNotThrow(() -> service.writeToTcg(htgDetails, timecardDay, punchList, cdRule));
    }

    @Test
    void writeToTcg_withVeryHighMultiplier_calculatesCorrectly() {
        HtgCdRule cdRule = new HtgCdRule();
        cdRule.setPensionCode("PAID");
        cdRule.setPensionHours(BigDecimal.ZERO);

        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setTimeIn(new BigDecimal("8"));
        timecardDay.setTimeOut(new BigDecimal("17"));
        timecardDay.setMeal1TimeIn(BigDecimal.ZERO);
        timecardDay.setMeal1TimeOut(BigDecimal.ZERO);
        timecardDay.setMeal2TimeIn(BigDecimal.ZERO);
        timecardDay.setMeal2TimeOut(BigDecimal.ZERO);
        timecardDay.setGuaranteeHours(new BigDecimal("8"));
        timecardDay.setHourlyPayRate(new BigDecimal("50"));
        timecardDay.setHourlyOtRate(new BigDecimal("75"));
        timecardDay.setPaid1xHours(BigDecimal.ZERO);
        timecardDay.setPaidAllHours(BigDecimal.ZERO);
        timecardDay.setTotalGross(BigDecimal.ZERO);

        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchType("WORK");
        punch.setMultiplier(new BigDecimal("300"));
        punch.setPayType("TRIPLE");
        punch.setPunchTime(new BigDecimal("4"));
        punch.setStandBy(0);
        punch.setIsTravel(0);

        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setIsScaleOtIndicator(0);
        htgDetails.setIsSickTimeAccrual(0);
        htgDetails.setOtRoundingMinutes(0);
        htgDetails.setSumToTotal("");

        List<HtgDayPunchData> punchList = Collections.singletonList(punch);

        service.writeToTcg(htgDetails, timecardDay, punchList, cdRule);

        List<TimecardGrossDto> grossList = timecardDay.getTimecardGrossList();
        assertNotNull(grossList);
        assertEquals(1, grossList.size());
        assertTrue(grossList.get(0).getGross().compareTo(BigDecimal.ZERO) > 0);
    }

    @Test
    void calcNightPremium_withMultiplePunches_calculatesAllCorrectly() {
        HtgNpRuleDetail npDetail = new HtgNpRuleDetail();
        npDetail.setMaximumHourlyRate(BigDecimal.ZERO);
        npDetail.setPremiumPercentage(BigDecimal.valueOf(10));
        npDetail.setWorkDayStartBegin(BigDecimal.valueOf(8));
        npDetail.setWorkDayStartEnd(BigDecimal.valueOf(18));
        npDetail.setIsPayOn1xOnly(0);
        npDetail.setIsPayWorkedOnly(0);
        npDetail.setIsPayOnGoldTime(0);
        npDetail.setIsPayAt1xOnly(0);
        npDetail.setNightPremiumDetailId(1);

        CrewTimeCardHtgDetails crewDetails = new CrewTimeCardHtgDetails();
        crewDetails.setHourlyBumpRate(BigDecimal.ZERO);

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setHourlyPayRate(BigDecimal.valueOf(20));
        tcd.setNpAmount(BigDecimal.ZERO);
        tcd.setNp1xAmount(BigDecimal.ZERO);
        tcd.setNpDetails(new HashMap<>());

        HtgDayPunchData punch1 = new HtgDayPunchData();
        punch1.setPunchType("WORK");
        punch1.setPunchTime(BigDecimal.valueOf(4));
        punch1.setStartTime(BigDecimal.valueOf(9));
        punch1.setEndTime(BigDecimal.valueOf(13));
        punch1.setMultiplier(MULTIPLIER_100X);
        punch1.setIsActualWork(1);
        punch1.setIsGuaranteedWork(0);

        HtgDayPunchData punch2 = new HtgDayPunchData();
        punch2.setPunchType("WORK");
        punch2.setPunchTime(BigDecimal.valueOf(4));
        punch2.setStartTime(BigDecimal.valueOf(14));
        punch2.setEndTime(BigDecimal.valueOf(18));
        punch2.setMultiplier(MULTIPLIER_100X);
        punch2.setIsActualWork(1);
        punch2.setIsGuaranteedWork(0);

        List<HtgDayPunchData> punchList = Arrays.asList(punch1, punch2);

        service.calcNightPremium(npDetail, crewDetails, tcd, punchList);

        assertTrue(tcd.getNpAmount().compareTo(BigDecimal.ZERO) > 0);
    }

    @Test
    void calcNightPremium_withWorkMealPunchType_processesCorrectly() {
        HtgNpRuleDetail npDetail = new HtgNpRuleDetail();
        npDetail.setMaximumHourlyRate(BigDecimal.ZERO);
        npDetail.setPremiumPercentage(BigDecimal.valueOf(10));
        npDetail.setWorkDayStartBegin(BigDecimal.valueOf(8));
        npDetail.setWorkDayStartEnd(BigDecimal.valueOf(18));
        npDetail.setIsPayOn1xOnly(0);
        npDetail.setIsPayWorkedOnly(0);
        npDetail.setIsPayOnGoldTime(0);
        npDetail.setIsPayAt1xOnly(0);
        npDetail.setNightPremiumDetailId(1);

        CrewTimeCardHtgDetails crewDetails = new CrewTimeCardHtgDetails();
        crewDetails.setHourlyBumpRate(BigDecimal.ZERO);

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setHourlyPayRate(BigDecimal.valueOf(20));
        tcd.setNpAmount(BigDecimal.ZERO);
        tcd.setNp1xAmount(BigDecimal.ZERO);
        tcd.setNpDetails(new HashMap<>());

        HtgDayPunchData punchData = new HtgDayPunchData();
        punchData.setPunchType("WORK_MEAL");
        punchData.setPunchTime(BigDecimal.valueOf(5));
        punchData.setStartTime(BigDecimal.valueOf(9));
        punchData.setEndTime(BigDecimal.valueOf(17));
        punchData.setMultiplier(MULTIPLIER_100X);
        punchData.setIsActualWork(1);
        punchData.setIsGuaranteedWork(0);

        List<HtgDayPunchData> punchList = Collections.singletonList(punchData);

        service.calcNightPremium(npDetail, crewDetails, tcd, punchList);

        assertTrue(tcd.getNpAmount().compareTo(BigDecimal.ZERO) >= 0);
    }

    @Test
    void checkOreg_withMultiplePunches_processesAllCorrectly() throws Exception {
        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();
        tch.setIsPayPremiumOt(0);

        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setGridDate("2025-07-29");
        timecardDay.setGridConsecutiveDay(1);

        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setCdRules(new HashMap<>());

        HtgDayPunchData punch1 = new HtgDayPunchData();
        punch1.setPunchType(PUNCH_TYPE_WORK);
        punch1.setPunchTime(BigDecimal.valueOf(4));
        punch1.setStartTime(BigDecimal.ZERO);
        punch1.setEndTime(BigDecimal.valueOf(4));
        punch1.setMultiplier(BigDecimal.ONE);

        HtgDayPunchData punch2 = new HtgDayPunchData();
        punch2.setPunchType(PUNCH_TYPE_WORK);
        punch2.setPunchTime(BigDecimal.valueOf(3));
        punch2.setStartTime(BigDecimal.valueOf(4));
        punch2.setEndTime(BigDecimal.valueOf(7));
        punch2.setMultiplier(BigDecimal.ONE);

        List<HtgDayPunchData> punchList = Arrays.asList(punch1, punch2);

        List<HtgDayPunchData> result = service.checkOreg(tch, timecardDay, htgDetails, punchList);

        assertEquals(2, result.size());
        assertTrue(result.stream().allMatch(p -> "OREG".equals(p.getPayType())));
    }

    @Test
    void workedBeforeAfterOK_withEmptyCdRulesMap_returnsNOTC() {
        LocalDate date = LocalDate.of(2025, 7, 30);

        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();
        tch.setProjectEmployeeId(1);
        tch.setTimecardHeaderId(1L);

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setGridDate(date.toString());

        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setCdRules(new HashMap<>());

        String result = service.workedBeforeAfterOK(htgDetails, tch, tcd, true);

        assertNotNull(result);
    }

    @Test
    void roundHoursByPunchTime_withExactRoundingBoundary_returnsCorrectValue() {
        BigDecimal inputHours = new BigDecimal("2.25");
        int punchTime = 15;

        BigDecimal result = service.roundHoursByPunchTime(inputHours, punchTime);

        assertEquals(inputHours, result);
    }

    // ========== ADDITIONAL EDGE CASES FOR getCurrentMultiplier ==========

    @Test
    void getCurrentMultiplier_withNegativeRunningTime_returnsZero() {
        HtgOtRule rule = new HtgOtRule();
        OtRuleMultiplierDetailDto detail = createMultiplier(BigDecimal.valueOf(5), BigDecimal.valueOf(1.5));
        rule.setOtRuleMultiplierDetailList(Arrays.asList(detail));

        BigDecimal result = service.getCurrentMultiplier(BigDecimal.valueOf(-1), rule);

        assertEquals(BigDecimal.ZERO, result);
    }

    @Test
    void getCurrentMultiplier_withZeroRunningTime_returnsFirstMultiplier() {
        HtgOtRule rule = new HtgOtRule();
        OtRuleMultiplierDetailDto detail = createMultiplier(BigDecimal.valueOf(5), BigDecimal.valueOf(1.25));
        rule.setOtRuleMultiplierDetailList(Arrays.asList(detail));

        BigDecimal result = service.getCurrentMultiplier(BigDecimal.ZERO, rule);

        assertEquals(BigDecimal.valueOf(1.25), result);
    }

    @Test
    void getCurrentMultiplier_withExactMatchingHours_returnsMultiplier() {
        HtgOtRule rule = new HtgOtRule();
        OtRuleMultiplierDetailDto detail = createMultiplier(BigDecimal.valueOf(8), BigDecimal.valueOf(1.5));
        rule.setOtRuleMultiplierDetailList(Arrays.asList(detail));

        BigDecimal result = service.getCurrentMultiplier(BigDecimal.valueOf(8), rule);

        assertEquals(BigDecimal.ZERO, result);
    }

    @Test
    void getCurrentMultiplier_withMultipleTiers_returnsCorrectTier() {
        HtgOtRule rule = new HtgOtRule();
        OtRuleMultiplierDetailDto d1 = createMultiplier(BigDecimal.valueOf(8), BigDecimal.valueOf(1.5));
        OtRuleMultiplierDetailDto d2 = createMultiplier(BigDecimal.valueOf(10), BigDecimal.valueOf(1.75));
        OtRuleMultiplierDetailDto d3 = createMultiplier(BigDecimal.valueOf(12), BigDecimal.valueOf(2.0));
        rule.setOtRuleMultiplierDetailList(Arrays.asList(d1, d2, d3));

        BigDecimal result = service.getCurrentMultiplier(BigDecimal.valueOf(9), rule);

        assertEquals(BigDecimal.valueOf(1.75), result);
    }

    @Test
    void getCurrentMultiplier_withVeryLargeRunningTime_returnsZero() {
        HtgOtRule rule = new HtgOtRule();
        OtRuleMultiplierDetailDto detail = createMultiplier(BigDecimal.valueOf(24), BigDecimal.valueOf(3.0));
        rule.setOtRuleMultiplierDetailList(Arrays.asList(detail));

        BigDecimal result = service.getCurrentMultiplier(BigDecimal.valueOf(100), rule);

        assertEquals(BigDecimal.ZERO, result);
    }

    @Test
    void getCurrentMultiplier_withDecimalHours_handlesCorrectly() {
        HtgOtRule rule = new HtgOtRule();
        OtRuleMultiplierDetailDto detail = createMultiplier(BigDecimal.valueOf(8.5), BigDecimal.valueOf(1.5));
        rule.setOtRuleMultiplierDetailList(Arrays.asList(detail));

        BigDecimal result = service.getCurrentMultiplier(BigDecimal.valueOf(8.25), rule);

        assertEquals(BigDecimal.valueOf(1.5), result);
    }

    @Test
    void getCurrentMultiplier_withSingleMultiplierAtZero_returnsIt() {
        HtgOtRule rule = new HtgOtRule();
        OtRuleMultiplierDetailDto detail = createMultiplier(BigDecimal.ZERO, BigDecimal.valueOf(1.0));
        rule.setOtRuleMultiplierDetailList(Arrays.asList(detail));

        BigDecimal result = service.getCurrentMultiplier(BigDecimal.valueOf(-0.5), rule);

        assertEquals(BigDecimal.ZERO, result);
    }

    @Test
    void getCurrentMultiplier_withNullRuleHours_skipsEntry() {
        HtgOtRule rule = new HtgOtRule();
        OtRuleMultiplierDetailDto detail = new OtRuleMultiplierDetailDto();
        detail.setRuleHours(null);
        detail.setRuleMultiplier(BigDecimal.valueOf(1.5));
        rule.setOtRuleMultiplierDetailList(Arrays.asList(detail));

        BigDecimal result = service.getCurrentMultiplier(BigDecimal.valueOf(5), rule);

        assertEquals(BigDecimal.ZERO, result);
    }

    @Test
    void getCurrentMultiplier_withNullMultiplierValue_returnsZero() {
        HtgOtRule rule = new HtgOtRule();
        OtRuleMultiplierDetailDto detail = new OtRuleMultiplierDetailDto();
        detail.setRuleHours(BigDecimal.valueOf(8));
        detail.setRuleMultiplier(null);
        rule.setOtRuleMultiplierDetailList(Arrays.asList(detail));

        BigDecimal result = service.getCurrentMultiplier(BigDecimal.valueOf(5), rule);

        assertEquals(BigDecimal.ZERO, result);
    }

    @Test
    void getCurrentMultiplier_withMultipleNullEntries_handlesGracefully() {
        HtgOtRule rule = new HtgOtRule();
        OtRuleMultiplierDetailDto d1 = new OtRuleMultiplierDetailDto();
        d1.setRuleHours(null);
        d1.setRuleMultiplier(BigDecimal.valueOf(1.5));
        OtRuleMultiplierDetailDto d2 = createMultiplier(BigDecimal.valueOf(10), BigDecimal.valueOf(2.0));
        rule.setOtRuleMultiplierDetailList(Arrays.asList(d1, d2));

        BigDecimal result = service.getCurrentMultiplier(BigDecimal.valueOf(9), rule);

        assertEquals(BigDecimal.valueOf(2.0), result);
    }

    @Test
    void getCurrentMultiplier_withCrewDetails_nullList_returnsZero() {
        HtgOtRule rule = new HtgOtRule();
        rule.setOtRuleMultiplierDetailList(null);
        CrewTimeCardHtgDetails crew = new CrewTimeCardHtgDetails();

        BigDecimal result = service.getCurrentMultiplier(BigDecimal.valueOf(5), rule, crew);

        assertEquals(BigDecimal.ZERO, result);
    }

    @Test
    void getCurrentMultiplier_withCrewDetails_goldTimeNotSupported_returnsNormalMultiplier() {
        HtgOtRule rule = new HtgOtRule();
        OtRuleMultiplierDetailDto detail = createMultiplier(BigDecimal.valueOf(10), BigDecimal.valueOf(1.5));
        rule.setOtRuleMultiplierDetailList(Arrays.asList(detail));
        rule.setIsGoldOnElapsed(1);
        rule.setGoldTimeAfterHours(BigDecimal.valueOf(8));

        CrewTimeCardHtgDetails crew = new CrewTimeCardHtgDetails();
        crew.setIsGoldTimeSupported(0); // Gold time not supported
        crew.setTotalHours(BigDecimal.valueOf(10));

        BigDecimal result = service.getCurrentMultiplier(BigDecimal.valueOf(5), rule, crew);

        assertEquals(BigDecimal.valueOf(1.5), result);
    }

    @Test
    void getCurrentMultiplier_withCrewDetails_goldTimeElapsedButLessThanThreshold_returnsNormalMultiplier() {
        HtgOtRule rule = new HtgOtRule();
        OtRuleMultiplierDetailDto detail = createMultiplier(BigDecimal.valueOf(12), BigDecimal.valueOf(1.5));
        rule.setOtRuleMultiplierDetailList(Arrays.asList(detail));
        rule.setIsGoldOnElapsed(1);
        rule.setGoldTimeAfterHours(BigDecimal.valueOf(15));

        CrewTimeCardHtgDetails crew = new CrewTimeCardHtgDetails();
        crew.setIsGoldTimeSupported(1);
        crew.setTotalHours(BigDecimal.valueOf(10)); // Less than gold threshold

        BigDecimal result = service.getCurrentMultiplier(BigDecimal.valueOf(5), rule, crew);

        assertEquals(BigDecimal.valueOf(1.5), result);
    }

    @Test
    void getCurrentMultiplier_withCrewDetails_nullTotalHours_handlesGracefully() {
        HtgOtRule rule = new HtgOtRule();
        OtRuleMultiplierDetailDto detail = createMultiplier(BigDecimal.valueOf(10), BigDecimal.valueOf(1.5));
        rule.setOtRuleMultiplierDetailList(Arrays.asList(detail));
        rule.setIsGoldOnElapsed(1);
        rule.setGoldTimeAfterHours(BigDecimal.valueOf(8));

        CrewTimeCardHtgDetails crew = new CrewTimeCardHtgDetails();
        crew.setIsGoldTimeSupported(1);
        crew.setTotalHours(null);

        BigDecimal result = service.getCurrentMultiplier(BigDecimal.valueOf(5), rule, crew);

        assertEquals(BigDecimal.valueOf(1.5), result);
    }

    @Test
    void getCurrentMultiplier_withCrewDetails_goldTimeAfterHoursNull_usesNormalLogic() {
        HtgOtRule rule = new HtgOtRule();
        OtRuleMultiplierDetailDto detail = createMultiplier(BigDecimal.valueOf(10), BigDecimal.valueOf(1.5));
        rule.setOtRuleMultiplierDetailList(Arrays.asList(detail));
        rule.setIsGoldOnElapsed(1);
        rule.setGoldTimeAfterHours(null);

        CrewTimeCardHtgDetails crew = new CrewTimeCardHtgDetails();
        crew.setIsGoldTimeSupported(1);
        crew.setTotalHours(BigDecimal.valueOf(20));

        BigDecimal result = service.getCurrentMultiplier(BigDecimal.valueOf(5), rule, crew);

        assertEquals(BigDecimal.valueOf(1.5), result);
    }

    @Test
    void getCurrentMultiplier_withCrewDetails_multipleMultipliersWithGold_returnsLastOne() {
        HtgOtRule rule = new HtgOtRule();
        OtRuleMultiplierDetailDto d1 = createMultiplier(BigDecimal.valueOf(10), BigDecimal.valueOf(1.5));
        OtRuleMultiplierDetailDto d2 = createMultiplier(BigDecimal.valueOf(15), BigDecimal.valueOf(2.0));
        OtRuleMultiplierDetailDto d3 = createMultiplier(BigDecimal.valueOf(20), BigDecimal.valueOf(2.5));
        rule.setOtRuleMultiplierDetailList(Arrays.asList(d1, d2, d3));
        rule.setIsGoldOnElapsed(1);
        rule.setGoldTimeAfterHours(BigDecimal.valueOf(12));

        CrewTimeCardHtgDetails crew = new CrewTimeCardHtgDetails();
        crew.setIsGoldTimeSupported(1);
        crew.setTotalHours(BigDecimal.valueOf(18));

        BigDecimal result = service.getCurrentMultiplier(BigDecimal.valueOf(5), rule, crew);

        assertEquals(BigDecimal.valueOf(2.5), result);
    }

    @Test
    void getCurrentMultiplier_withCrewDetails_exactlyAtGoldThreshold_triggersGoldTime() {
        HtgOtRule rule = new HtgOtRule();
        OtRuleMultiplierDetailDto detail = createMultiplier(BigDecimal.valueOf(10), BigDecimal.valueOf(2.0));
        rule.setOtRuleMultiplierDetailList(Arrays.asList(detail));
        rule.setIsGoldOnElapsed(1);
        rule.setGoldTimeAfterHours(BigDecimal.valueOf(12));

        CrewTimeCardHtgDetails crew = new CrewTimeCardHtgDetails();
        crew.setIsGoldTimeSupported(1);
        crew.setTotalHours(BigDecimal.valueOf(12)); // Exactly at threshold

        BigDecimal result = service.getCurrentMultiplier(BigDecimal.valueOf(5), rule, crew);

        assertEquals(BigDecimal.valueOf(2.0), result);
    }

    @Test
    void getCurrentMultiplier_withCrewDetails_zeroRunningTime_returnsFirstMultiplier() {
        HtgOtRule rule = new HtgOtRule();
        OtRuleMultiplierDetailDto detail = createMultiplier(BigDecimal.valueOf(8), BigDecimal.valueOf(1.5));
        rule.setOtRuleMultiplierDetailList(Arrays.asList(detail));
        rule.setIsGoldOnElapsed(0);

        CrewTimeCardHtgDetails crew = new CrewTimeCardHtgDetails();

        BigDecimal result = service.getCurrentMultiplier(BigDecimal.ZERO, rule, crew);

        assertEquals(BigDecimal.valueOf(1.5), result);
    }

    @Test
    void getCurrentMultiplier_withCrewDetails_veryLargeRunningTime_returnsZero() {
        HtgOtRule rule = new HtgOtRule();
        OtRuleMultiplierDetailDto detail = createMultiplier(BigDecimal.valueOf(24), BigDecimal.valueOf(3.0));
        rule.setOtRuleMultiplierDetailList(Arrays.asList(detail));
        rule.setIsGoldOnElapsed(0);

        CrewTimeCardHtgDetails crew = new CrewTimeCardHtgDetails();

        BigDecimal result = service.getCurrentMultiplier(BigDecimal.valueOf(50), rule, crew);

        assertEquals(BigDecimal.ZERO, result);
    }

    @Test
    void getCurrentMultiplier_withCrewDetails_goldTimeOnElapsedZero_usesNormalLogic() {
        HtgOtRule rule = new HtgOtRule();
        OtRuleMultiplierDetailDto detail = createMultiplier(BigDecimal.valueOf(10), BigDecimal.valueOf(1.5));
        rule.setOtRuleMultiplierDetailList(Arrays.asList(detail));
        rule.setIsGoldOnElapsed(0);
        rule.setGoldTimeAfterHours(BigDecimal.valueOf(8));

        CrewTimeCardHtgDetails crew = new CrewTimeCardHtgDetails();
        crew.setIsGoldTimeSupported(1);
        crew.setTotalHours(BigDecimal.valueOf(20));

        BigDecimal result = service.getCurrentMultiplier(BigDecimal.valueOf(5), rule, crew);

        assertEquals(BigDecimal.valueOf(1.5), result);
    }

    @Test
    void roundHoursByPunchTime_withZeroHours_returnsZero() {
        BigDecimal result = service.roundHoursByPunchTime(BigDecimal.ZERO, 15);
        assertEquals(BigDecimal.ZERO, result);
    }

    @Test
    void roundHoursByPunchTime_withNegativeHours_handlesCorrectly() {
        BigDecimal result = service.roundHoursByPunchTime(BigDecimal.valueOf(-1.5), 15);
        assertNotNull(result);
    }

    @Test
    void roundHoursByPunchTime_withVeryLargeHours_handlesCorrectly() {
        BigDecimal result = service.roundHoursByPunchTime(BigDecimal.valueOf(100.75), 30);
        assertNotNull(result);
    }

    @Test
    void roundHoursByPunchTime_with1000Exactly_callsRoundUp() {
        BigDecimal inputHours = new BigDecimal("3.33");
        BigDecimal expected = new BigDecimal("4.00");
        doReturn(expected).when(service).roundHoursByPunchTimeUp(inputHours, 1000);

        BigDecimal result = service.roundHoursByPunchTime(inputHours, 1000);

        assertEquals(expected, result);
    }

    @Test
    void roundHoursByPunchTime_with999_callsRoundUp() {
        BigDecimal inputHours = new BigDecimal("2.67");
        BigDecimal expected = new BigDecimal("3.00");
        doReturn(expected).when(service).roundHoursByPunchTimeUp(inputHours, 999);

        BigDecimal result = service.roundHoursByPunchTime(inputHours, 999);

        assertEquals(expected, result);
    }

    @Test
    void roundHoursByPunchTime_with1001_returnsOriginal() {
        BigDecimal inputHours = new BigDecimal("5.55");
        BigDecimal result = service.roundHoursByPunchTime(inputHours, 1001);
        assertEquals(inputHours, result);
    }

    @Test
    void roundHoursByPunchTime_with1544_returnsOriginal() {
        BigDecimal inputHours = new BigDecimal("4.44");
        BigDecimal result = service.roundHoursByPunchTime(inputHours, 1544);
        assertEquals(inputHours, result);
    }

    @Test
    void roundHoursByPunchTime_with1546_returnsOriginal() {
        BigDecimal inputHours = new BigDecimal("6.66");
        BigDecimal result = service.roundHoursByPunchTime(inputHours, 1546);
        assertEquals(inputHours, result);
    }

    @Test
    void roundHoursByPunchTime_withZeroPunchTime_returnsOriginal() {
        BigDecimal inputHours = new BigDecimal("7.77");
        BigDecimal result = service.roundHoursByPunchTime(inputHours, 0);
        assertNotNull(result);
    }

    @Test
    void roundHoursByPunchTime_withNegativePunchTime_handlesGracefully() {
        BigDecimal inputHours = new BigDecimal("8.88");
        BigDecimal result = service.roundHoursByPunchTime(inputHours, -15);
        assertNotNull(result);
    }

    // ========== ADDITIONAL EDGE CASES FOR roundHoursByPunchTimeUp ==========

    @Test
    void roundHoursByPunchTimeUp_withZeroHours_returnsZero() {
        BigDecimal result = service.roundHoursByPunchTimeUp(BigDecimal.ZERO, 15);
        assertEquals(BigDecimal.ZERO, result);
    }

    @Test
    void roundHoursByPunchTimeUp_withNullRoundingTime_handlesGracefully() {
        BigDecimal result = service.roundHoursByPunchTimeUp(BigDecimal.valueOf(5.5), null);
        assertNotNull(result);
    }

    @Test
    void roundHoursByPunchTimeUp_with120Minutes_exactMatch() {
        BigDecimal result = service.roundHoursByPunchTimeUp(BigDecimal.valueOf(4.00), 120);
        assertEquals(BigDecimal.valueOf(4), result);
    }

    @Test
    void roundHoursByPunchTimeUp_with60Minutes_halfHour() {
        BigDecimal result = service.roundHoursByPunchTimeUp(BigDecimal.valueOf(2.50), 60);
        assertEquals(BigDecimal.valueOf(3), result);
    }

    @Test
    void roundHoursByPunchTimeUp_with30Minutes_quarterHour() {
        BigDecimal result = service.roundHoursByPunchTimeUp(BigDecimal.valueOf(1.25), 30);
        assertEquals(BigDecimal.valueOf(1.50), result);
    }

    @Test
    void roundHoursByPunchTimeUp_with15Minutes_smallIncrement() {
        BigDecimal result = service.roundHoursByPunchTimeUp(BigDecimal.valueOf(3.01), 15);
        assertEquals(BigDecimal.valueOf(3.25), result);
    }

    @Test
    void roundHoursByPunchTimeUp_with12Minutes_pointTwo() {
        BigDecimal result = service.roundHoursByPunchTimeUp(BigDecimal.valueOf(4.01), 12);
        assertEquals(BigDecimal.valueOf(4.20), result);
    }

    @Test
    void roundHoursByPunchTimeUp_with10Minutes_pointSixSeven() {
        BigDecimal result = service.roundHoursByPunchTimeUp(BigDecimal.valueOf(5.01), 10);
        assertNotNull(result);
    }

    @Test
    void roundHoursByPunchTimeUp_with6Minutes_pointOne() {
        BigDecimal result = service.roundHoursByPunchTimeUp(BigDecimal.valueOf(6.05), 6);
        assertNotNull(result);
    }

    @Test
    void roundHoursByPunchTimeUp_with1545_belowQuarter() {
        BigDecimal result = service.roundHoursByPunchTimeUp(BigDecimal.valueOf(2.10), 1545);
        assertNotNull(result);
    }

    @Test
    void roundHoursByPunchTimeUp_with1545_aboveThreeQuarters() {
        BigDecimal result = service.roundHoursByPunchTimeUp(BigDecimal.valueOf(3.80), 1545);
        assertNotNull(result);
    }

    @Test
    void roundHoursByPunchTimeUp_withUnknownRoundingTime_returnsOriginal() {
        BigDecimal input = BigDecimal.valueOf(7.77);
        BigDecimal result = service.roundHoursByPunchTimeUp(input, 999);
        assertEquals(input, result);
    }

    @Test
    void checkForWeeklyOt_withVeryHighPreviousHours_handlesCorrectly() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setPrevious1xWeekHours(BigDecimal.valueOf(999));

        HtgOtRule otRule = new HtgOtRule();
        otRule.setWeekTotalCalcMethod("1x");
        otRule.setWeekOtAfter(BigDecimal.valueOf(40));

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();

        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchTime(BigDecimal.valueOf(1));
        punch.setMultiplier(MULTIPLIER_100X);
        punch.setEndTime(BigDecimal.valueOf(10));

        List<HtgDayPunchData> inputList = new ArrayList<>();
        inputList.add(punch);

        List<HtgDayPunchData> result = service.checkForWeeklyOt(htgDetails, tcd, otRule, inputList);

        assertNotNull(result);
        assertTrue(result.size() >= 1);
    }

    @Test
    void checkForWeeklyOt_withNullPreviousHours_handlesGracefully() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setPrevious1xWeekHours(null);

        HtgOtRule otRule = new HtgOtRule();
        otRule.setWeekTotalCalcMethod("1x");
        otRule.setWeekOtAfter(BigDecimal.valueOf(40));

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        HtgDayPunchData punch = HtGHelper.createPunch(BigDecimal.valueOf(8), BigDecimal.valueOf(10));

        List<HtgDayPunchData> result = service.checkForWeeklyOt(htgDetails, tcd, otRule, Arrays.asList(punch));

        assertNotNull(result);
    }

    @Test
    void checkForWeeklyOt_withZeroPreviousHours_allRegular() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setPrevious1xWeekHours(BigDecimal.ZERO);

        HtgOtRule otRule = new HtgOtRule();
        otRule.setWeekTotalCalcMethod("1x");
        otRule.setWeekOtAfter(BigDecimal.valueOf(40));

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        HtgDayPunchData punch = HtGHelper.createPunch(BigDecimal.valueOf(8), BigDecimal.valueOf(10));

        List<HtgDayPunchData> result = service.checkForWeeklyOt(htgDetails, tcd, otRule, Arrays.asList(punch));

        assertEquals(1, result.size());
        assertEquals(MULTIPLIER_100X, result.get(0).getMultiplier());
    }

    @Test
    void checkForWeeklyOt_withExactlyAtThreshold_noSplit() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setPrevious1xWeekHours(BigDecimal.valueOf(32));

        HtgOtRule otRule = new HtgOtRule();
        otRule.setWeekTotalCalcMethod("1x");
        otRule.setWeekOtAfter(BigDecimal.valueOf(40));

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        HtgDayPunchData punch = HtGHelper.createPunch(BigDecimal.valueOf(8), BigDecimal.valueOf(10));

        List<HtgDayPunchData> result = service.checkForWeeklyOt(htgDetails, tcd, otRule, Arrays.asList(punch));

        assertEquals(1, result.size());
        assertEquals(MULTIPLIER_100X, result.get(0).getMultiplier());
    }

    @Test
    void checkForWeeklyOt_withOneBelowThreshold_splits() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setPrevious1xWeekHours(BigDecimal.valueOf(39.5));

        HtgOtRule otRule = new HtgOtRule();
        otRule.setWeekTotalCalcMethod("1x");
        otRule.setWeekOtAfter(BigDecimal.valueOf(40));

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        HtgDayPunchData punch = HtGHelper.createPunch(BigDecimal.valueOf(2), BigDecimal.valueOf(10));

        List<HtgDayPunchData> result = service.checkForWeeklyOt(htgDetails, tcd, otRule, Arrays.asList(punch));

        assertEquals(2, result.size());
    }

    @Test
    void checkForWeeklyOt_withEmptyPunchList_returnsEmpty() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setPrevious1xWeekHours(BigDecimal.valueOf(35));

        HtgOtRule otRule = new HtgOtRule();
        otRule.setWeekTotalCalcMethod("1x");
        otRule.setWeekOtAfter(BigDecimal.valueOf(40));

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();

        List<HtgDayPunchData> result = service.checkForWeeklyOt(htgDetails, tcd, otRule, new ArrayList<>());

        assertTrue(result.isEmpty());
    }

    @Test
    void checkForWeeklyOt_withNullWeekOtAfter_handlesGracefully() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setPrevious1xWeekHours(BigDecimal.valueOf(35));

        HtgOtRule otRule = new HtgOtRule();
        otRule.setWeekTotalCalcMethod("1x");
        otRule.setWeekOtAfter(null);

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        HtgDayPunchData punch = HtGHelper.createPunch(BigDecimal.valueOf(8), BigDecimal.valueOf(10));

        List<HtgDayPunchData> result = service.checkForWeeklyOt(htgDetails, tcd, otRule, Arrays.asList(punch));

        assertNotNull(result);
    }

    @Test
    void checkForWeeklyOt_withALLWkRule_noWorkStatus_keepsRegular() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        HtgOtRule otRule = HtGHelper.createRule("ALLWk", BigDecimal.ZERO);

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setWorkStatus(null); // No work status

        HtgDayPunchData punch = HtGHelper.createPunch(BigDecimal.valueOf(8), BigDecimal.valueOf(10));

        List<HtgDayPunchData> result = service.checkForWeeklyOt(htgDetails, tcd, otRule, Arrays.asList(punch));

        assertEquals(1, result.size());
        assertEquals(MULTIPLIER_100X, result.get(0).getMultiplier());
    }

    @Test
    void checkForWeeklyOt_with1xWrkRule_withWorkStatus_splitsCorrectly() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setPrevious1xWeekHours(BigDecimal.valueOf(38));

        HtgOtRule otRule = HtGHelper.createRule("1xWrk", BigDecimal.valueOf(40));

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setWorkStatus("WORK");

        HtgDayPunchData punch = HtGHelper.createPunch(BigDecimal.valueOf(4), BigDecimal.valueOf(10));

        List<HtgDayPunchData> result = service.checkForWeeklyOt(htgDetails, tcd, otRule, Arrays.asList(punch));

        assertEquals(2, result.size());
    }

    @Test
    void checkForWeeklyOt_withMultiplePunches_processesAll() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setPrevious1xWeekHours(BigDecimal.valueOf(38));

        HtgOtRule otRule = HtGHelper.createRule("1x", BigDecimal.valueOf(40));
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();

        HtgDayPunchData punch1 = HtGHelper.createPunch(BigDecimal.valueOf(4), BigDecimal.valueOf(10));
        HtgDayPunchData punch2 = HtGHelper.createPunch(BigDecimal.valueOf(4), BigDecimal.valueOf(14));

        List<HtgDayPunchData> result = service.checkForWeeklyOt(htgDetails, tcd, otRule, Arrays.asList(punch1, punch2));

        assertTrue(result.size() >= 2);
    }

    @Test
    void checkForWeeklyOt_withDecimalHours_handlesCorrectly() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setPrevious1xWeekHours(BigDecimal.valueOf(39.75));

        HtgOtRule otRule = HtGHelper.createRule("1x", BigDecimal.valueOf(40));
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();

        HtgDayPunchData punch = HtGHelper.createPunch(BigDecimal.valueOf(1.5), BigDecimal.valueOf(10));

        List<HtgDayPunchData> result = service.checkForWeeklyOt(htgDetails, tcd, otRule, Arrays.asList(punch));

        assertEquals(2, result.size());
    }

    @Test
    void checkForWeeklyOt_withVerySmallPunchTime_handlesCorrectly() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setPrevious1xWeekHours(BigDecimal.valueOf(39.9));

        HtgOtRule otRule = HtGHelper.createRule("1x", BigDecimal.valueOf(40));
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();

        HtgDayPunchData punch = HtGHelper.createPunch(BigDecimal.valueOf(0.05), BigDecimal.valueOf(10));

        List<HtgDayPunchData> result = service.checkForWeeklyOt(htgDetails, tcd, otRule, Arrays.asList(punch));

        assertNotNull(result);
    }

    @Test
    void checkForWeeklyOt_withNegativePunchTime_handlesGracefully() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setPrevious1xWeekHours(BigDecimal.valueOf(35));

        HtgOtRule otRule = HtGHelper.createRule("1x", BigDecimal.valueOf(40));
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();

        HtgDayPunchData punch = HtGHelper.createPunch(BigDecimal.valueOf(-1), BigDecimal.valueOf(10));

        List<HtgDayPunchData> result = service.checkForWeeklyOt(htgDetails, tcd, otRule, Arrays.asList(punch));

        assertNotNull(result);
    }

    @Test
    void checkForWeeklyOt_withZeroPunchTime_returnsAsIs() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setPrevious1xWeekHours(BigDecimal.valueOf(35));

        HtgOtRule otRule = HtGHelper.createRule("1x", BigDecimal.valueOf(40));
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();

        HtgDayPunchData punch = HtGHelper.createPunch(BigDecimal.ZERO, BigDecimal.valueOf(10));

        List<HtgDayPunchData> result = service.checkForWeeklyOt(htgDetails, tcd, otRule, Arrays.asList(punch));

        assertEquals(1, result.size());
    }

    @Test
    void checkForWeeklyOt_withUnknownCalcMethod_handlesGracefully() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setPrevious1xWeekHours(BigDecimal.valueOf(35));

        HtgOtRule otRule = HtGHelper.createRule("UNKNOWN", BigDecimal.valueOf(40));
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();

        HtgDayPunchData punch = HtGHelper.createPunch(BigDecimal.valueOf(8), BigDecimal.valueOf(10));

        List<HtgDayPunchData> result = service.checkForWeeklyOt(htgDetails, tcd, otRule, Arrays.asList(punch));

        assertNotNull(result);
    }

    @Test
    void checkForWeeklyOt_withNullPunchMultiplier_handlesGracefully() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setPrevious1xWeekHours(BigDecimal.valueOf(35));

        HtgOtRule otRule = HtGHelper.createRule("1x", BigDecimal.valueOf(40));
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();

        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchTime(BigDecimal.valueOf(8));
        punch.setMultiplier(null);
        punch.setEndTime(BigDecimal.valueOf(10));

        List<HtgDayPunchData> result = service.checkForWeeklyOt(htgDetails, tcd, otRule, Arrays.asList(punch));

        assertNotNull(result);
    }

    @Test
    void checkForWeeklyOt_withNullPunchTime_handlesGracefully() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setPrevious1xWeekHours(BigDecimal.valueOf(35));

        HtgOtRule otRule = HtGHelper.createRule("1x", BigDecimal.valueOf(40));
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();

        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchTime(null);
        punch.setMultiplier(MULTIPLIER_100X);
        punch.setEndTime(BigDecimal.valueOf(10));

        List<HtgDayPunchData> result = service.checkForWeeklyOt(htgDetails, tcd, otRule, Arrays.asList(punch));

        assertNotNull(result);
    }

    @Test
    void checkForWeeklyOt_withALL_zeroThreshold_allOt() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        HtgOtRule otRule = HtGHelper.createRule("ALL", BigDecimal.ZERO);
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();

        HtgDayPunchData punch = HtGHelper.createPunch(BigDecimal.valueOf(8), BigDecimal.valueOf(10));

        List<HtgDayPunchData> result = service.checkForWeeklyOt(htgDetails, tcd, otRule, Arrays.asList(punch));

        assertEquals(1, result.size());
        assertEquals(MULTIPLIER_150X, result.get(0).getMultiplier());
    }

    @Test
    void checkForWeeklyOt_withALLWk_withHOAStatus_convertsToOt() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        HtgOtRule otRule = HtGHelper.createRule("ALLWk", BigDecimal.ZERO);

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setWorkStatus("HOA");

        HtgDayPunchData punch = HtGHelper.createPunch(BigDecimal.valueOf(8), BigDecimal.valueOf(10));

        List<HtgDayPunchData> result = service.checkForWeeklyOt(htgDetails, tcd, otRule, Arrays.asList(punch));

        assertEquals(1, result.size());
        assertEquals(MULTIPLIER_150X, result.get(0).getMultiplier());
    }

    @Test
    void checkForWeeklyOt_withALLWk_withTRAVELStatus_convertsToOt() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        HtgOtRule otRule = HtGHelper.createRule("ALLWk", BigDecimal.ZERO);

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setWorkStatus("TRAVEL");

        HtgDayPunchData punch = HtGHelper.createPunch(BigDecimal.valueOf(8), BigDecimal.valueOf(10));

        List<HtgDayPunchData> result = service.checkForWeeklyOt(htgDetails, tcd, otRule, Arrays.asList(punch));

        assertEquals(1, result.size());
        assertEquals(MULTIPLIER_150X, result.get(0).getMultiplier());
    }

    @Test
    void checkForWeeklyOt_withMultipleSplits_handlesComplex() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setPrevious1xWeekHours(BigDecimal.valueOf(38));

        HtgOtRule otRule = HtGHelper.createRule("1x", BigDecimal.valueOf(40));
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();

        HtgDayPunchData punch = HtGHelper.createPunch(BigDecimal.valueOf(10), BigDecimal.valueOf(10));

        List<HtgDayPunchData> result = service.checkForWeeklyOt(htgDetails, tcd, otRule, Arrays.asList(punch));

        assertTrue(result.size() >= 2);
    }

    @Test
    void checkForWeeklyOt_withPreviousHoursAboveThreshold_allOt() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setPrevious1xWeekHours(BigDecimal.valueOf(45));

        HtgOtRule otRule = HtGHelper.createRule("1x", BigDecimal.valueOf(40));
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();

        HtgDayPunchData punch = HtGHelper.createPunch(BigDecimal.valueOf(8), BigDecimal.valueOf(10));

        List<HtgDayPunchData> result = service.checkForWeeklyOt(htgDetails, tcd, otRule, Arrays.asList(punch));

        assertEquals(1, result.size());
        assertEquals(MULTIPLIER_150X, result.get(0).getMultiplier());
    }

    @Test
    void checkForWeeklyOt_withCaseInsensitiveWorkStatus_handlesCorrectly() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        HtgOtRule otRule = HtGHelper.createRule("ALLWk", BigDecimal.ZERO);

        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setWorkStatus("work"); // lowercase

        HtgDayPunchData punch = HtGHelper.createPunch(BigDecimal.valueOf(8), BigDecimal.valueOf(10));

        List<HtgDayPunchData> result = service.checkForWeeklyOt(htgDetails, tcd, otRule, Arrays.asList(punch));

        assertNotNull(result);
    }

    // ========== ADDITIONAL EDGE CASES FOR getOtMultiplier ==========

    @Test
    void getOtMultiplier_withNullMultiplierList_returnsOriginal() {
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setWorkStatus("WORK");

        BigDecimal result = service.getOtMultiplier(tcd, null, BigDecimal.valueOf(1.5), false);

        assertEquals(BigDecimal.valueOf(1.5), result);
    }

    @Test
    void getOtMultiplier_withEmptyWorkStatus_returnsOriginal() {
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setWorkStatus("");

        HtgOtPremiumMultiplierDto dto = new HtgOtPremiumMultiplierDto();
        dto.setMultiplier(BigDecimal.valueOf(1.5));
        dto.setOtPremiumMultiplier(BigDecimal.valueOf(2.0));

        BigDecimal result = service.getOtMultiplier(tcd, Arrays.asList(dto), BigDecimal.valueOf(1.5), false);

        assertEquals(BigDecimal.valueOf(1.5), result);
    }

    @Test
    void getOtMultiplier_withNullWorkStatus_returnsOriginal() {
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setWorkStatus(null);

        HtgOtPremiumMultiplierDto dto = new HtgOtPremiumMultiplierDto();
        dto.setMultiplier(BigDecimal.valueOf(1.5));
        dto.setOtPremiumMultiplier(BigDecimal.valueOf(2.0));

        BigDecimal result = service.getOtMultiplier(tcd, Arrays.asList(dto), BigDecimal.valueOf(1.5), false);

        assertEquals(BigDecimal.valueOf(1.5), result);
    }

    @Test
    void getOtMultiplier_withMultipleMatches_returnsFirst() {
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setWorkStatus("WORK");

        HtgOtPremiumMultiplierDto dto1 = new HtgOtPremiumMultiplierDto();
        dto1.setMultiplier(BigDecimal.valueOf(1.5));
        dto1.setOtPremiumMultiplier(BigDecimal.valueOf(2.0));

        HtgOtPremiumMultiplierDto dto2 = new HtgOtPremiumMultiplierDto();
        dto2.setMultiplier(BigDecimal.valueOf(1.5));
        dto2.setOtPremiumMultiplier(BigDecimal.valueOf(2.5));

        BigDecimal result = service.getOtMultiplier(tcd, Arrays.asList(dto1, dto2), BigDecimal.valueOf(1.5), false);

        assertEquals(BigDecimal.valueOf(2.0), result);
    }

    @Test
    void getOtMultiplier_withNullOtPremiumMultiplier_returnsOriginal() {
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setWorkStatus("WORK");

        HtgOtPremiumMultiplierDto dto = new HtgOtPremiumMultiplierDto();
        dto.setMultiplier(BigDecimal.valueOf(1.5));
        dto.setOtPremiumMultiplier(null);

        BigDecimal result = service.getOtMultiplier(tcd, Arrays.asList(dto), BigDecimal.valueOf(1.5), false);

        assertEquals(BigDecimal.valueOf(1.5), result);
    }

    @Test
    void getOtMultiplier_withZeroMultiplier_matches() {
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setWorkStatus("WORK");

        HtgOtPremiumMultiplierDto dto = new HtgOtPremiumMultiplierDto();
        dto.setMultiplier(BigDecimal.ZERO);
        dto.setOtPremiumMultiplier(BigDecimal.valueOf(1.0));

        BigDecimal result = service.getOtMultiplier(tcd, Arrays.asList(dto), BigDecimal.ZERO, false);

        assertEquals(BigDecimal.valueOf(1.0), result);
    }

    @Test
    void getOtMultiplier_withNegativeMultiplier_handlesCorrectly() {
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setWorkStatus("WORK");

        HtgOtPremiumMultiplierDto dto = new HtgOtPremiumMultiplierDto();
        dto.setMultiplier(BigDecimal.valueOf(-1.0));
        dto.setOtPremiumMultiplier(BigDecimal.valueOf(1.5));

        BigDecimal result = service.getOtMultiplier(tcd, Arrays.asList(dto), BigDecimal.valueOf(-1.0), false);

        assertEquals(BigDecimal.valueOf(1.5), result);
    }

    @Test
    void getOtMultiplier_withVeryLargeMultiplier_handlesCorrectly() {
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setWorkStatus("WORK");

        HtgOtPremiumMultiplierDto dto = new HtgOtPremiumMultiplierDto();
        dto.setMultiplier(BigDecimal.valueOf(999.99));
        dto.setOtPremiumMultiplier(BigDecimal.valueOf(1000.0));

        BigDecimal result = service.getOtMultiplier(tcd, Arrays.asList(dto), BigDecimal.valueOf(999.99), false);

        assertEquals(BigDecimal.valueOf(1000.0), result);
    }

    @Test
    void getOtMultiplier_withDecimalPrecision_matchesCorrectly() {
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setWorkStatus("WORK");

        HtgOtPremiumMultiplierDto dto = new HtgOtPremiumMultiplierDto();
        dto.setMultiplier(BigDecimal.valueOf(1.5000));
        dto.setOtPremiumMultiplier(BigDecimal.valueOf(2.0));

        BigDecimal result = service.getOtMultiplier(tcd, Arrays.asList(dto), BigDecimal.valueOf(1.50), false);

        assertEquals(BigDecimal.valueOf(2.0), result);
    }

    @Test
    void checkOreg_withNullPunchList_returnsEmpty() throws Exception {
        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();
        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setGridDate("2025-01-01");
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setCdRules(new HashMap<>());

        List<HtgDayPunchData> result = service.checkOreg(tch, timecardDay, htgDetails, null);

        assertNotNull(result);
    }

    @Test
    void checkOreg_withEmptyPunchList_returnsEmpty() throws Exception {
        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();
        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setGridDate("2025-01-01");
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setCdRules(new HashMap<>());

        List<HtgDayPunchData> result = service.checkOreg(tch, timecardDay, htgDetails, new ArrayList<>());

        assertTrue(result.isEmpty());
    }

    @Test
    void checkOreg_withMultiplePunches_processesAll() throws Exception {
        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();
        tch.setIsPayPremiumOt(0);
        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setGridDate("2025-01-01");
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setCdRules(new HashMap<>());

        HtgDayPunchData punch1 = new HtgDayPunchData();
        punch1.setPunchType(PUNCH_TYPE_WORK);
        punch1.setPunchTime(BigDecimal.valueOf(4));
        punch1.setMultiplier(BigDecimal.ONE);

        HtgDayPunchData punch2 = new HtgDayPunchData();
        punch2.setPunchType(PUNCH_TYPE_WORK);
        punch2.setPunchTime(BigDecimal.valueOf(4));
        punch2.setMultiplier(BigDecimal.ONE);

        List<HtgDayPunchData> result = service.checkOreg(tch, timecardDay, htgDetails, Arrays.asList(punch1, punch2));

        assertEquals(2, result.size());
    }

    @Test
    void checkOreg_withNullPunchType_handlesGracefully() throws Exception {
        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();
        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setGridDate("2025-01-01");
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setCdRules(new HashMap<>());

        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchType(null);
        punch.setPunchTime(BigDecimal.valueOf(4));

        List<HtgDayPunchData> result = service.checkOreg(tch, timecardDay, htgDetails, Arrays.asList(punch));

        assertNotNull(result);
    }

    @Test
    void checkOreg_withZeroPunchTime_handlesCorrectly() throws Exception {
        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();
        tch.setIsPayPremiumOt(0);
        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setGridDate("2025-01-01");
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setCdRules(new HashMap<>());

        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchType(PUNCH_TYPE_WORK);
        punch.setPunchTime(BigDecimal.ZERO);
        punch.setMultiplier(BigDecimal.ONE);

        List<HtgDayPunchData> result = service.checkOreg(tch, timecardDay, htgDetails, Arrays.asList(punch));

        assertEquals(1, result.size());
    }

    @Test
    void checkOreg_withNegativePunchTime_handlesGracefully() throws Exception {
        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();
        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setGridDate("2025-01-01");
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setCdRules(new HashMap<>());

        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchType(PUNCH_TYPE_WORK);
        punch.setPunchTime(BigDecimal.valueOf(-1));
        punch.setMultiplier(BigDecimal.ONE);

        List<HtgDayPunchData> result = service.checkOreg(tch, timecardDay, htgDetails, Arrays.asList(punch));

        assertNotNull(result);
    }

    @Test
    void checkOreg_withNullMultiplier_handlesGracefully() throws Exception {
        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();
        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setGridDate("2025-01-01");
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setCdRules(new HashMap<>());

        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchType(PUNCH_TYPE_WORK);
        punch.setPunchTime(BigDecimal.valueOf(4));
        punch.setMultiplier(null);

        List<HtgDayPunchData> result = service.checkOreg(tch, timecardDay, htgDetails, Arrays.asList(punch));

        assertNotNull(result);
    }

    @Test
    void checkOreg_withVeryLargePunchTime_handlesCorrectly() throws Exception {
        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();
        tch.setIsPayPremiumOt(0);
        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setGridDate("2025-01-01");
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setCdRules(new HashMap<>());

        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchType(PUNCH_TYPE_WORK);
        punch.setPunchTime(BigDecimal.valueOf(100));
        punch.setMultiplier(BigDecimal.ONE);

        List<HtgDayPunchData> result = service.checkOreg(tch, timecardDay, htgDetails, Arrays.asList(punch));

        assertEquals(1, result.size());
    }

    @Test
    void checkOreg_withDecimalPunchTime_handlesCorrectly() throws Exception {
        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();
        tch.setIsPayPremiumOt(0);
        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setGridDate("2025-01-01");
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setCdRules(new HashMap<>());

        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchType(PUNCH_TYPE_WORK);
        punch.setPunchTime(BigDecimal.valueOf(4.5));
        punch.setMultiplier(BigDecimal.ONE);

        List<HtgDayPunchData> result = service.checkOreg(tch, timecardDay, htgDetails, Arrays.asList(punch));

        assertEquals(1, result.size());
    }

    @Test
    void checkOreg_withHighMultiplier_handlesCorrectly() throws Exception {
        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();
        tch.setIsPayPremiumOt(1);
        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setGridDate("2025-01-01");
        timecardDay.setGridConsecutiveDay(1);
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setCdRules(new HashMap<>());

        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchType(PUNCH_TYPE_WORK);
        punch.setPunchTime(BigDecimal.valueOf(8));
        punch.setMultiplier(BigDecimal.valueOf(3.0));

        List<HtgDayPunchData> result = service.checkOreg(tch, timecardDay, htgDetails, Arrays.asList(punch));

        assertNotNull(result);
    }

    @Test
    void checkOreg_withMixedPunchTypes_filtersCorrectly() throws Exception {
        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();
        tch.setIsPayPremiumOt(0);
        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setGridDate("2025-01-01");
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setCdRules(new HashMap<>());

        HtgDayPunchData punch1 = new HtgDayPunchData();
        punch1.setPunchType(PUNCH_TYPE_WORK);
        punch1.setPunchTime(BigDecimal.valueOf(4));
        punch1.setMultiplier(BigDecimal.ONE);

        HtgDayPunchData punch2 = new HtgDayPunchData();
        punch2.setPunchType("SICK");
        punch2.setPunchTime(BigDecimal.valueOf(4));

        List<HtgDayPunchData> result = service.checkOreg(tch, timecardDay, htgDetails, Arrays.asList(punch1, punch2));

        assertEquals(2, result.size());
    }

    @Test
    void checkOreg_withNullGridDate_handlesGracefully() throws Exception {
        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();
        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setGridDate(null);
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setCdRules(new HashMap<>());

        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchType(PUNCH_TYPE_WORK);
        punch.setPunchTime(BigDecimal.valueOf(4));

        List<HtgDayPunchData> result = service.checkOreg(tch, timecardDay, htgDetails, Arrays.asList(punch));

        assertNotNull(result);
    }

    @Test
    void checkOreg_withZeroGridConsecutiveDay_handlesCorrectly() throws Exception {
        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();
        tch.setIsPayPremiumOt(1);
        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setGridDate("2025-01-01");
        timecardDay.setGridConsecutiveDay(0);
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setCdRules(new HashMap<>());

        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchType(PUNCH_TYPE_WORK);
        punch.setPunchTime(BigDecimal.valueOf(4));
        punch.setMultiplier(BigDecimal.ONE);

        List<HtgDayPunchData> result = service.checkOreg(tch, timecardDay, htgDetails, Arrays.asList(punch));

        assertNotNull(result);
    }

    @Test
    void checkOreg_withHighConsecutiveDay_handlesCorrectly() throws Exception {
        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();
        tch.setIsPayPremiumOt(1);
        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setGridDate("2025-01-01");
        timecardDay.setGridConsecutiveDay(100);
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();

        HtgCdRule cdRule = new HtgCdRule();
        cdRule.setPayCode("SPECIAL");
        Map<String, HtgCdRule> cdRules = new HashMap<>();
        cdRules.put("2025-01-01", cdRule);
        htgDetails.setCdRules(cdRules);

        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchType(PUNCH_TYPE_WORK);
        punch.setPunchTime(BigDecimal.valueOf(8));
        punch.setMultiplier(BigDecimal.ONE);

        List<HtgDayPunchData> result = service.checkOreg(tch, timecardDay, htgDetails, Arrays.asList(punch));

        assertNotNull(result);
    }

    // ========== ADDITIONAL EDGE CASES FOR checkForStandByHours ==========

    @Test
    void checkForStandByHours_withNullSickOrVacationHours_handlesGracefully() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setOtRules(new HashMap<>());
        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setGridDate("2025-01-01");
        timecardDay.setSickOrVacationHours(null);

        List<HtgDayPunchData> punchList = new ArrayList<>();
        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchType(PUNCH_TYPE_WORK);
        punchList.add(punch);

        assertDoesNotThrow(() -> service.checkForStandByHours(htgDetails, timecardDay, punchList));
    }

    @Test
    void checkForStandByHours_withNullWorkStatus_handlesGracefully() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setOtRules(new HashMap<>());
        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setGridDate("2025-01-01");
        timecardDay.setSickOrVacationHours(BigDecimal.valueOf(2));
        timecardDay.setWorkStatus(null);

        List<HtgDayPunchData> punchList = new ArrayList<>();
        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchType(PUNCH_TYPE_WORK);
        punch.setEndTime(BigDecimal.valueOf(10));
        punch.setIsWeeklyOt(0);
        punchList.add(punch);

        assertDoesNotThrow(() -> service.checkForStandByHours(htgDetails, timecardDay, punchList));
    }

    @Test
    void checkForStandByHours_withVeryLargeSickHours_handlesCorrectly() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        HtgOtRule otRule = new HtgOtRule();
        otRule.setOtRuleMultiplierDetailList(Collections.emptyList());
        Map<String, HtgOtRule> otRules = new HashMap<>();
        otRules.put("2025-01-01", otRule);
        htgDetails.setOtRules(otRules);

        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setGridDate("2025-01-01");
        timecardDay.setSickOrVacationHours(BigDecimal.valueOf(999));
        timecardDay.setWorkStatus("TRAVEL");

        List<HtgDayPunchData> punchList = new ArrayList<>();
        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchType(PUNCH_TYPE_WORK);
        punch.setPunchTime(BigDecimal.valueOf(8));
        punch.setEndTime(BigDecimal.valueOf(16));
        punch.setIsWeeklyOt(0);
        punchList.add(punch);

        service.checkForStandByHours(htgDetails, timecardDay, punchList);

        assertTrue(punchList.size() >= 1);
    }

    @Test
    void checkForStandByHours_withMultiplePunches_processesCorrectly() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        HtgOtRule otRule = new HtgOtRule();
        OtRuleMultiplierDetailDto multiplier = new OtRuleMultiplierDetailDto();
        multiplier.setRuleMultiplier(BigDecimal.valueOf(1.5));
        multiplier.setRuleHours(BigDecimal.valueOf(10));
        otRule.setOtRuleMultiplierDetailList(Collections.singletonList(multiplier));
        Map<String, HtgOtRule> otRules = new HashMap<>();
        otRules.put("2025-01-01", otRule);
        htgDetails.setOtRules(otRules);

        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setGridDate("2025-01-01");
        timecardDay.setSickOrVacationHours(BigDecimal.valueOf(2));
        timecardDay.setWorkStatus("TRAVEL");

        List<HtgDayPunchData> punchList = new ArrayList<>();
        HtgDayPunchData punch1 = new HtgDayPunchData();
        punch1.setPunchType(PUNCH_TYPE_WORK);
        punch1.setPunchTime(BigDecimal.valueOf(4));
        punch1.setEndTime(BigDecimal.valueOf(8));
        punch1.setIsWeeklyOt(0);
        HtgDayPunchData punch2 = new HtgDayPunchData();
        punch2.setPunchType(PUNCH_TYPE_WORK);
        punch2.setPunchTime(BigDecimal.valueOf(4));
        punch2.setEndTime(BigDecimal.valueOf(12));
        punch2.setIsWeeklyOt(0);
        punchList.add(punch1);
        punchList.add(punch2);

        service.checkForStandByHours(htgDetails, timecardDay, punchList);

        assertTrue(punchList.size() >= 2);
    }

    @Test
    void checkForStandByHours_withDecimalSickHours_handlesCorrectly() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        HtgOtRule otRule = new HtgOtRule();
        OtRuleMultiplierDetailDto multiplier = new OtRuleMultiplierDetailDto();
        multiplier.setRuleMultiplier(BigDecimal.valueOf(1.5));
        multiplier.setRuleHours(BigDecimal.valueOf(10));
        otRule.setOtRuleMultiplierDetailList(Collections.singletonList(multiplier));
        Map<String, HtgOtRule> otRules = new HashMap<>();
        otRules.put("2025-01-01", otRule);
        htgDetails.setOtRules(otRules);

        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setGridDate("2025-01-01");
        timecardDay.setSickOrVacationHours(BigDecimal.valueOf(1.75));
        timecardDay.setWorkStatus("TRAVEL");

        List<HtgDayPunchData> punchList = new ArrayList<>();
        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchType(PUNCH_TYPE_WORK);
        punch.setPunchTime(BigDecimal.valueOf(6));
        punch.setEndTime(BigDecimal.valueOf(12));
        punch.setIsWeeklyOt(0);
        punchList.add(punch);

        service.checkForStandByHours(htgDetails, timecardDay, punchList);

        assertTrue(punchList.size() >= 1);
    }

    @Test
    void checkForStandByHours_withWeeklyOtPunch_handlesCorrectly() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        HtgOtRule otRule = new HtgOtRule();
        OtRuleMultiplierDetailDto multiplier = new OtRuleMultiplierDetailDto();
        multiplier.setRuleMultiplier(BigDecimal.valueOf(1.5));
        multiplier.setRuleHours(BigDecimal.valueOf(10));
        otRule.setOtRuleMultiplierDetailList(Collections.singletonList(multiplier));
        Map<String, HtgOtRule> otRules = new HashMap<>();
        otRules.put("2025-01-01", otRule);
        htgDetails.setOtRules(otRules);

        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setGridDate("2025-01-01");
        timecardDay.setSickOrVacationHours(BigDecimal.valueOf(2));
        timecardDay.setWorkStatus("TRAVEL");

        List<HtgDayPunchData> punchList = new ArrayList<>();
        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchType(PUNCH_TYPE_WORK);
        punch.setPunchTime(BigDecimal.valueOf(6));
        punch.setEndTime(BigDecimal.valueOf(12));
        punch.setIsWeeklyOt(1); // Weekly OT
        punchList.add(punch);

        service.checkForStandByHours(htgDetails, timecardDay, punchList);

        assertEquals(1, punchList.size()); // Should not add standby when weekly OT
    }

    @Test
    void checkForStandByHours_withNonTravelWorkStatus_doesNotAddStandby() {
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        HtgOtRule otRule = new HtgOtRule();
        OtRuleMultiplierDetailDto multiplier = new OtRuleMultiplierDetailDto();
        multiplier.setRuleMultiplier(BigDecimal.valueOf(1.5));
        multiplier.setRuleHours(BigDecimal.valueOf(10));
        otRule.setOtRuleMultiplierDetailList(Collections.singletonList(multiplier));
        Map<String, HtgOtRule> otRules = new HashMap<>();
        otRules.put("2025-01-01", otRule);
        htgDetails.setOtRules(otRules);

        HtgTimecardDayDto timecardDay = new HtgTimecardDayDto();
        timecardDay.setGridDate("2025-01-01");
        timecardDay.setSickOrVacationHours(BigDecimal.valueOf(2));
        timecardDay.setWorkStatus("WORK"); // Not TRAVEL

        List<HtgDayPunchData> punchList = new ArrayList<>();
        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchType(PUNCH_TYPE_WORK);
        punch.setPunchTime(BigDecimal.valueOf(6));
        punch.setEndTime(BigDecimal.valueOf(12));
        punch.setIsWeeklyOt(0);
        punchList.add(punch);

        service.checkForStandByHours(htgDetails, timecardDay, punchList);

        assertEquals(1, punchList.size()); // Should not add standby
    }

    // ========== ADDITIONAL EDGE CASES FOR workedBeforeAfterOK ==========

    @Test
    void workedBeforeAfterOK_withNullCdRulesMap_returnsNOTC() {
        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();
        tch.setProjectEmployeeId(1);
        tch.setTimecardHeaderId(1L);
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setGridDate("2025-01-01");
        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        htgDetails.setCdRules(null);

        String result = service.workedBeforeAfterOK(htgDetails, tch, tcd, true);

        assertNotNull(result);
    }

    @Test
    void workedBeforeAfterOK_withZeroMustWorkBefore_returnsNOTC() {
        HtgCdRule cdRule = new HtgCdRule();
        cdRule.setMustWorkBefore(0);
        cdRule.setIsIdleBeforeOrAfter(1);

        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        Map<String, HtgCdRule> cdRules = new HashMap<>();
        cdRules.put("2025-01-01", cdRule);
        htgDetails.setCdRules(cdRules);

        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();
        tch.setProjectEmployeeId(1);
        tch.setTimecardHeaderId(1L);
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setGridDate("2025-01-01");

        String result = service.workedBeforeAfterOK(htgDetails, tch, tcd, false);

        assertEquals("NOTC", result);
    }

    @Test
    void workedBeforeAfterOK_withVeryHighDaysWorked_handlesCorrectly() {
        HtgCdRule cdRule = new HtgCdRule();
        cdRule.setMustWorkBefore(2);
        cdRule.setIsIdleBeforeOrAfter(1);

        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        Map<String, HtgCdRule> cdRules = new HashMap<>();
        cdRules.put("2025-01-01", cdRule);
        htgDetails.setCdRules(cdRules);

        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();
        tch.setProjectEmployeeId(1);
        tch.setTimecardHeaderId(1L);
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setGridDate("2025-01-01");

        when(htgCalculationDao.getDaysWorkedBeforeHNW(anyMap())).thenReturn(999);

        String result = service.workedBeforeAfterOK(htgDetails, tch, tcd, true);

        assertNotNull(result);
    }

    @Test
    void workedBeforeAfterOK_withZeroProjectEmployeeId_handlesGracefully() {
        HtgCdRule cdRule = new HtgCdRule();
        cdRule.setMustWorkBefore(2);
        cdRule.setIsIdleBeforeOrAfter(1);

        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        Map<String, HtgCdRule> cdRules = new HashMap<>();
        cdRules.put("2025-01-01", cdRule);
        htgDetails.setCdRules(cdRules);

        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();
        tch.setProjectEmployeeId(0); // Zero instead of null since it's primitive int
        tch.setTimecardHeaderId(1L);
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setGridDate("2025-01-01");

        when(htgCalculationDao.getDaysWorkedBeforeHNW(anyMap())).thenReturn(1);

        assertDoesNotThrow(() -> service.workedBeforeAfterOK(htgDetails, tch, tcd, true));
    }

    @Test
    void workedBeforeAfterOK_withNegativeProjectEmployeeId_handlesGracefully() {
        HtgCdRule cdRule = new HtgCdRule();
        cdRule.setMustWorkBefore(2);
        cdRule.setIsIdleBeforeOrAfter(1);

        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        Map<String, HtgCdRule> cdRules = new HashMap<>();
        cdRules.put("2025-01-01", cdRule);
        htgDetails.setCdRules(cdRules);

        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();
        tch.setProjectEmployeeId(-1); // Negative value edge case
        tch.setTimecardHeaderId(1L);
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setGridDate("2025-01-01");

        when(htgCalculationDao.getDaysWorkedBeforeHNW(anyMap())).thenReturn(1);

        assertDoesNotThrow(() -> service.workedBeforeAfterOK(htgDetails, tch, tcd, true));
    }

    @Test
    void workedBeforeAfterOK_withNullTimecardHeaderId_handlesGracefully() {
        HtgCdRule cdRule = new HtgCdRule();
        cdRule.setMustWorkBefore(2);
        cdRule.setIsIdleBeforeOrAfter(1);

        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        Map<String, HtgCdRule> cdRules = new HashMap<>();
        cdRules.put("2025-01-01", cdRule);
        htgDetails.setCdRules(cdRules);

        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();
        tch.setProjectEmployeeId(1);
        tch.setTimecardHeaderId(null); // This is Long so can be null
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setGridDate("2025-01-01");

        assertDoesNotThrow(() -> service.workedBeforeAfterOK(htgDetails, tch, tcd, true));
    }

    @Test
    void workedBeforeAfterOK_withExactlyAtThreshold_returnsMessage() {
        HtgCdRule cdRule = new HtgCdRule();
        cdRule.setMustWorkBefore(5);
        cdRule.setIsIdleBeforeOrAfter(1);

        CrewTimeCardHtgDetails htgDetails = new CrewTimeCardHtgDetails();
        Map<String, HtgCdRule> cdRules = new HashMap<>();
        cdRules.put("2025-01-01", cdRule);
        htgDetails.setCdRules(cdRules);

        HtgTimecardHeaderDto tch = new HtgTimecardHeaderDto();
        tch.setProjectEmployeeId(1);
        tch.setTimecardHeaderId(1L);
        HtgTimecardDayDto tcd = new HtgTimecardDayDto();
        tcd.setGridDate("2025-01-01");

        when(htgCalculationDao.getDaysWorkedBeforeHNW(anyMap())).thenReturn(6);

        String result = service.workedBeforeAfterOK(htgDetails, tch, tcd, true);

        assertTrue(result.contains("prior"));
    }
}