package com.capspay.utils;

import static com.capspay.utils.HtgConstants.NUMBER_100;
import static com.capspay.utils.HtgConstants.RATE_UNIT_WEEK;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.List;

import com.capspay.dto.htg.HtgOtRule;
import com.capspay.dto.rules.OtRuleMultiplierDetailDto;

public class HtgServiceHelper {
	
	// Calculates hours worked for the week / day after applying OT rule
	public static BigDecimal calculateHours(HtgOtRule otRule, String rateUnit, BigDecimal hours) {
		BigDecimal regHours = BigDecimal.ZERO;
		List<OtRuleMultiplierDetailDto> otMultiplierList = otRule.getOtRuleMultiplierDetailList();
		
		if (otRule.getOtRuleMultiplierDetailListFor1to5() != null && !otRule.getOtRuleMultiplierDetailListFor1to5().isEmpty()) {
			otMultiplierList = otRule.getOtRuleMultiplierDetailListFor1to5();
		}

		if (rateUnit.equalsIgnoreCase(RATE_UNIT_WEEK)) {
			if (otRule.getWeekOtAfter().compareTo(hours) >= 0) {
				// All hours are flat
				regHours = hours;
			} else {
				// Calc hours, e.g. 54 hours with 1.5X after 40 = 40 + (14 *
				// 1.5) = 61
				regHours = hours.subtract(otRule.getWeekOtAfter());
				regHours = regHours.multiply(new BigDecimal("1.50"));
				regHours = regHours.add(otRule.getWeekOtAfter());
			}
		} else {
			BigDecimal newHours = BigDecimal.ZERO;
			int j = 0;
			OtRuleMultiplierDetailDto otMultiplier = otMultiplierList.get(j);
			BigDecimal usedHours = BigDecimal.ZERO;

			while (hours.compareTo(BigDecimal.ZERO) > 0) {
				BigDecimal mult = otMultiplier.getRuleMultiplier().divide(NUMBER_100, 4, RoundingMode.HALF_UP);
				if (hours.compareTo(otMultiplier.getRuleHours()) <= 0) {
					newHours = newHours.add((hours.subtract(usedHours)));//.multiply(mult));
					usedHours = usedHours.add(otMultiplier.getRuleHours().subtract(usedHours));
					break;
				} else {
					newHours = newHours.add((otMultiplier.getRuleHours().subtract(usedHours)).multiply(mult));
					usedHours = usedHours.add(otMultiplier.getRuleHours().subtract(usedHours));
					otMultiplier = otMultiplierList.get(++j);
				}
			}
			regHours = newHours;

		}
		return regHours;
	}
}
