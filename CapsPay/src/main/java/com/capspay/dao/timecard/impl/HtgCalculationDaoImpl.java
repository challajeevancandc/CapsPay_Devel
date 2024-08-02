package com.capspay.dao.timecard.impl;

import java.math.BigDecimal;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import com.capspay.utils.CommonUtil;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.timecard.HtgCalculationDao;
import com.capspay.dto.htg.HtgCdRule;
import com.capspay.dto.htg.HtgCodRule;
import com.capspay.dto.htg.HtgDayScheduleRate;
import com.capspay.dto.htg.HtgLongDayRule;
import com.capspay.dto.htg.HtgMinCallDto;
import com.capspay.dto.htg.HtgMpRule;
import com.capspay.dto.htg.HtgMpRuleDetail;
import com.capspay.dto.htg.HtgNpRule;
import com.capspay.dto.htg.HtgNpRuleDetail;
import com.capspay.dto.htg.HtgOtPremiumMultiplierDto;
import com.capspay.dto.htg.HtgOtRule;
import com.capspay.dto.htg.HtgPreviousTcDayDetails;
import com.capspay.dto.htg.HtgRvRule;
import com.capspay.dto.htg.HtgSohRule;
import com.capspay.dto.htg.HtgSpecialRuleDto;
import com.capspay.dto.htg.HtgStateMinimumWage;
import com.capspay.dto.rules.OtRuleMultiplierDetailDto;
import com.capspay.dto.timecard.CrewTimeCardHtgDetails;
import com.capspay.dto.timecard.CrewTimecardDayDto;
import com.capspay.dto.timecard.OverlapingDaysDto;

@Repository
public class HtgCalculationDaoImpl implements HtgCalculationDao {
	
	private static final Logger logger = LoggerFactory.getLogger(HtgCalculationDaoImpl.class);

	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@PersistenceContext
    private EntityManager entityManager;
	
	@Override
	public HtgCdRule getCdRule(Map<String, Object> params) {
		return sessionTemplate.selectOne("htgCalculationSqlMap.getHtgCdRule", params);
	}

	@Override
	public BigDecimal getPreviousTimecardGross(Map<String, Object> params) {
		return new BigDecimal(sessionTemplate.selectOne("htgCalculationSqlMap.getPreviousTimecardGross", params).toString());
	}

	@Override
	public List<HtgPreviousTcDayDetails> getPreviousTimecardDetails(Map<String, Object> params) {
		return sessionTemplate.selectList("htgCalculationSqlMap.getPreviousTimecardDayDetails", params);
	}
	
	@Override
	public List<CrewTimeCardHtgDetails> getContractInformation(Map<String, Object> params) {
		return sessionTemplate.selectList("htgCalculationSqlMap.getContractInformation", params);
	}

	@Override
	public HtgMinCallDto getMinimumCallSetup(Map<String, Object> params) {
		return sessionTemplate.selectOne("htgCalculationSqlMap.getMinimumCallSetup", params);
	}
	
	@Override
	public HtgMpRule getMpRule(Map<String, Object> params) {
		return sessionTemplate.selectOne("htgCalculationSqlMap.getMpRule", params);
	}
	
	@Override
	public List<HtgMpRuleDetail> getMpRuleDetails(int mpRuleDetailId) {
		return sessionTemplate.selectList("htgCalculationSqlMap.getMpRuleDetails", mpRuleDetailId);
	}

	@Override
	public HtgNpRule getNpRule(Map<String, Object> params) {
		return sessionTemplate.selectOne("htgCalculationSqlMap.getNpRule", params);
	}

	@Override
	public List<HtgNpRuleDetail> getNpRuleDetails(int nightPremiumId) {
		return sessionTemplate.selectList("htgCalculationSqlMap.getNpRuleDetails", nightPremiumId);
	}

	@Override
	public HtgCodRule getCodRule(Map<String, Object> params) {
		return sessionTemplate.selectOne("htgCalculationSqlMap.getCodRule", params);
	}

	@Override
	public Integer verifyProdFee(Map<String, Object> params) {
		return sessionTemplate.selectOne("htgCalculationSqlMap.verifyProdFee", params);
	}

	@Override
	public HtgOtRule getOtRule(Map<String, Object> params) {
		return sessionTemplate.selectOne("htgCalculationSqlMap.getOtRule", params);
	}
	
	@Override
	public HtgOtRule getOtRuleByRuleForDay1to5(Integer otRuleHeaderId) {
		return sessionTemplate.selectOne("htgCalculationSqlMap.getOtRuleByRuleForDay1to5", otRuleHeaderId);
	}

	@Override
	public List<OtRuleMultiplierDetailDto> getOtRuleMultiplier(int otRuleDetailId) {
		return sessionTemplate.selectList("htgCalculationSqlMap.getOtRuleMultiplier", otRuleDetailId);
	}
	
	@Override
	public List<OtRuleMultiplierDetailDto> getOtRuleMultiplierByDayTypeCode(Integer otRuleHeaderId, String dayTypeCode) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("otRuleHeaderId", otRuleHeaderId);
		params.put("dayTypeCode", dayTypeCode);
		
		return sessionTemplate.selectList("htgCalculationSqlMap.getOtRuleMultiplierByDayCode", params);
	}

	@Override
	public CrewTimeCardHtgDetails getBatchInformation(long batchId) {
		return sessionTemplate.selectOne("htgCalculationSqlMap.getBatchInformation", batchId);
	}

	@Override
	public List<Integer> getUniqueContractId(Map<String, Object> params) {
		return sessionTemplate.selectList("htgCalculationSqlMap.getUniqueContractId", params);
	}
	
	@Override
	public List<Integer> getUniqueFeatureContractId(Integer projectEmployeeId) {
		return sessionTemplate.selectList("htgCalculationSqlMap.getUniqueFeatureContractId", projectEmployeeId);
	}
	

	@Override
	public List<Integer> getUniqueContractIdByHireLocations(Map<String, Object> params) {
		return sessionTemplate.selectList("htgCalculationSqlMap.getUniqueContractIdByHireLocations", params);
	}

	@Override
	public Integer getDaysWorkedAfterHNW(Map<String, Object> params) {
		return sessionTemplate.selectOne("htgCalculationSqlMap.getDaysWorkedAfterHNW", params);
	}

	@Override
	public Integer getDaysWorkedBeforeHNW(Map<String, Object> params) {
		return sessionTemplate.selectOne("htgCalculationSqlMap.getDaysWorkedAfterHNW", params);
	}
	
	@Override
	public HtgDayScheduleRate getScaleRateInformation(Map<String, Object> params) {
		return sessionTemplate.selectOne("htgCalculationSqlMap.getScaleRateInformation", params);
	}

	@Override
	public HtgRvRule getRvRule(Map<String, Object> params) {
		return sessionTemplate.selectOne("htgCalculationSqlMap.getRvRule", params);
	}
	
	@Override
	public List<OverlapingDaysDto> getOverlappingDays(final Long timecardHeaderId, final Integer projectEmployeeId, final Long timecardHeaderAdjustFromId, final Long batchId, final String startOfWeek,  int dayRange, int employeeId) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("projectEmployeeId", projectEmployeeId);
		params.put("timecardHeaderAdjustFromId", timecardHeaderAdjustFromId);
		params.put("batchId", batchId);
		params.put("startOfWeek", startOfWeek);
		params.put("dayRange", dayRange);
		params.put("employeeId", employeeId);
		return sessionTemplate.selectList("htgCalculationSqlMap.getOverlappingDays", params);
	}
	
	@Override
	public HtgSpecialRuleDto getHtgSpecialRules(final Long batchId) {
		return sessionTemplate.selectOne("htgCalculationSqlMap.getHtgSpecialRules", batchId);
	}
	
	@Override
	public CrewTimeCardHtgDetails getFeatureContractInformation(Map<String, Object> params) {
		return sessionTemplate.selectOne("htgCalculationSqlMap.getFeatureContractInformation", params);
	}

	@Override
	public List<HtgOtPremiumMultiplierDto> getOtPremiumMultipliers(final Integer clientId, int otPremiumBasedOn) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("otPremiumBasedOn", otPremiumBasedOn);
		params.put("clientId", clientId);
		return sessionTemplate.selectList("htgCalculationSqlMap.getOtPremiumMultipliers", params);
	}
	
	@Override
	public List<HtgLongDayRule> getLongDayRuleDetails(final Integer longDayRuleId, final String effectiveDate, final String dayOfWeek) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("longDayRuleId", longDayRuleId);
		params.put("effectiveDate", effectiveDate);
		params.put("dayOfWeek", dayOfWeek);
		return sessionTemplate.selectList("htgCalculationSqlMap.getLongDayRuleDetails", params);
	}

	@Override
	public HtgPreviousTcDayDetails getPreviousDayMultiplier(Long timecardDayId) {
		return sessionTemplate.selectOne("htgCalculationSqlMap.getPreviousDayMultiplier", timecardDayId);
	}

	@Override
	public List<HtgStateMinimumWage> getStateMinimumWage(Integer locationId, String effectiveDate, String workState) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("effectiveDate", effectiveDate);
		params.put("locationId", locationId);
		params.put("workState", workState);
		return sessionTemplate.selectList("htgCalculationSqlMap.getStateMinimumWage", params);
	}

	@Override
	public HtgPreviousTcDayDetails getPreviousTotalHours(Integer projectEmployeeId, Long timecardHeaderId, int dayNumber, String startOfWeek, Long batchId) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectEmployeeId", projectEmployeeId);
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("dayNumber", dayNumber);
		params.put("startOfWeek", startOfWeek);
		params.put("batchId", batchId);
		return sessionTemplate.selectOne("htgCalculationSqlMap.getPreviousTotalHours", params);
	}
	
	@Override
	public HtgSohRule getSohRule(Map<String, Object> params) {
		return sessionTemplate.selectOne("htgCalculationSqlMap.getSohRule", params);
	}
	
	@Override
	public HtgSohRule getSohRuleByContract(Map<String, Object> params) {
		return sessionTemplate.selectOne("htgCalculationSqlMap.getSohRuleByContract", params);
	}
	
	
	@Override
	public HtgSohRule getSohRuleByContractForFED(Map<String, Object> params) {
		return sessionTemplate.selectOne("htgCalculationSqlMap.getSohRuleByContractForFED", params);
	}
	
	@Override
	public String checkExpensesActiveorNot(Long timecardHeaderId) {
		logger.debug("To check whether expenses are active or not form Tc texpenses");
		String expenses = sessionTemplate.selectOne("htgCalculationSqlMap.checkExpensesActiveorNot", timecardHeaderId);
		return expenses;
	}
	
	@Override
	public String checkExpenseDefinitionActiveorNot(Integer expenseDefinitionId) {
		logger.debug("To check whether expenses are active or not form Expense definition");
		String expenses = sessionTemplate.selectOne("htgCalculationSqlMap.checkExpenseDefinitionActiveorNot", expenseDefinitionId);
		return expenses;
	}
	
	@Override
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public Integer getWeeklyMpsforTC(Long timecardHeaderId, Integer projectEmpId) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectEmpId", projectEmpId);
		params.put("timecardHeaderId", timecardHeaderId);
		return sessionTemplate.selectOne("htgCalculationSqlMap.getWeeklyMpsforTC", params);
	}
	
	
	@Override
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public Integer getConsecutiveDaysCount(Long timecardHeaderId, Integer projectEmpId, Integer limit) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectEmpId", projectEmpId);
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("limit", limit);
		return sessionTemplate.selectOne("htgCalculationSqlMap.getConsecutiveDaysCount", params);
	}
	
	@Override
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public List<CrewTimecardDayDto> getPrevWeekTcDetials(Long timecardHeaderId) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		return sessionTemplate.selectList("htgCalculationSqlMap.getPrevWeekTcDetials", params);
	}
	
	@Override
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public Integer getPrevWeekMaxConsecDay(Long batchId, Integer projEmpId, String startOfWeek) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("projEmpId", projEmpId);
		params.put("startOfWeek", startOfWeek);
		return sessionTemplate.selectOne("htgCalculationSqlMap.getPrevWeekMaxConsecDay", params);
	}

	public BigDecimal getStateminCallhours(Integer unionLocalId, Integer locationId,String workState, String workDate) {
		logger.info("CrewTimecardDaoImpl -> getStateminCallhours");
		BigDecimal stateMinCallhours = BigDecimal.valueOf(0.0);
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("unionLocalId", unionLocalId);
		params.put("locationId", locationId);
		params.put("workState", workState);
		params.put("workDate", workDate);

		stateMinCallhours = sessionTemplate.selectOne("htgCalculationSqlMap.getStateminCallhours", params);
		return CommonUtil.nullCheck(stateMinCallhours);
	}
}
