package com.capspay.helper;

import com.capspay.dto.htg.*;
import com.capspay.dto.rules.OtRuleMultiplierDetailDto;
import com.capspay.dto.timecard.CrewTimeCardHtgDetails;

import java.math.BigDecimal;
import java.util.*;

import static com.capspay.utils.HtgConstants.MULTIPLIER_100X;

public final class HtGHelper {


    public static  HtgTimecardDayDto createDay(String dateStr, String status, int isHoliday) {
        HtgTimecardDayDto day = new HtgTimecardDayDto();
        day.setGridDate(dateStr);
        day.setWorkStatus(status);
        day.setIsHoliday(isHoliday);
        return day;
    }

    public static HtgTimecardDayDto createTimecardDay(BigDecimal worked, BigDecimal minCall, BigDecimal stateMin) {
        HtgTimecardDayDto dto = new HtgTimecardDayDto();
        dto.setMinimumCallHours(minCall);
        dto.setStateMinimumCallHours(stateMin);
        dto.setGridDate("2025-07-29");
        dto.setWorkStatus("WORK");
        return dto;
    }

    public static  HtgDayPunchData createPunch(String type, BigDecimal time) {
        HtgDayPunchData pd = new HtgDayPunchData();
        pd.setPunchType(type);
        pd.setPunchTime(time);
        pd.setStartTime(time); // dummy
        pd.setEndTime(time.add(time)); // dummy
        pd.setIsWeeklyOt(0);
        return pd;
    }

    public static  HtgOtRule createSingleTierOtRule() {
        HtgOtRule rule = new HtgOtRule();
        rule.setCurrentIndicator(0);
        List<OtRuleMultiplierDetailDto> list = new ArrayList<>();
        OtRuleMultiplierDetailDto ot1 = new OtRuleMultiplierDetailDto();
        ot1.setRuleMultiplier(BigDecimal.valueOf(12));

        OtRuleMultiplierDetailDto ot2 = new OtRuleMultiplierDetailDto();
        ot2.setRuleMultiplier(BigDecimal.valueOf(1.5));
        list.add(ot1);
        list.add(ot2);
        rule.setOtRuleMultiplierDetailList(list);
        return rule;
    }

    public static  HtgOtRule createMultiTierOtRule() {
        HtgOtRule rule = new HtgOtRule();
        rule.setCurrentIndicator(0);

        List<OtRuleMultiplierDetailDto> list = new ArrayList<>();

        OtRuleMultiplierDetailDto tier1 = new OtRuleMultiplierDetailDto();
        tier1.setRuleHours(BigDecimal.valueOf(6));
        tier1.setRuleMultiplier(BigDecimal.valueOf(1.5));
        list.add(tier1);

        OtRuleMultiplierDetailDto tier2 = new OtRuleMultiplierDetailDto();
        tier2.setRuleHours(BigDecimal.valueOf(8));
        tier2.setRuleMultiplier(BigDecimal.valueOf(2.0));
        list.add(tier2);

        rule.setOtRuleMultiplierDetailList(list);
        return rule;
    }

    public static  CrewTimeCardHtgDetails createHtgDetails() {
        CrewTimeCardHtgDetails details = new CrewTimeCardHtgDetails();
        Map<String, HtgOtRule> ruleMap = new HashMap<>();
        ruleMap.put("2025-07-29", HtGHelper.createSingleTierOtRule());
        details.setOtRules(ruleMap);
        return details;
    }

    public static  CrewTimeCardHtgDetails createHtgDetailsWithMultiTierOtRules() {
        CrewTimeCardHtgDetails details = new CrewTimeCardHtgDetails();
        Map<String, HtgOtRule> ruleMap = new HashMap<>();
        ruleMap.put("2025-07-29", HtGHelper.createMultiTierOtRule());
        details.setOtRules(ruleMap);
        return details;
    }

    public static  HtgDayPunchData createPunch(BigDecimal hours, BigDecimal endTime) {
        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchTime(hours);
        punch.setEndTime(endTime);
        punch.setMultiplier(MULTIPLIER_100X);
        return punch;
    }

    public static  HtgOtRule createRule(String method, BigDecimal threshold) {
        HtgOtRule rule = new HtgOtRule();
        rule.setWeekTotalCalcMethod(method);
        rule.setWeekOtAfter(threshold);
        return rule;
    }

    public static  HtgTimecardDayDto createDay(String date, int consecutiveDay) {
        HtgTimecardDayDto dto = new HtgTimecardDayDto();
        dto.setGridDate(date);
        dto.setGridConsecutiveDay(consecutiveDay);
        return dto;
    }

    public static  HtgTimecardHeaderDto createHeader(int premiumOt) {
        HtgTimecardHeaderDto dto = new HtgTimecardHeaderDto();
        dto.setIsPayPremiumOt(premiumOt);
        return dto;
    }

    public static  CrewTimeCardHtgDetails createDetails(String payCode, BigDecimal multiplier, int addMultiplier) {
        CrewTimeCardHtgDetails details = new CrewTimeCardHtgDetails();

        Map<String, HtgCdRule> rules = new HashMap<>();
        HtgCdRule rule = new HtgCdRule();
        rule.setPayCode(payCode);
        rules.put("2025-07-29", rule);

        details.setCdRules(rules);

        if (addMultiplier > 0) {
            HtgOtPremiumMultiplierDto multiplierObj = new HtgOtPremiumMultiplierDto();
            multiplierObj.setMultiplier(multiplier);
            details.setOtPremiumMultiplierList(Arrays.asList(multiplierObj));
        } else {
            details.setOtPremiumMultiplierList(Collections.emptyList());
        }

        return details;
    }

    public static HtgDayPunchData newPunch(String type, String time) {
        HtgDayPunchData punch = new HtgDayPunchData();
        punch.setPunchType(type);
        punch.setPunchTime(new BigDecimal(time));
        punch.setStartTime(BigDecimal.ZERO);
        punch.setEndTime(new BigDecimal(time));
        return punch;
    }
}
