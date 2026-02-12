package com.capspay.dao.timecard.impl;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.timecard.HourTimecardDao;
import com.capspay.dto.client.ClientProdJobNumberDto;
import com.capspay.dto.projects.BatchDefaultsDto;
import com.capspay.dto.projects.ProjectEmployeeDto;
import com.capspay.dto.projects.ProjectEmployeeOccupationDto;
import com.capspay.dto.projects.ProjectLocationDto;
import com.capspay.dto.system.LocationDto;
import com.capspay.dto.timecard.*;
import com.capspay.model.batch.TaxOverride;
import com.capspay.model.client.ClientEmployee;
import com.capspay.model.common.Note;
import com.capspay.model.projects.ProjectEmployee;
import com.capspay.model.projects.ProjectEmployeeOccupation;
import com.capspay.model.timecard.TimecardDay;
import com.capspay.model.timecard.TimecardGross;
import com.capspay.model.timecard.TimecardHeader;
import com.capspay.model.timecard.TimecardHeaderTrackingKeys;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import com.capspay.utils.CommonUtil;
import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.apache.commons.lang.exception.ExceptionUtils;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

@Repository
public class HourTimecardDaoImpl implements HourTimecardDao {

	private static final Logger logger = LoggerFactory.getLogger(HourTimecardDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Autowired
	 private SqlSessionTemplate rptSessionTemplate;
	
	@Autowired
	CommonDao commonDao;
	
	@Override
	public List<HourTimecardDto> getEmployeeDetailsBySSN(Integer eorId, Integer clientId, Integer projectId, Long batchId, String sscn, Integer eorEmployeeId, Long timecardHeaderId) {
		logger.info("HourTimecardDaoImpl -> getEmployeeDetailsBySSN");
		List<HourTimecardDto> employeeList = new ArrayList<HourTimecardDto>();
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("clientId", clientId);
		params.put("projectId", projectId);
		params.put("batchId", batchId);
		params.put("ssn", sscn);
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("timecardHeaderId", timecardHeaderId);
		employeeList = sessionTemplate.selectList("hourTimecardSqlMap.getEmployeeDetailsBySSN", params);
		return employeeList;
	}
	
	@Override
	public BatchDefaultsDto getBatchDefaultsByBatchId(Long batchId) {
		logger.info("HourTimecardDaoImpl -> getBatchDefaultsByBatchId");
		return sessionTemplate.selectOne("hourTimecardSqlMap.getBatchDefaultsByBatchId", batchId);
	}
	
	@Override
	public ProjectEmployeeDto getProjectEmployeeDetail(Integer projectEmployeeId) {
		logger.info("HourTimecardDaoImpl -> getProjectEmployeeDetail");
		return sessionTemplate.selectOne("hourTimecardSqlMap.getProjectEmployeeDetail", projectEmployeeId);
	}

	@Override
	public ProjectEmployeeOccupationDto getOccupationDetail(Integer projectEmployeeId, Integer contractUnionScheduleOccupationId) {
		logger.info("HourTimecardDaoImpl -> getOccupationDetail");
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("projectEmployeeId",projectEmployeeId);
		params.put("contractUnionScheduleOccupationId",contractUnionScheduleOccupationId);
		return sessionTemplate.selectOne("hourTimecardSqlMap.getOccupationDetail", params);
	}

	@Override
	public ProjectEmployeeOccupationDto createNewOccupation(HourTimecardGrossDto HourTimecardGrossDto, ProjectEmployeeDto projectEmployeeDto) {
//		ProjectEmployeeOccupation projectEmployeeOccupation = new ProjectEmployeeOccupation();
//		entityManager.merge(projectEmployeeOccupation);
		return null;
	}
	
	@Override
	public ClientEmployee saveOrUpdateClientEmployee(ClientEmployee clientEmployee) {
		logger.info("HourTimecardDaoImpl -> saveOrUpdateClientEmployee");
		clientEmployee =  entityManager.merge(clientEmployee);
		entityManager.flush();
		return clientEmployee;
	}
	
	@Override
	public TimecardHeaderDto getTimecardHeaderDetail(Long timecardHeaderId) {
		logger.info("HourTimecardDaoImpl -> getTimecardHeaderDetail");
		return sessionTemplate.selectOne("hourTimecardSqlMap.getTimecardHeaderDetail", timecardHeaderId);
	}
	
	@Override
	public List<HourTimecardGrossDto> getHourTimecardHeaderDetail(Long timecardHeaderId) {
		logger.info("HourTimecardDaoImpl -> getHourTimecardHeaderDetail");
		return sessionTemplate.selectList("hourTimecardSqlMap.getHourTimecardHeaderDetail", timecardHeaderId);
	}
	
	@Override
	public List<HourTimecardGrossDto> getHourTimecardHeaderOverrideDetail(Long timecardHeaderId) {
		logger.info("HourTimecardDaoImpl -> getHourTimecardHeaderOverrideDetail");
		return sessionTemplate.selectList("hourTimecardSqlMap.getHourTimecardHeaderOverrideDetail", timecardHeaderId);
	}

	@Override
	public ProjectEmployee saveOrUpdateProjectEmployee(ProjectEmployee projectEmployee) {
		logger.info("HourTimecardDaoImpl -> saveOrUpdateProjectEmployee");
		projectEmployee = entityManager.merge(projectEmployee);
		entityManager.flush();
		return projectEmployee;
	}

	@Override
	public ProjectEmployeeOccupation saveOrUpdateProjectEmployeeOccupation(ProjectEmployeeOccupation projectEmployeeOccupation) {
		logger.info("HourTimecardDaoImpl -> saveOrUpdateProjectEmployeeOccupation");
		projectEmployeeOccupation = entityManager.merge(projectEmployeeOccupation);
		entityManager.flush();
		return projectEmployeeOccupation;
	}

	@Override
	public TimecardHeader saveOrUpdateTimecardHeader(TimecardHeader timecardHeader) {
		logger.info("HourTimecardDaoImpl -> saveOrUpdateTimecardHeader");
		timecardHeader = entityManager.merge(timecardHeader);
		entityManager.flush();
		return timecardHeader;
	}
	
	@Override
	public TimecardHeaderTrackingKeys saveOrUpdateTimecardHeaderTrackingkeys(TimecardHeaderTrackingKeys timecardHeaderTrackingKeys) {
		logger.info("HourTimecardDaoImpl -> saveOrUpdateTimecardHeaderTrackingkeys");
		timecardHeaderTrackingKeys = entityManager.merge(timecardHeaderTrackingKeys);
		return timecardHeaderTrackingKeys;
	}
	
	@Override
	public void refreshTimecardHeader(TimecardHeader timecardHeader) {
		logger.info("HourTimecardDaoImpl -> refreshTimecardHeader");
		entityManager.refresh(timecardHeader);
	}

	@Override
	public TimecardDay saveOrUpdateTimecardDay(TimecardDay timecardDay) {
		logger.info("HourTimecardDaoImpl -> saveOrUpdateTimecardDay");
		timecardDay = entityManager.merge(timecardDay);
		entityManager.flush();
		return timecardDay;
	}

	@Override
	public TimecardGross saveOrUpdateTimecardGross(TimecardGross timecardGross) {
		logger.info("HourTimecardDaoImpl -> saveOrUpdateTimecardGross");
		if (timecardGross.getCreatedOn() == null) {
			timecardGross.setCreatedOn(new Date());
		}
		timecardGross =  entityManager.merge(timecardGross);
		entityManager.flush();
		return timecardGross;
	}
	
	@Override
	public TimecardDayDto getExistingTimecardDetails(Long timecardHeaderId, String workStartDate/*, Integer contractId, Integer occupationId, Integer projectLocationId, Integer unionLocalId, Integer contractUnionScheduleId*/) {
		logger.info("HourTimecardDaoImpl -> getExistingTimecardDetails");
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("workStartDate", workStartDate);
		return sessionTemplate.selectOne("hourTimecardSqlMap.getExistingTimecardDetails", params);
	}
	
	@Override
	public ProjectEmployeeForTimecardDto getExistingProjectEmployee(Integer clientEmployeeId, Integer contractId, Integer contractUnionId, Integer contractUnionScheduleId, Integer projectId) {
		logger.info("HourTimecardDaoImpl -> getExistingProjectEmployee");
		
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("clientEmployeeId", clientEmployeeId);
		params.put("contractId", contractId);
		params.put("contractUnionId", contractUnionId);
		params.put("contractUnionScheduleId", contractUnionScheduleId);
		params.put("projectId", projectId);
		
		return sessionTemplate.selectOne("hourTimecardSqlMap.getExistingProjectEmployee", params);
	}
	
	@Override
	public Integer updateTimecardDay(Long timecardHeaderId) {
		logger.info("HourTimecardDaoImpl -> updateTimecardDay");
		return sessionTemplate.update("hourTimecardSqlMap.updateTimecardDay", timecardHeaderId);
	}
	
	@Override
	public void deleteTimecardGross(Long timecardHeaderId, Integer userId) {
		logger.info("HourTimecardDaoImpl -> deleteTimecardGross");
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("userId", userId);
		sessionTemplate.update("hourTimecardSqlMap.deleteTimecardGross", params);
	}

	@Override
	public void updatePayCodes(Long timecardHeaderId, Long batchId) {
		logger.info("HourTimecardDaoImpl -> updatePayCodes");
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("batchId", batchId);
		sessionTemplate.update("hourTimecardSqlMap.updatePayCodes", params);
	}
	
	@Override
	public void updateSickTimeHours(Long timecardHeaderId) {
		logger.info("HourTimecardDaoImpl -> updateSickTimeHours");
		sessionTemplate.update("hourTimecardSqlMap.updateSickTimeHours", timecardHeaderId);
	}
	
	@Override
	public void updatePayCodesForFringes(Long timecardHeaderId, Long batchId) {
		logger.info("HourTimecardDaoImpl -> updatePayCodesForFringes");
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("batchId", batchId);
		sessionTemplate.update("hourTimecardSqlMap.updatePayCodesForFringes", params);
	}
	
	@Override
	public void deleteOverridenExpenseOtherPay(Long timecardHeaderId) {
		logger.info("HourTimecardDaoImpl -> deleteOverridenExpenseOtherPay");
		this.sessionTemplate.update("hourTimecardSqlMap.deleteOverridenExpenseOtherPayByTimecardHeaderId", timecardHeaderId);
		
	}
	
	@Override
	public void deleteTrackingKeysetValues(Long timecardHeaderId, Integer updateUser) {
		logger.info("HourTimecardDaoImpl -> deleteTrackingKeysetValues");
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("updateUser", updateUser);
		this.sessionTemplate.update("hourTimecardSqlMap.deleteTrackingKeysetValues", params);
	}
	
	@Override
	public void saveOrUpdateTimecardNotes(Note note) {
		//logger.info("HourTimecardDaoImpl -> saveOrUpdateTimecardNotes");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "TIMECARD", "saveOrUpdateTimecardNotes",note.getUpdateUser()!=null?note.getUpdateUser().toString():null);
		try {
		entityManager.merge(note);
		}catch(Exception e) {
			 commonDao.saveAPILog(methodName, "TIMECARD", "Exception Message : "+ ExceptionUtils.getStackTrace(e), note.getUpdateUser()!=null?note.getUpdateUser().toString():null);
			 throw e;
		}
	}
	
	@Override
	public HomeStateDto getHomeStateLocationId(Integer projectId, Integer eorEmployeeId) {
		logger.info("HourTimecardDaoImpl -> getHomeStateLocationId");
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("projectId", projectId);
		params.put("eorEmployeeId", eorEmployeeId);
		return this.sessionTemplate.selectOne("hourTimecardSqlMap.getHomeStateLocationId", params);
	}
	
	@Override
	public void updateTimecardAdjustment(Long timecardHeaderId, Long timecardHeaderOverridenFromId, Integer updateUser) {
		logger.info("HourTimecardDaoImpl -> updateTimecardAdjustment");
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("timecardHeaderOverridenFromId", timecardHeaderOverridenFromId);
		params.put("updateUser", updateUser);
		this.sessionTemplate.update("hourTimecardSqlMap.updateTimecardAdjustment", params);
	}
	
	@Override
	public void updateTimecardDayOccupation(Long timecardHeaderId) {
		logger.info("HourTimecardDaoImpl -> updateTimecardDayOccupation");
		sessionTemplate.update("hourTimecardSqlMap.updateTimecardDayOccupation", timecardHeaderId);
	}
	
	@Override
	public List<TaxOverrideDto> getTaxTypeList(Long timecardHeaderId) throws Exception {
		logger.info("HourTimecardDaoImpl -> getTaxTypeList timecardHeaderId: "+timecardHeaderId);
		List<TaxOverrideDto>  taxOverrideDtoList = new ArrayList<TaxOverrideDto>();
		taxOverrideDtoList = rptSessionTemplate.selectList("hourTimecardSqlMap.getTaxTypeList", timecardHeaderId);		
		return taxOverrideDtoList;
	}
	
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	@Override
	public void saveOrUpdateTaxOverrideAmount(TaxOverride taxOverride) throws Exception {
		try {
			entityManager.merge(taxOverride);	
		} catch(Exception e) {
			throw e;
		}
	}

	public void deleteExistingGrosses(Long timecardHeaderId) {
		try {
			getHourTimecardHeaderDetail(timecardHeaderId).forEach(gross -> {
				TimecardGross timecardGross = entityManager.find(TimecardGross.class, gross.getTimecardGrossId());
				timecardGross.setDeleted(1);
				entityManager.merge(timecardGross);
			});
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public void deleteExistingTimecardHeader(Long timecardHeaderId) {
		try {
			String methodName = new Throwable().getStackTrace()[0].getMethodName();
			commonDao.saveAPILog(methodName, "HOUR TIMECARD", "deleteExistingTimecardHeader",null);
			TimecardHeader timecardHeader = entityManager.find(TimecardHeader.class, timecardHeaderId);
			timecardHeader.setPaidGross(BigDecimal.ZERO);
			timecardHeader.setTotalGross(BigDecimal.ZERO);
			entityManager.merge(timecardHeader);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<TimecardHeaderStatusDto> getTimeCardHeaderStatusData(String timecardHeaderIds) {
		//capspay.get_TimeCard_Header_Status_Data
		List<TimecardHeaderStatusDto> result = new ArrayList<TimecardHeaderStatusDto>();

		Map<String, Object> params = new HashMap<String, Object>();
		params.put("timecardHeaderIds", timecardHeaderIds);
		result = sessionTemplate.selectList("hourTimecardSqlMap.getTimeCardHeaderStatusData", params);
		return result;
	}

	@Override
	public HomeStateForBDDto getHomeStateLocationIdforBD(Integer projectId, Integer eorEmployeeId, String zip, String LocationCode) {
		logger.info("HourTimecardDaoImpl -> getHomeStateLocationIdforBD");
        ObjectMapper mapper = new ObjectMapper();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectId", projectId);
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("zip", "".equals(CommonUtil.nullCheck(zip)) ? null : zip);
		params.put("locationCode", "".equals(CommonUtil.nullCheck(LocationCode)) ? null : LocationCode);
        try {
            commonDao.saveAPILog(
                    "getHomeStateLocationIdforBD",
                    "Validate HomeState",
                    "params for getHomeStateLocationIdforBD : " + mapper.writeValueAsString(params),
                    null
            );
        } catch (JsonProcessingException e) {
            commonDao.saveAPILog(
                    "getHomeStateLocationIdforBD",
                    "Validate HomeState",
                    "JSON_CONVERSION_ERROR",
                    null
            );
        }
        return this.sessionTemplate.selectOne("hourTimecardSqlMap.getHomeStateLocationIdforBD", params);
	}

	@Override
	public List<Integer> getLocationIdByZipCode (String zipCode) {
        commonDao.saveAPILog("getLocationIdByZipCode", "Validate HomeState", "Zip Code :"+ zipCode, null);
		List<Integer> locationId = this.sessionTemplate.selectList("hourTimecardSqlMap.getLocationIdByZipCode", zipCode);
		return locationId;
	}

	@Override
	public List<LocationDto> getLocationDetailsByState (String state) {
		List<LocationDto> locationDto = this.sessionTemplate.selectList("hourTimecardSqlMap.getLocationDetailsByState", state);
		return locationDto;
	}

	@Override
	public List<ProjectLocationDto> getProjectLocationIdByZipCode (Integer projectId, String zip) {
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("projectId", projectId);
		params.put("zip", zip);
		List<ProjectLocationDto> projectLocationDetails = this.sessionTemplate.selectList("hourTimecardSqlMap.getProjectLocationIdByZipCode", params);
		return projectLocationDetails;
	}

	@Override
	public Map<String, Object> isLocationExistsInContractWorkLocation (Integer projectId, Integer contractId, Integer locationId) {
        ObjectMapper mapper = new ObjectMapper();
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("projectId", projectId);
		params.put("locationId", locationId);
		params.put("contractId", contractId);
        try {
            commonDao.saveAPILog(
                    "isLocationExistsInContractWorkLocation",
                    "Validate HomeState",
                    "Params for isLocationExistsInContractWorkLocation : " + mapper.writeValueAsString(params),
                    null
            );
        } catch (JsonProcessingException e) {
            commonDao.saveAPILog(
                    "isLocationExistsInContractWorkLocation",
                    "Validate HomeState",
                    "JSON_CONVERSION_ERROR",
                    null
            );
        }
		Map<String, Object> exists = this.sessionTemplate.selectOne("hourTimecardSqlMap.isLocationExistsInContractWorkLocation", params);
		return exists;
	}

	@Override
	public TimecardHeaderDto getTimecardHeaderData(Long timecardHeaderId) {
		TimecardHeaderDto timecardHeader = this.sessionTemplate.selectOne("hourTimecardSqlMap.getTimecardHeaderData", timecardHeaderId);
		return timecardHeader;
	}

	@Override
	public List<ImportTimecardMessageDto> getHourTimecardIssues (Long timecardHeaderId) {
		List<ImportTimecardMessageDto> issues = this.sessionTemplate.selectList("hourTimecardSqlMap.getHourTimecardIssues", timecardHeaderId);
		return issues;
	}

	@Override
	public List<Long> getTimecardHeaderIdList(Long BatchId) {
		logger.info("HourTimecardDaoImpl -> getTimecardHeaderIdList");
		List<Long> timecardHeaderIdList = new ArrayList<Long>();
		timecardHeaderIdList = sessionTemplate.selectList("hourTimecardSqlMap.getTimecardHeaderIdList", BatchId);
		return timecardHeaderIdList;
	}

	@Override
	public List<Long> getContractIdList(Long timecardHeaderId) {
		logger.info("HourTimecardDaoImpl -> getContractIdList timecardHeaderId: " + timecardHeaderId);
		return sessionTemplate.selectList("hourTimecardSqlMap.getContractIdList", timecardHeaderId);
	}

	@Override
	public String getTaxFrequency(TaxFrequencyHeaderRequest taxFrequencyHeaderRequest) {
		Map<String, Object> params = new HashMap<>();
		params.put("batchId", taxFrequencyHeaderRequest.getBatchId());
		params.put("eorEmployeeId", taxFrequencyHeaderRequest.getEorEmployeeId());
		params.put("timecardHeaderId", taxFrequencyHeaderRequest.getTimecardHeaderId());
		params.put("projectId", taxFrequencyHeaderRequest.getProjectId());
		return sessionTemplate.selectOne("hourTimecardSqlMap.getPayFrequencyByOrder", params);
	}

	@Override
	public ClientProdJobNumberDto getCpjnDetails(Integer clientId, String cpjn) {
		Map<String, Object> params = new HashMap<>();
		params.put("clientId", clientId);
		params.put("cpjn", cpjn);
		return sessionTemplate.selectOne("hourTimecardSqlMap.getCpjnDetails", params);
	}
	@Override
	public Boolean hasCreatedCountMetEstimatedCount(Long batchId, Integer projectId) {
		Map<String, Object> params = new HashMap<>();
		params.put("batchId", batchId);
		params.put("projectId", projectId);
		return sessionTemplate.selectOne("hourTimecardSqlMap.isCountMet", params);
	}

	@Override
	public Integer checkIs111MpFlagForContract(Integer contractId) {
		return sessionTemplate.selectOne("hourTimecardSqlMap.checkIs111MpFlagForContract", contractId);
	}

	@Override
	public Integer resolveScheduleOccupationId(Long timecardDayId, Integer occupationId) {
		Map<String, Object> params = new HashMap<>();
		params.put("timecardDayId", timecardDayId);
		params.put("occupationId", occupationId);
		return sessionTemplate.selectOne("hourTimecardSqlMap.resolveScheduleOccupationId", params);
	}
}