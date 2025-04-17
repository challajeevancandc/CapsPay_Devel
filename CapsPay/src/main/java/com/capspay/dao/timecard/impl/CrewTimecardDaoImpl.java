package com.capspay.dao.timecard.impl;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import com.capspay.dto.common.ClientCOIDetailsDto;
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
import com.capspay.dto.common.KeyValuePairDto;
import com.capspay.dto.common.ProcessTimecardDto;
import com.capspay.dto.projects.BatchDefaultDto;
import com.capspay.dto.setup.HolidayDateDto;
import com.capspay.dto.timecard.AutomateIngestionTimecardDto;
import com.capspay.dto.timecard.CrewTimecardDayDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.GrossDto;
import com.capspay.dto.timecard.ModifiedTimecardTrackingKeysDto;
import com.capspay.dto.timecard.TimecardDayTrackingKeysDto;
import com.capspay.dto.timecard.TimecardDetailDto;
import com.capspay.dto.timecard.TimecardExpenseTrackingKeysDto;
import com.capspay.dto.timecard.TimecardOccupationComboDto;

import com.capspay.dto.timecard.TimecardTrackingKeysDto;
import com.capspay.dao.common.CommonDao;

@Repository
public class CrewTimecardDaoImpl implements CrewTimecardDao {

	private static final Logger logger = LoggerFactory.getLogger(CrewTimecardDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Autowired
	CommonDao commonDao;
	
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
		logger.info("CrewTimecardDaoImpl -> unDeleteTimecards");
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
		logger.info("CrewTimecardDaoImpl -> getAutomateTimecards");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("PayrollInputId", PayrollInputId);
		params.put("batchId", batchId);
		params.put("userId", userId);
		return sessionTemplate.selectList("crewTimecardSqlMap.getAutomateTimecards", params); 
	}
	
	
	@Override
	public void updatePayrollInputProcessed(Long payrollInputId, Integer status) {
		logger.info("CrewTimecardDaoImpl -> updatePayrollInputProcessed");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("payrollInputId", payrollInputId);
		params.put("status", status);
		sessionTemplate.update("crewTimecardSqlMap.updatePayrollInputProcessed", params);
	}
	
	
	@Override
	public void updatePayrollInputErrored(Long payrollInputId, Integer status) {
		logger.info("CrewTimecardDaoImpl -> updatePayrollInputErrored");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("payrollInputId", payrollInputId);
		params.put("status", status);
		sessionTemplate.update("crewTimecardSqlMap.updatePayrollInputErrored", params);
	}
	
	@Override
	public String getPayrollInput(Long payrollInputId) {
		logger.info("CrewTimecardDaoImpl -> getPayrollInput");
		return sessionTemplate.selectOne("crewTimecardSqlMap.getPayrollInput", payrollInputId); 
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
	public void crewcardCalculationWithPresumedSalary(Long timecardHeaderId) {
		commonDao.saveAPILog("crewcardCalculationWithPresumedSalary", "Invoking DB to insert gross,units and paytype", timecardHeaderId+"", null);
		sessionTemplate.update("crewTimecardSqlMap.crewcardCalculationWithPresumedSalary", timecardHeaderId); 			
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
	public ClientCOIDetailsDto getDetailsForClientCOIExpired(Long timeCardHeaderId, Long batchId, Integer clientId){
		ClientCOIDetailsDto response = new ClientCOIDetailsDto();
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("timeCardHeaderId", timeCardHeaderId);
		params.put("batchId", batchId);
		params.put("clientId", clientId);
		response = sessionTemplate.selectOne("crewTimecardSqlMap.getDetailsForClientCOIExpired", params);
		return response;
	}

    @Override
	public void calculateNonDiscretionaryGrossMP(Long timecardHeaderId,Integer updatedUser) {
		logger.info("CrewTimecardDaoImpl -> calculateNonDiscretionaryGross");
		Map<String, Object> params  = new HashMap<>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("updatedUser", updatedUser);
		sessionTemplate.update("crewTimecardSqlMap.calculateNonDiscretionaryGrossMP", params);
	}

	@Override
	public List<Map<String, Object>>  get401KDeductionDetails (Long timecardHeaderId) throws Exception {
		List<Map<String, Object>> ded401KDetails=new ArrayList<>();
		try {
			ded401KDetails = sessionTemplate.selectList("crewTimecardSqlMap.get401KDeductionDetails", timecardHeaderId);
			return ded401KDetails != null ? ded401KDetails : null;
		} catch (Exception e) {
			throw e;
		}
	}
	@Override
	public int checkTimecardModified(Long timecardHeaderId, String updateDatetime) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("updateDatetime", updateDatetime);
		return sessionTemplate.selectOne("crewTimecardSqlMap.checkTimecardModified", params);
	}

	@Override
	public Map<Object, Object> getIgnorePremiumOt(Long batchId) {
		return sessionTemplate.selectOne("crewTimecardSqlMap.getIgnorePremiumOt", batchId);
	}

	public Map<String, Object> getMinCallHours(Integer contractId,Integer unionLocalId,Integer scheduleId,String occCode, String workStartDate) throws Exception {
		logger.info("CrewTimecardDaoImpl -> getMinCallHours contractId: "+contractId+" unionLocalId: "+unionLocalId+" scheduleId: "+scheduleId+" occCode: "+occCode);
		Map<String, Object> params = new HashMap<>();
		List<Map<String, Object>> minCallHoursList = new ArrayList<>();
		Map<String, Object> minCallHours = new HashMap<>();
		params.put("contractId", contractId);
		params.put("unionLocalId", unionLocalId);
		params.put("scheduleId", scheduleId);
		params.put("occCode", occCode);
		params.put("workStartDate", workStartDate);
		minCallHoursList = sessionTemplate.selectList("crewTimecardSqlMap.getMinCallHours", params);
		if(minCallHoursList != null && minCallHoursList.size() > 1) {
			throw new Exception("More than one min call hour setup found.");
		}else if(minCallHoursList != null && minCallHoursList.size() != 0) {
			minCallHours = minCallHoursList.get(0);
		}
		return minCallHours;
	}

	@Override
	public void calculateNonDiscretionaryGrossOT(Long timecardHeaderId,Integer updatedUser) {
		logger.info("CrewTimecardDaoImpl -> calculateNonDiscretionaryGrossOT timecardHeaderId: "+timecardHeaderId+" updatedUser: "+updatedUser);
		Map<String, Object> params  = new HashMap<>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("updatedUser", updatedUser);
		sessionTemplate.update("crewTimecardSqlMap.calculateNonDiscretionaryGrossOT", params);
	}

	@Override
    public Map<String, Object> getContractScheduleOccupationDetails(Integer unionLocalId,
                                                             Integer clientId,
                                                             Integer projectId,
                                                             Integer locationId,
                                                             String contractType,
                                                             Integer scheduleOccupationId,
                                                             Integer HireLocationId,
                                                             String occCode) throws Exception{


		Map<String, Object> params = new HashMap<>();
		params.put("unionLocalId",unionLocalId);
		params.put("clientId",clientId);
		params.put("projectId",projectId);
		params.put("locationId",locationId);
		params.put("contractType",contractType);
		params.put("scheduleOccupationId",scheduleOccupationId);
		params.put("HireLocationId",HireLocationId);
		params.put("occCode",occCode);
		return sessionTemplate.selectOne("crewTimecardSqlMap.getContractScheduleOccupationDetails", params);

	}
}
