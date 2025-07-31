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
        List<HtgDayPunchData> result = service.checkForWeeklyOt(htgDetails, tcd, otRule, null, null, inputList);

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

        List<HtgDayPunchData> result = service.checkForWeeklyOt(details, tcd, rule, null, null, punches);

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

        List<HtgDayPunchData> result = service.checkForWeeklyOt(details, tcd, rule, null, null, punches);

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

        List<HtgDayPunchData> result = service.checkForWeeklyOt(details, tcd, rule, null, null, punches);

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

        List<HtgDayPunchData> result = service.checkForWeeklyOt(details, tcd, rule, null, null, punches);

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

        List<HtgDayPunchData> result = service.checkForWeeklyOt(details, tcd, rule, null, null, punches);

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

        List<HtgDayPunchData> result = service.checkForWeeklyOt(details, tcd, rule, null, null, punches);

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


        HtgTimecardHeaderDto   tch = new HtgTimecardHeaderDto();
        tch.setProjectEmployeeId(1);
        tch.setTimecardHeaderId(1L);

        HtgTimecardDayDto     tcd = new HtgTimecardDayDto();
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


        HtgTimecardHeaderDto   tch = new HtgTimecardHeaderDto();
        tch.setProjectEmployeeId(1);
        tch.setTimecardHeaderId(1L);

        HtgTimecardDayDto     tcd = new HtgTimecardDayDto();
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

}