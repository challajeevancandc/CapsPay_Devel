package com.capspay.dao.timecard.impl;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.timecard.FringeDao;
import com.capspay.dto.timecard.FringeDto;
import com.capspay.dto.timecard.FringeRuleDetailDto;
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
		result = (Boolean) sessionTemplate.selectOne("fringeSqlMap.getContractCalculateFringes", timecardHeaderId);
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
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
