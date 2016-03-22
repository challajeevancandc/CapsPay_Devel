package com.capspay.dao.timecard;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

import com.capspay.dto.htg.HtgCdRule;
import com.capspay.dto.htg.HtgMinCallDto;
import com.capspay.dto.htg.HtgMpRule;
import com.capspay.dto.htg.HtgMpRuleDetail;
import com.capspay.dto.htg.HtgPreviousTcDayDetails;
import com.capspay.dto.timecard.CrewTimeCardHtgDetails;

public interface HtgCalculationDao {
	HtgCdRule getCdRule(Map<String, Object> params);
	
	BigDecimal getPreviousTimecardGross(Map<String, Object> params);
	
	List<HtgPreviousTcDayDetails> getPreviousTimecardDetails(Map<String, Object> params);

	CrewTimeCardHtgDetails getContractInformation(Map<String, Object> params);
	
	HtgMinCallDto getMinimumCallSetup(Map<String, Object> params);

	HtgMpRule getMpRule(Map<String, Object> params);

	List<HtgMpRuleDetail> getMpRuleDetails(int mpRuleDetailId);
}
