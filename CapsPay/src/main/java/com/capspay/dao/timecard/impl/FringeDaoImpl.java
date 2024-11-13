package com.capspay.dao.timecard.impl;

import java.math.BigDecimal;
import java.util.ArrayList;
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

import com.capspay.dao.timecard.FringeDao;
import com.capspay.dto.timecard.FringeDto;
import com.capspay.dto.timecard.FringeRuleDetailDto;
import com.capspay.dto.timecard.OneDayPayAssignmentDto;
import com.capspay.dto.timecard.TimecardFringeDayDataDto;
import com.capspay.dto.timecard.TimecardFringeDto;
import com.capspay.dto.timecard.TimecardHeaderDto;
import com.capspay.model.client.TimecardFringe;
import com.capspay.model.timecard.Fringe;


@Repository
public class FringeDaoImpl implements FringeDao {

	private static final Logger logger = LoggerFactory.getLogger(FringeDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	// private final CriteriaBuilder criteriaBuilder = entityManager.getCriteriaBuilder();

	@Override
	public List<FringeDto> getTimecardFringeList(Long timecardHeaderId, Integer isShowFringesByDay, Integer isShowEmployeeFringes) {
		logger.info("FringeDaoImpl -> getTimecardFringeList");
		List<FringeDto> fringeList = new ArrayList<FringeDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("isShowEmployeeFringes", isShowEmployeeFringes);
		if (isShowFringesByDay.equals(1)) {
			fringeList = sessionTemplate.selectList("fringeSqlMap.getTimecardFringeList", params);
		} else {
			fringeList = sessionTemplate.selectList("fringeSqlMap.getTimecardFringeSummedList", params);
		}
		return fringeList;
	}
	
	@Override
	public Fringe saveOrUpdateFringes(Fringe fringe) {
		logger.info("FringeDaoImpl -> saveOrUpdateFringes");
		return entityManager.merge(fringe);
	}

	@Override
	public BigDecimal fetchCurrentPaycardGrossFringeForTimecardHeader(long timecardHeaderId) {
		logger.info("FringeDaoImpl -> fetchCurrentPaycardGrossFringeForTimecardHeader");
		BigDecimal result = null;
		result = (BigDecimal) sessionTemplate.selectOne("fringeSqlMap.fetchCurrentPaycardGrossFringeForTimecardHeader", timecardHeaderId);
		return result;
	}

	@Override
	public boolean deleteTimecardGrossFringeByPrimaryHeaderKey(long timecardHeaderId) {
		logger.info("FringeDaoImpl -> deleteTimecardGrossByPrimaryHeaderKey");
		boolean result = true;
		sessionTemplate.update("fringeSqlMap.deleteTimecardGrossFringeByPrimaryHeaderKey", timecardHeaderId);
		return result;
	}

	@Override
	public boolean deleteFringeByPrimaryHeaderKey(long timecardHeaderId) {
		logger.info("FringeDaoImpl -> deleteFringeByPrimaryHeaderKey");
		boolean result = true;
		sessionTemplate.update("fringeSqlMap.deleteFringeByPrimaryHeaderKey", timecardHeaderId);
		return result;
	}

	@Override
	public boolean deleteEmployerFringeByPrimaryHeaderKey(long timecardHeaderId) {
		logger.info("FringeDaoImpl -> deleteEmployerFringeByPrimaryHeaderKey");
		boolean result = true;
		sessionTemplate.update("fringeSqlMap.deleteEmployerFringeByPrimaryHeaderKey", timecardHeaderId);
		return result;
	}

	@Override
	public boolean getContractCalculateFringes(long timecardHeaderId) {
		logger.info("FringeDaoImpl -> getContractCalculateFringes");
		boolean result = true;
		Integer contractCalculateFringes = 0;
		contractCalculateFringes = sessionTemplate.selectOne("fringeSqlMap.getContractCalculateFringes", timecardHeaderId);
		if(contractCalculateFringes==null){
			contractCalculateFringes= 0;
		}
		if(CommonUtil.nullCheck(contractCalculateFringes) != 1){
			result = false;
		}
		return result;
	}
	
	@Override
	public List<FringeRuleDetailDto> getFringeRuleDetailList(Long timecardHeaderId, Integer pass, Integer calculateAccruals) {
		logger.info("FringeDaoImpl -> getFringeRuleDetailList");
		List<FringeRuleDetailDto> fringeRuleDetailsList = new ArrayList<FringeRuleDetailDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("pass", pass);
		params.put("calculateAccruals", calculateAccruals);
		fringeRuleDetailsList = sessionTemplate.selectList("fringeSqlMap.getFringeRuleDetailList", params);
		return fringeRuleDetailsList;
	}
	
	@Override
	public boolean updateTimecardHeaderNoPensionFlag(long timecardHeaderId, Integer noPension) {
		logger.info("FringeDaoImpl -> updateTimecardHeaderNoPensionFlag");
		boolean result = true;
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("noPension", noPension);
		sessionTemplate.update("fringeSqlMap.updateTimecardHeaderNoPensionFlag", params);
		return result;
	}
	
	@Override
	public boolean updateTimecardHeaderTotalGross(long timecardHeaderId, Integer timecardHeaderUpdateCount, BigDecimal fringeDifference) {
		logger.info("FringeDaoImpl -> updateTimecardHeaderTotalGross");
		boolean result = true;
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("timecardHeaderUpdateCount", timecardHeaderUpdateCount);
		params.put("fringeTotal", fringeDifference);
		sessionTemplate.update("fringeSqlMap.updateTimecardHeaderTotalGross", params);
		return result;
	}
	
	@Override
	public boolean setTimecardHeaderErrorFlag(long timecardHeaderId) {
		logger.info("FringeDaoImpl -> setTimecardHeaderErrorFlag");
		boolean result = true;
		sessionTemplate.update("fringeSqlMap.setTimecardHeaderErrorFlag", timecardHeaderId);
		return result;
	}
	
	@Override
	public boolean clearTimecardHeaderErrorFlag(long timecardHeaderId) {
		logger.info("FringeDaoImpl -> clearTimecardHeaderErrorFlag");
		boolean result = true;
		sessionTemplate.update("fringeSqlMap.clearTimecardHeaderErrorFlag", timecardHeaderId);
		return result;
	}
	
	@Override
	public BigDecimal getActualWorkedHours(long timecardHeaderId, long timecardDayId) {
		logger.info("FringeDaoImpl -> getActualWorkedHours");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("timecardDayId", timecardDayId);
		return sessionTemplate.selectOne("fringeSqlMap.getActualWorkedHours", params);
	}

	@Override
	public List<TimecardFringeDto> getTimecardFringeDayTotalsList(TimecardFringeDto timecardFringeDto) {
		logger.info("FringeDaoImpl -> getTimecardFringeDayTotalsList");
		List<TimecardFringeDto> timecardFringeList = null;
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("employeeId", timecardFringeDto.getEmployeeId());
		params.put("contractId", timecardFringeDto.getContractId());
		params.put("workStartDate", timecardFringeDto.getWorkStartDate());
		timecardFringeList = sessionTemplate.selectList("fringeSqlMap.getTimecardFringeDayTotalsList", params);
		return timecardFringeList;
		
	}
	
	public TimecardFringe updateTimecardFringeData(TimecardFringe fringe) {
		//TimecardFringeDto timecardFringeDto = new TimecardFringeDto();
		fringe = entityManager.merge(fringe);
		entityManager.flush();
		return fringe;
	}
	
	public TimecardHeaderDto fetchTimecardHeaderDataById(long timecardHeaderId) {
		return sessionTemplate.selectOne("fringeSqlMap.fetchTimecardHeaderDataById", timecardHeaderId);
	}
	
	public OneDayPayAssignmentDto fetchOneDayPayAssignmentData(OneDayPayAssignmentDto oneDayPayAssignmentDto) {
		logger.info("FringeDaoImpl -> fetchOneDayPayAssignmentData");
		OneDayPayAssignmentDto result;
		try {
		oneDayPayAssignmentDto.setDayNumber(oneDayPayAssignmentDto.getDayNumber() == null ? 0 : oneDayPayAssignmentDto.getDayNumber());
		oneDayPayAssignmentDto.setMultiplier(oneDayPayAssignmentDto.getMultiplier());
		result = sessionTemplate.selectOne("fringeSqlMap.getBatchOneDayPayAssignmentList", oneDayPayAssignmentDto);
		
		if (result == null) {
			result = sessionTemplate.selectOne("fringeSqlMap.getOneDayPayAssignmentList", oneDayPayAssignmentDto);
		}
		if (result != null) {
			oneDayPayAssignmentDto.setTk1Value(result.getTk1Value());
			oneDayPayAssignmentDto.setTk2Value(result.getTk2Value());
			oneDayPayAssignmentDto.setTk3Value(result.getTk3Value());
			oneDayPayAssignmentDto.setTk4Value(result.getTk4Value());
			oneDayPayAssignmentDto.setTk5Value(result.getTk5Value());
			oneDayPayAssignmentDto.setTk6Value(result.getTk6Value());
			oneDayPayAssignmentDto.setTk7Value(result.getTk7Value());
			oneDayPayAssignmentDto.setTk8Value(result.getTk8Value());
			oneDayPayAssignmentDto.setTk9Value(result.getTk9Value());
			oneDayPayAssignmentDto.setTk10Value(result.getTk10Value());
		}
		}catch(Exception e) {
	logger.error("FringeDaoImpl -> fetchOneDayPayAssignmentData -> Trackingkeys not found");
		}
		return oneDayPayAssignmentDto;
	}
	
	public Integer insertPayCardGrossForEmployeeFringe(TimecardFringeDto fringeRuleDetailDto) {
		Integer result = 0;
		logger.info("FringeDaoImpl -> insertPayCardGrossForEmployeeFringe");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", fringeRuleDetailDto.getBatchId());
		params.put("timecardHeaderId", fringeRuleDetailDto.getTimecardHeaderId());
		params.put("updateUser", fringeRuleDetailDto.getUpdateUser());
		result = sessionTemplate.update("fringeSqlMap.insertPayCardGrossForEmployeeFringe", params);	
		return result;
	}
	
	public Integer refreshTimecardHeader(TimecardHeaderDto timecardHeaderDto) {
		Integer result = 0;
		logger.info("FringeDaoImpl -> refreshTimecardHeader");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("previousTypecardTypeId", timecardHeaderDto.getPrevTypeCardTypeId());
		params.put("timecardHeaderId", timecardHeaderDto.getTimecardHeaderId());
		params.put("startOfWeek", timecardHeaderDto.getStartOfWeek());
		result = sessionTemplate.update("fringeSqlMap.refreshTimecardHeader", params);	
		return result;
	}
	
	public Integer saveIdleDayFringes(long timecardHeaderId, Integer userId) {
		Integer result = 0;
		logger.info("FringeDaoImpl -> saveIdleDayFringes");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("userId", userId);
		result = sessionTemplate.update("fringeSqlMap.saveIdleDayFringes", params);	
		return result;
	}
	
	@Override
	public Integer checkTimecardIsErrored(Long timecardHeaderId) {
		logger.info("FringeDaoImpl -> checkTimecardIsErrored");
		return sessionTemplate.selectOne("fringeSqlMap.checkTimecardIsErrored", timecardHeaderId);
	}
	
	public TimecardFringeDayDataDto getFringeDayData(long timecardHeaderId, String workDate, Integer clientId, Integer fringeLineId) {
		logger.info("FringeDaoImpl -> getFringeDayData");
		TimecardFringeDayDataDto result= new TimecardFringeDayDataDto();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("timecardHeaderId",timecardHeaderId);
		params.put("workDate", workDate);
		params.put("clientId", clientId);
		params.put("fringeLineId", fringeLineId);
		result = sessionTemplate.selectOne("fringeSqlMap.getFringeDayData", params);
		return result;		
	}
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	@Override
	public Integer calculateFringesFor401k(Integer eorEmployeeId, Long timecardHeaderId) {
		Integer result = 0;
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("timecardHeaderId", timecardHeaderId);
		result = sessionTemplate.selectOne("fringeSqlMap.calculateFringesFor401k", params);
		return result;
	}

	@Override
	public Integer checkFringeableForPayType(String payTypeCode) {
		Integer result = 0;
		result = sessionTemplate.selectOne("fringeSqlMap.checkFringeableForPayType", payTypeCode);
		return result;
	}

	@Override
	public Map<String,Object> getFringeDetailId(Integer fringeLineId, String workStartDate){
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("fringeLineId", fringeLineId);
		params.put("workStartDate", workStartDate);
		Map<String,Object> result = sessionTemplate.selectOne("fringeSqlMap.getFringeDetailId", params);
		return result;
	}

	@Override
	public Map<String, Integer> getPartialShiftsByTimecard(Integer timecardHeaderId,Integer fringeLineDetailId){
		Map<String, Integer> result = new HashMap<String, Integer>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("fringeLineDetailId", fringeLineDetailId);
		params.put("timecardHeaderId", timecardHeaderId);
		result = sessionTemplate.selectOne("fringeSqlMap.getPartialShiftsByTimecard", params);
		return result;
	}

	@Override
	public Integer getNoOfWelfareDaysByPartialShifts(Integer fringeLineDetailId, BigDecimal noOfPartialShifts){
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("fringeLineDetailId", fringeLineDetailId);
		params.put("noOfPartialShifts", noOfPartialShifts);
		Integer result = sessionTemplate.selectOne("fringeSqlMap.getNoOfWelfareDaysByPartialShifts", params);
		return result;
	}
}
