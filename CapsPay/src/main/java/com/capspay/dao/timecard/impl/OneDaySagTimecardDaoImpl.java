package com.capspay.dao.timecard.impl;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import com.capspay.dto.timecard.TotalTrackingKeysUpdateDto;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.timecard.OneDaySagTimecardDao;
import com.capspay.dto.timecard.OneDaySagTotalDto;
import com.capspay.dto.projects.BatchDefaultDto;
import com.capspay.dto.setup.HolidayDateDto;
import com.capspay.dto.timecard.BatchDetailsData;
import com.capspay.dto.timecard.CrewTimecardDayDto;
import com.capspay.dto.timecard.ExpenseScaleRateData;
import com.capspay.dto.timecard.OneDaySagHeaderDto;
import com.capspay.dto.timecard.OtherPayScaleRateData;
import com.capspay.dto.timecard.SagExpenseDataDto;
import com.capspay.model.timecard.TimecardOtherPay;
import com.capspay.utils.ApplicationConstants;

@Repository
public class OneDaySagTimecardDaoImpl implements OneDaySagTimecardDao {

private static final Logger logger = LoggerFactory.getLogger(OneDaySagTimecardDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Override
	public List<OneDaySagHeaderDto> getTimecardDefaultsSettingBySsn(Integer eorId, Integer clientId, Integer projectId, Long batchId, String sscn, Integer eorEmployeeId, Long timecardHeaderId) {
		logger.info("OneDaySagTimecardDaoImpl -> getTimecardDefaultsSettingBySsn");
		List<OneDaySagHeaderDto> timecardList = new ArrayList<OneDaySagHeaderDto>();
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("clientId", clientId);
		params.put("projectId", projectId);
		params.put("batchId", batchId);
		params.put("ssn", sscn);
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("timecardHeaderId", timecardHeaderId);
		timecardList = sessionTemplate.selectList("oneDaySagTimecardSqlMap.getTimecardDefaultsSettingBySsn", params);
		return timecardList;
	}

	@Override
	public OneDaySagHeaderDto saveOrUpdateOneDaySagTimecard( OneDaySagHeaderDto oneDaySagHeaderDto) {
		logger.info("OneDaySagTimecardDaoImpl -> saveOrUpdateOneDaySagTimecard");
		return entityManager.merge(oneDaySagHeaderDto);
	}

	@Override
	public OneDaySagHeaderDto getTimecardHeaderDetail(Long timecardHeaderId) {
		logger.info("OneDaySagTimecardDaoImpl -> getTimecardHeaderDetail");
		return sessionTemplate.selectOne("oneDaySagTimecardSqlMap.getTimecardHeaderDetail", timecardHeaderId);
	}
	
	@Override
	public List<CrewTimecardDayDto> getTimecardDayList(Long timecardHeaderId) {
		logger.info("OneDaySagTimecardDaoImpl -> getTimecardDayList");
		return sessionTemplate.selectList("oneDaySagTimecardSqlMap.getTimecardDayList", timecardHeaderId);
	}

	@Override
	public OneDaySagHeaderDto getTimecardDefaultsSettingByBatchId(Long batchId) {
		logger.info("OneDaySagTimecardDaoImpl -> getTimecardDefaultsSettingByBatchId");
		return sessionTemplate.selectOne("oneDaySagTimecardSqlMap.getTimecardDefaultsSettingByBatchId", batchId);
	}

	@Override
	public List<HolidayDateDto> getWorkWeeksHolidayListForContractUnion( Integer contractId, String unionId, String startOfWeek, String endOfWeek) {
		logger.info("OneDaySagTimecardDaoImpl -> getWorkWeeksHolidayListForContractUnion");
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("contractId", contractId);
		params.put("unionId", unionId);
		params.put("startOfWeek", startOfWeek);
		params.put("endOfWeek", endOfWeek);
		return sessionTemplate.selectList("oneDaySagTimecardSqlMap.getWorkWeeksHolidayListForContractUnion", params);
	}

	@Override
	public List<BatchDefaultDto> getBatchDefaultList(Long batchId) {
		logger.info("OneDaySagTimecardDaoImpl -> getBatchDefaultList");
		return sessionTemplate.selectList("oneDaySagTimecardSqlMap.getBatchDefaultList", batchId);
	}
	
	@Override
	public BatchDetailsData getBatchStatus(Long batchId) {
		logger.info("OneDaySagTimecardDaoImpl -> getBatchStatus");
		return sessionTemplate.selectOne("oneDaySagTimecardSqlMap.getBatchStatus", batchId);
	}
	
	@Override
	public TimecardOtherPay saveOrUpdateTimecardOtherPay(TimecardOtherPay timecardOtherPay) {
		logger.info("OneDaySagTimecardDaoImpl -> saveOrUpdateTimecardOtherPay");
		return entityManager.merge(timecardOtherPay);
	}
	
	@Override
	public Integer deletePreviousOtherPay(Long timecardHeaderId, Integer updateUser, Long timecardDayId) {
		logger.info("OneDaySagTimecardDaoImpl -> deletePreviousOtherPay");
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("updateUser", updateUser);
		params.put("timecardDayId", timecardDayId);
		return sessionTemplate.update("oneDaySagTimecardSqlMap.deletePreviousOtherPay", params);
	}
	
	/*@Override
	public OtherPayScaleRateData getOtherPayScaleRate(Integer otherPayDefinitionId, Integer contractId) {
		logger.info("OneDaySagTimecardDaoImpl -> getOtherPayScaleRate");
		
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("contractId", contractId);
		params.put("otherPayDefinitionId", otherPayDefinitionId);
		
		return sessionTemplate.selectOne("oneDaySagTimecardSqlMap.getOtherPayScaleRate", params);
	}*/
	
	@Override
	public OtherPayScaleRateData getBatchOtherPayDefAndAssignment(String otherPayCode, Integer hireLocationId, Integer contractUnionScheduleOccupationId, Integer contractUnionId, Integer clientId, Integer contractId, Integer contractUnionScheduleId, String contractType, Long batchId) {
		logger.info("OneDaySagTimecardDaoImpl -> getBatchOtherPayDefAndAssignment");
		
		OtherPayScaleRateData otherPayData = new OtherPayScaleRateData();
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("otherPayCode", otherPayCode);
		params.put("hireLocationId", hireLocationId);
		params.put("contractUnionScheduleOccupationId", contractUnionScheduleOccupationId);
		params.put("contractUnionId", contractUnionId);
		params.put("clientId", clientId);
		params.put("contractId", contractId);
		params.put("contractUnionScheduleId", contractUnionScheduleId);
		params.put("contractType", contractType);
		params.put("batchId", batchId);
		params.put("workZone", ApplicationConstants.EMPTY_STRING);
		params.put("isProd", "on");

		otherPayData = sessionTemplate.selectOne("oneDaySagTimecardSqlMap.getBatchOtherPayDefAndAssignment", params);
		
		if (otherPayData == null) {
			otherPayData = sessionTemplate.selectOne("oneDaySagTimecardSqlMap.getOtherPayDefAndAssignment", params);
		}
		if (otherPayData == null) {
			otherPayData = sessionTemplate.selectOne("oneDaySagTimecardSqlMap.getOtherPayDetailsByOtherPayCode", otherPayCode);
		}
		
		return otherPayData;
	}
	
	@Override
	public List<OneDaySagTotalDto> getPayDetails(Long timecardHeaderId) {
		logger.info("OneDaySagTimecardDaoImpl -> getPayDetails");
		return sessionTemplate.selectList("oneDaySagTimecardSqlMap.getPayDetails", timecardHeaderId);
	}
	
	@Override
	public List<ExpenseScaleRateData> getClientDefaultExpenseDefinition(Integer clientId, Integer contractId) {
		logger.info("OneDaySagTimecardDaoImpl -> getClientDefaultExpenseDefinition");
		
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("contractId", contractId);
		
		return sessionTemplate.selectOne("oneDaySagTimecardSqlMap.getClientDefaultExpenseDefinition", params);
	}
	
	@Override
	public ExpenseScaleRateData getExpenseDefAndAssignmentList(Integer clientId, String expenseCode, Integer hireLocationId, Integer contractUnionScheduleOccupationId, Integer contractUnionId, Integer contractId, Long batchId, Integer scheduleId, String contractType) {
		logger.info("OneDaySagTimecardDaoImpl -> getExpenseDefAndAssignmentList");
		
		ExpenseScaleRateData expenseScaleRate = new ExpenseScaleRateData();
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("expenseCode", expenseCode);
		params.put("hireLocationId", hireLocationId);
		params.put("contractUnionScheduleOccupationId", contractUnionScheduleOccupationId);
		params.put("contractUnionId", contractUnionId);
		params.put("contractId", contractId);
		params.put("batchId", batchId);
		params.put("scheduleId", scheduleId);
		params.put("contractType", contractType);
		params.put("clientId", clientId);
		
		expenseScaleRate = sessionTemplate.selectOne("oneDaySagTimecardSqlMap.getBatchExpenseDefAndAssignmentList", params);
		
		if (expenseScaleRate == null) {
			expenseScaleRate = sessionTemplate.selectOne("oneDaySagTimecardSqlMap.getExpenseDefAndAssignmentList", params);
		}
		return expenseScaleRate;
	}
	
	@Override
	public SagExpenseDataDto getSagExpenseDetails(Long timecardHeaderId) {
		logger.info("OneDaySagTimecardDaoImpl -> getSagExpenseDetails");
		return sessionTemplate.selectOne("oneDaySagTimecardSqlMap.getSagExpenseDetails", timecardHeaderId);
	}
	
	@Override
	public SagExpenseDataDto getOtherPayDetails(Long timecardHeaderId) {
		logger.info("OneDaySagTimecardDaoImpl -> getOtherPayDetails");
		return sessionTemplate.selectOne("oneDaySagTimecardSqlMap.getOtherPayDetails", timecardHeaderId);
	}
	
	@Override
	public Integer updateGrossTrackingKeys(TotalTrackingKeysUpdateDto dto) {
		return sessionTemplate.update("oneDaySagTimecardSqlMap.updateGrossTrackingKeys", dto);
	}

	@Override
	public Integer updateExpenseTrackingKeys(TotalTrackingKeysUpdateDto dto) {
		return sessionTemplate.update("oneDaySagTimecardSqlMap.updateExpenseTrackingKeys", dto);
	}

	@Override
	public Integer updateOtherPayTrackingKeys(TotalTrackingKeysUpdateDto dto) {
		return sessionTemplate.update("oneDaySagTimecardSqlMap.updateOtherPayTrackingKeys", dto);
	}

	@Override
	public Integer getEffectiveCostGroupId(Long timecardHeaderId) {
		logger.info("OneDaySagTimecardDaoImpl -> getEffectiveCostGroupId");
		return sessionTemplate.selectOne("oneDaySagTimecardSqlMap.getEffectiveCostGroupId", timecardHeaderId);
	}

	@Override
	public Integer validateTk1InCostGroup(String tk1Val, Integer costGroupId) {
		logger.info("OneDaySagTimecardDaoImpl -> validateTk1InCostGroup");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("tk1Val", tk1Val);
		params.put("costGroupId", costGroupId);
		return sessionTemplate.selectOne("oneDaySagTimecardSqlMap.validateTk1InCostGroup", params);
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
