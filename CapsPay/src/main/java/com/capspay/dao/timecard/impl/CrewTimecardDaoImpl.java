package com.capspay.dao.timecard.impl;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import com.capspay.dto.common.*;
import com.capspay.model.eor.EorEmployeeDeduction;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.timecard.CrewTimecardDao;
import com.capspay.dto.projects.BatchDefaultDto;
import com.capspay.dto.setup.HolidayDateDto;
import com.capspay.dto.timecard.AutomateIngestionTimecardDto;
import com.capspay.dto.timecard.AutomationProjectEmployeeDto;
import com.capspay.dto.timecard.CrewTimecardDayDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.GrossDto;
import com.capspay.dto.timecard.ModifiedTimecardTrackingKeysDto;
import com.capspay.dto.timecard.TimecardDetailDto;
import com.capspay.dto.timecard.TimecardOccupationComboDto;
import com.capspay.model.common.TcHtgLog;

@Repository
public class CrewTimecardDaoImpl implements CrewTimecardDao {

	private static final Logger logger = LoggerFactory.getLogger(CrewTimecardDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Autowired
	private CommonDao commonDao;
	
	@Override
	public List<CrewTimecardHeaderDto> getCrewTimecardDefaultsSettingBySsn(Integer eorId, Integer clientId, Integer projectId, Long batchId, String sscn, Integer eorEmployeeId, Long timecardHeaderId) {
		logger.info("CrewTimecardDaoImpl -> getCrewTimecardDefaultsSettingBySsn");
		List<CrewTimecardHeaderDto> crewTimecardList = new ArrayList<CrewTimecardHeaderDto>();
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("clientId", clientId);
		params.put("projectId", projectId);
		params.put("batchId", batchId);
		params.put("ssn", sscn);
		if (eorEmployeeId == null) {
			params.put("eorEmployeeId", 0);
		} else {
			params.put("eorEmployeeId", eorEmployeeId);	
		}
		
		params.put("timecardHeaderId", timecardHeaderId);
		crewTimecardList = sessionTemplate.selectList("crewTimecardSqlMap.getCrewTimecardDefaultsSettingBySsn", params);
		return crewTimecardList;
	}

	@Override
	public CrewTimecardHeaderDto saveOrUpdateCrewTimecard( CrewTimecardHeaderDto crewTimecardHeaderDto) {
		logger.info("CrewTimecardDaoImpl -> saveOrUpdateCrewTimecard");
		return entityManager.merge(crewTimecardHeaderDto);
	}

	@Override
	public CrewTimecardHeaderDto getCrewTimecardHeaderDetail(Long timecardHeaderId) {
		logger.info("CrewTimecardDaoImpl -> getCrewTimecardHeaderDetail" + timecardHeaderId);
		return sessionTemplate.selectOne("crewTimecardSqlMap.getCrewTimecardHeaderDetail", timecardHeaderId);
	}
	
	@Override
	public List<CrewTimecardHeaderDto> getCrewTimecardHeaderDetailListByBatch(Long batchId) {
		logger.info("CrewTimecardDaoImpl -> getCrewTimecardHeaderDetailListByBatch" + batchId);
		return sessionTemplate.selectList("crewTimecardSqlMap.getCrewTimecardHeaderDetailListByBatch", batchId);
	}

	@Override
	public List<CrewTimecardDayDto> getCrewTimecardDayList(Long timecardHeaderId) {
		logger.info("CrewTimecardDaoImpl -> getCrewTimecardDayList" + timecardHeaderId);
		return sessionTemplate.selectList("crewTimecardSqlMap.getCrewTimecardDayList", timecardHeaderId);
	}
	
	@Override
	public List<BatchDefaultDto> getBatchDefaultList(Long batchId) {
		logger.info("CrewTimecardDaoImpl -> getBatchDefaultList" + batchId);
		return sessionTemplate.selectList("crewTimecardSqlMap.getBatchDefaultList", batchId);
	}
	
	@Override
	public List<BatchDefaultDto> getBatchDefaultListForVenueClient(Long batchId, Integer occupationId) {
		logger.info("CrewTimecardDaoImpl -> getBatchDefaultListForVenueClient");
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("occupationId", occupationId);
		return sessionTemplate.selectList("crewTimecardSqlMap.getBatchDefaultListForVenueClient", params);
	}
	
	@Override
	public CrewTimecardHeaderDto getCrewTimecardDefaultsSettingByBatchId(Long batchId) {
		logger.info("CrewTimecardDaoImpl -> getCrewTimecardDefaultsSettingByBatchId");
		return sessionTemplate.selectOne("crewTimecardSqlMap.getCrewTimecardDefaultsSettingByBatchId", batchId);
	}
	
	@Override
	public List<TimecardDetailDto> getTimecardDetails(Long timecardHeaderId, Integer isClientUser) {
		logger.info("CrewTimecardDaoImpl -> getTimecardDetails" + timecardHeaderId);
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("isClientUser", isClientUser);
		return sessionTemplate.selectList("crewTimecardSqlMap.getTimecardDetails", params);
	}
	
	@Override
	public List<GrossDto> getTimecardGrossList(Long timecardHeaderId) {
		logger.info("CrewTimecardDaoImpl -> getTimecardGrossList" + timecardHeaderId);
		return sessionTemplate.selectList("crewTimecardSqlMap.getTimecardGrossList", timecardHeaderId);
	}
	
	@Override
	public List<TimecardOccupationComboDto> getProjectEmployeeOccupationComboListForTimecard(Long projectEmployeeId) {
		logger.info("CrewTimecardDaoImpl -> getProjectEmployeeOccupationComboListForTimecard");
		return sessionTemplate.selectList("crewTimecardSqlMap.getTimecardProjectEmployeeOccupationList", projectEmployeeId);
	}
	
	@Override
	public List<HolidayDateDto> getWorkWeeksHolidayListForContractUnion(Integer contractId, String unionId, String startOfWeek, String endOfWeek) {
		logger.info("CrewTimecardDaoImpl -> getWorkWeeksHolidayListForContractUnion");
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("contractId", contractId);
		params.put("unionId", unionId);
		params.put("startOfWeek", startOfWeek);
		params.put("endOfWeek", endOfWeek);
		return sessionTemplate.selectList("crewTimecardSqlMap.getWorkWeeksHolidayListForContractUnion", params);
	}
	
	@Override
	public List<HolidayDateDto> getWorkWeeksHolidayList(Long timecardHeaderId, Integer projectEmployeeId, String startOfWeek, String endOfWeek) {
		logger.info("CrewTimecardDaoImpl -> getWorkWeeksHolidayList");
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("startOfWeek", startOfWeek);
		params.put("endOfWeek", endOfWeek);
		params.put("projectEmployeeId", projectEmployeeId);
		return sessionTemplate.selectList("crewTimecardSqlMap.getWorkWeeksHolidayList", params);
	}
	
	@Override
	public List<KeyValuePairDto> getTotalWindowData(Long timecardHeaderId) {
		logger.info("CrewTimecardDaoImpl -> getTotalWindowData");
		return sessionTemplate.selectList("crewTimecardSqlMap.getTotalWindowData", timecardHeaderId);
	}
	
	@Override
	public void unDeleteTimecards(Integer updateUser, String timecardHeaderId, String hourTimecardHeaderId) {
		logger.info("TimecardDaoImpl -> deleteTimecards");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("hourTimecardHeaderId", Long.parseLong(hourTimecardHeaderId));
		params.put("updateUser", updateUser);
		params.put("return", 0);
		sessionTemplate.update("crewTimecardSqlMap.unDeleteTimecards", params);
	}
	
	@Override
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public List<AutomateIngestionTimecardDto> getAutomateTimecards(Long PayrollInputId, Long batchId, Integer userId) {
		logger.info("TimecardDaoImpl -> getAutomateTimecards");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("PayrollInputId", PayrollInputId);
		params.put("batchId", batchId);
		params.put("userId", userId);
		return sessionTemplate.selectList("crewTimecardSqlMap.getAutomateTimecards", params); 
	}
	
	
	@Override
	public void updatePayrollInputProcessed(Long payrollInputId, Integer status) {
		logger.info("TimecardDaoImpl -> updatePayrollInputProcessed");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("payrollInputId", payrollInputId);
		params.put("status", status);
		sessionTemplate.update("crewTimecardSqlMap.updatePayrollInputProcessed", params);
	}
	
	
	@Override
	public void updatePayrollInputErrored(Long payrollInputId, Integer status) {
		logger.info("TimecardDaoImpl -> updatePayrollInputErrored");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("payrollInputId", payrollInputId);
		params.put("status", status);
		sessionTemplate.update("crewTimecardSqlMap.updatePayrollInputErrored", params);
	}
	
	@Override
	public String getPayrollInput(Long payrollInputId) {
		logger.info("TimecardDaoImpl -> getPayrollInput");
		return sessionTemplate.selectOne("crewTimecardSqlMap.getPayrollInput", payrollInputId); 
	}
	
	
	@Override
	public AutomationProjectEmployeeDto getAutomationProjectEmpDetails(AutomationProjectEmployeeDto projectEmpDto) {
		logger.info("TimecardDaoImpl -> getAutomationProjectEmpDetails");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("firstName", projectEmpDto.getFirstName());
		params.put("lastName", projectEmpDto.getLastName());
		params.put("ssn", projectEmpDto.getSsn());
		params.put("clientId", projectEmpDto.getClientId());
		params.put("projectId", projectEmpDto.getProjectId());
		params.put("zip", projectEmpDto.getZip());
		params.put("union", projectEmpDto.getUnion());
		
		AutomationProjectEmployeeDto projDto = sessionTemplate.selectOne("crewTimecardSqlMap.getPayrollInput", params);
		projectEmpDto.setContractId(projDto.getContractId());
		projectEmpDto.setClientEmpId(projDto.getClientEmpId());
		projectEmpDto.setProjectEmpId(projDto.getProjectEmpId());
		
		return projectEmpDto;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	public void updateEmployeeGrossWithRoundingValue(Long timecardHeaderId) {
		logger.info("TimecardDaoImpl -> updateEmployeeGrossWithRoundingValue");
		sessionTemplate.update("crewTimecardSqlMap.updateEmployeeGrossWithRoundingValue", timecardHeaderId);
	}

	@Override
	public List<ModifiedTimecardTrackingKeysDto> getTimecardTrackingKeys(Long timecardHeaderId, String changeType) {
		commonDao.saveAPILog("getTimecardTrackingKeys", "retrieving tracking keys", "TimecardDaoImpl -> getTimecardTrackingKeys|"+timecardHeaderId, null);
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("changeType",changeType);
		return sessionTemplate.selectList("crewTimecardSqlMap.getTimecardTrackingKeys", params); 
	}
	
	@Override
	public Integer getTimecardModifiedTkId(Long timecardHeaderId, String changeType) {
		logger.info("TimecardDaoImpl -> getTimecardTrackingKeys");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("changeType",changeType);
		return sessionTemplate.selectOne("crewTimecardSqlMap.getTimecardModifiedTkId", params); 
	}
	
	@Override
	public Integer insertTimecardModifiedTk(Long timecardHeaderId, String currentTkJson, String previousTkJson, Integer createdBy, String changeType) {
		logger.info("TimecardDaoImpl -> getTimecardTrackingKeys|"+timecardHeaderId);
		commonDao.saveAPILog("updateTimecardModifiedTk", "Inserting modfiedTk table", "TimecardDaoImpl -> getTimecardTrackingKeys|"+timecardHeaderId, null);
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("currentTkJson",currentTkJson);
		params.put("previousTkJson", previousTkJson);
		params.put("createdBy",createdBy);
		params.put("changeType",changeType);
		
		return sessionTemplate.insert("crewTimecardSqlMap.insertTimecardModifiedTk", params); 
	}
	
	@Override
	public Integer updateTimecardModifiedTk(Long timecardHeaderId, String currentTkJson, String previousTkJson, Integer updatedBy, String changeType) {
		logger.info("TimecardDaoImpl -> getTimecardTrackingKeys|"+timecardHeaderId);
		commonDao.saveAPILog("updateTimecardModifiedTk", "Updating modfiedTk table", "TimecardDaoImpl -> getTimecardTrackingKeys|"+timecardHeaderId, null);
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("currentTkJson",currentTkJson);
		params.put("previousTkJson", previousTkJson);
		params.put("updatedBy",updatedBy);
		params.put("changeType",changeType);
		
		return sessionTemplate.update("crewTimecardSqlMap.updateTimecardModifiedTk", params); 
	}
	
	@Override
	public Integer updateTrackingKeys(Long timecardHeaderId) {
		commonDao.saveAPILog("updateTrackingKeys", "Invoking DB to update keys", timecardHeaderId+"", null);
		return sessionTemplate.update("crewTimecardSqlMap.updateTrackingKeys", timecardHeaderId); 
		
		
	}

	@Override
	public void crewcardCalculationWithPresumedSalary(Long timecardHeaderId) {
		commonDao.saveAPILog("crewcardCalculationWithPresumedSalary", "Invoking DB to insert gross,units and paytype", timecardHeaderId+"", null);
		sessionTemplate.update("crewTimecardSqlMap.crewcardCalculationWithPresumedSalary", timecardHeaderId); 			
	}

	@Override
	public Map<String, String> getClientCOIErrorMessage(Long timecardHeaderId,Long batchId) {
		commonDao.saveAPILog("getClientCOIErrorMessage", "Client COI Warning","Getting COI warning Message for TCHeaderId - " +timecardHeaderId, null);
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("batchId",batchId);
				
		return sessionTemplate.selectOne("crewTimecardSqlMap.getClientCOIErrorMessage", params);
	}
	
	@Override
	public void updateCOIExpireMailSentOn(Long timecardHeaderId) {
		commonDao.saveAPILog("updateCOIExpireMailSentOn", "Client COI Warning","Updating TimeStamp for TCHeaderId - " +timecardHeaderId, null);
		 sessionTemplate.update("crewTimecardSqlMap.updateCOIExpireMailSentOn", timecardHeaderId);
	}

	@Override
	public String getMainCoordinator(Long batchId) {
		commonDao.saveAPILog("getMainCoordinator", "Client COI Warning"," For BatchId - " +batchId, null);
		return sessionTemplate.selectOne("crewTimecardSqlMap.getMainCoordinator", batchId);
	}
	
	@Override
	@Transactional
	public void saveHtgLog(TcHtgLog tcHtgLog) {
		 entityManager.merge(tcHtgLog);
	}
	
	@Override
	public ComputeTimecardDetailsDto getComputeTimecardDetails(Long batchId, Long timecardHeaderId, Integer updatedUser){
		ComputeTimecardDetailsDto computeTimecardDetails = new ComputeTimecardDetailsDto();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("batchId",batchId);
		params.put("updatedUser",updatedUser);
		computeTimecardDetails = sessionTemplate.selectOne("crewTimecardSqlMap.getComputeTimecardDetails", params);
		return computeTimecardDetails;
	}

	@Override
	public List<ProcessTimecardDto> saveOrUpdateCrewTimecardFromPayrollInput(Long payrollInputId, Long batchId, Integer updateUser) throws Exception {
		List<ProcessTimecardDto> response = new ArrayList<ProcessTimecardDto>();
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("payrollInputId", payrollInputId);
		params.put("batchId", batchId);
		params.put("updateUser", updateUser);
		response = sessionTemplate.selectList("crewTimecardSqlMap.saveOrUpdateCrewTimecardFromPayrollInput", params);
		return response;
	}

	@Override
	public void deleteTimecardDetails(Long payrollInputId, Long batchId, Integer updateUser) throws Exception {
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("payrollInputId", payrollInputId);
		params.put("batchId", batchId);
		params.put("updateUser", updateUser);
		sessionTemplate.update("crewTimecardSqlMap.deleteTimecardDetails", params);
	}

	@Override
	public List<ProcessTimecardDto> validateTimecardDetails(Long payrollInputId, Long batchId, Integer updateUser) throws Exception {
		List<ProcessTimecardDto> response = new ArrayList<ProcessTimecardDto>();
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("payrollInputId", payrollInputId);
		params.put("batchId", batchId);
		params.put("updateUser", updateUser);
		response = sessionTemplate.selectList("crewTimecardSqlMap.validateTimecardDetails", params);
		return response;
	}

	@Override
	public ClientCOIDetailsDto getDetailsForClientCOIExpired(Long timeCardHeaderId, Long batchId,Integer clientId){
		ClientCOIDetailsDto response = new ClientCOIDetailsDto();
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("timeCardHeaderId", timeCardHeaderId);
		params.put("batchId", batchId);
		params.put("clientId", clientId);
		response = sessionTemplate.selectOne("crewTimecardSqlMap.getDetailsForClientCOIExpired", params);
		return response;
	}
    @Override
	public void calculateNonDiscretionaryGross(Long timecardHeaderId,Integer updatedUser) {
		logger.info("CrewTimecardDaoImpl -> calculateNonDiscretionaryGross timecardHeaderId: "+timecardHeaderId+" updatedUser: "+updatedUser);
		Map<String, Object> params  = new HashMap<>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("updatedUser", updatedUser);
		sessionTemplate.update("crewTimecardSqlMap.calculateNonDiscretionaryGross", params);
	}

	@Override
	public BigDecimal get401KAmount (Long timecardHeaderId) throws Exception {
		BigDecimal deductionAmount401K = BigDecimal.ZERO;
		try {
			deductionAmount401K = sessionTemplate.selectOne("crewTimecardSqlMap.get401KDeductionAmount", timecardHeaderId);
			return deductionAmount401K != null ? deductionAmount401K : BigDecimal.ZERO;
		} catch (Exception e) {
			throw e;
		}
	}

	@Override
	public void calculateNonDiscretionaryGrossforOverTime(Long timecardHeaderId,Integer updatedUser) {
		logger.info("CrewTimecardDaoImpl -> calculateNonDiscretionaryGrossforOverTime timecardHeaderId: "+timecardHeaderId+" updatedUser: "+updatedUser);
		Map<String, Object> params  = new HashMap<>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("updatedUser", updatedUser);
		sessionTemplate.update("crewTimecardSqlMap.calculateNonDiscretionaryGrossforOverTime", params);
	}

	@Override
	public Map<Object, Object> getIgnorePremiumOt(Long batchId) {
		return sessionTemplate.selectOne("crewTimecardSqlMap.getIgnorePremiumOt", batchId);
	}
	@Override
	public int checkTimecardModified(Long timecardHeaderId, String updateDatetime) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("updateDatetime", updateDatetime);
		return sessionTemplate.selectOne("crewTimecardSqlMap.checkTimecardModified", params);
	}

}
