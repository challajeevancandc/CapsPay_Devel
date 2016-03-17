package com.capspay.dao.timecard.impl;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.criteria.CriteriaBuilder;
import javax.persistence.criteria.CriteriaUpdate;
import javax.persistence.criteria.Expression;
import javax.persistence.criteria.Join;
import javax.persistence.criteria.Path;
import javax.persistence.criteria.Predicate;
import javax.persistence.criteria.Root;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.timecard.FringeDao;
import com.capspay.dto.timecard.FringeDto;
import com.capspay.model.rules.FringeRuleLine;
import com.capspay.model.timecard.Fringe;
import com.capspay.model.timecard.TimecardGross;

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
	public BigDecimal fetchCurrentPaycardGrossFringeForTimecardHeader(long timecardHeaderId) {
		logger.info("FringeDaoImpl -> fetchCurrentPaycardGrossFringeForTimecardHeader");
		BigDecimal result = null;
		try {
			result = (BigDecimal) sessionTemplate.selectOne("fringeSqlMap.fetchCurrentPaycardGrossFringeForTimecardHeader", timecardHeaderId);
		} catch (Exception e) {
			logger.info(e.getLocalizedMessage());
			e.printStackTrace();
		}
		return result;
	}

	@Override
	public boolean deleteTimecardGrossFringeByPrimaryHeaderKey(long timecardHeaderId) throws Exception {
		logger.info("FringeDaoImpl -> deleteTimecardGrossByPrimaryHeaderKey");
		boolean result = true;
		try {
			/*CriteriaUpdate<TimecardGross> timecardGrossUpdate = criteriaBuilder.createCriteriaUpdate(TimecardGross.class);
			Root<TimecardGross> timecardGrossEntity = timecardGrossUpdate.from(TimecardGross.class);
			timecardGrossUpdate.set("deleted", 1);
			Path<Object> timecardHeaderIdPath = timecardGrossEntity.get("timecardHeaderId");
			Predicate timecardHeaderIdExpression = criteriaBuilder.equal(timecardHeaderIdPath, timecardHeaderId);
			Path<String> payTypeCodePath = timecardGrossEntity.get("payTypeCode");
			Expression<String> payTypeCodeSubString = criteriaBuilder.substring(payTypeCodePath, 1, 3);
			Predicate payTypeCodeExpression = criteriaBuilder.equal(payTypeCodeSubString, "FR-");
			timecardGrossUpdate.where(criteriaBuilder.and(timecardHeaderIdExpression, payTypeCodeExpression));
			entityManager.createQuery(timecardGrossUpdate).executeUpdate();*/

		} catch (Exception e) {
			result = false;
			logger.info(e.getLocalizedMessage());
			e.printStackTrace();
			throw e;
		}

		return result;
	}

	@Override
	public boolean deleteFringeByPrimaryHeaderKey(long timecardHeaderId) throws Exception {
		logger.info("FringeDaoImpl -> deleteFringeByPrimaryHeaderKey");
		boolean result = true;
		try {
			/*CriteriaUpdate<Fringe> fringeUpdate = criteriaBuilder.createCriteriaUpdate(Fringe.class);
			Root<Fringe> fringeEntity = fringeUpdate.from(Fringe.class);
			fringeUpdate.set("isDeleted", true);
			Path<Long> timecardHeaderIdPath = fringeEntity.get("timecardHeaderId");
			Predicate timecardHeaderIdExpression = criteriaBuilder.equal(timecardHeaderIdPath, timecardHeaderId);
			fringeUpdate.where(timecardHeaderIdExpression);
			entityManager.createQuery(fringeUpdate).executeUpdate();*/
		} catch (Exception e) {
			result = false;
			logger.info(e.getLocalizedMessage());
			e.printStackTrace();
			throw e;
		}

		return result;
	}

	@Override
	public boolean deleteEmployerFringeByPrimaryHeaderKey(long timecardHeaderId) throws Exception {
		logger.info("FringeDaoImpl -> deleteEmployerFringeByPrimaryHeaderKey");
		boolean result = true;
		try {
			/*CriteriaUpdate<Fringe> employerFringeUpdate = criteriaBuilder.createCriteriaUpdate(Fringe.class);
			Root<Fringe> fringeEntity = employerFringeUpdate.from(Fringe.class);
			Join<Fringe, FringeRuleLine> fringeLineJoin = fringeEntity.join("fringeLine");
			employerFringeUpdate.set("isDeleted", true);
			Path<Long> timecardHeaderIdPath = fringeEntity.get("timecardHeaderId");
			Predicate timecardHeaderIdExpression = criteriaBuilder.equal(timecardHeaderIdPath, timecardHeaderId);
			Path<Integer> isPayToEmployeePath = fringeLineJoin.get("payToEmployee");
			Path<Integer> fringeLineDeletedPath = fringeLineJoin.get("deleted");
			Predicate employerFringeLineExpression = criteriaBuilder.equal(isPayToEmployeePath, 0);
			Predicate fringeLineDeletedExpression = criteriaBuilder.equal(fringeLineDeletedPath, 0);
			Predicate fringeLineExpression = criteriaBuilder.and(employerFringeLineExpression, fringeLineDeletedExpression);
			employerFringeUpdate.where(criteriaBuilder.and(timecardHeaderIdExpression, fringeLineExpression));
			entityManager.createQuery(employerFringeUpdate).executeUpdate();*/
		} catch (Exception e) {
			result = false;
			logger.info(e.getLocalizedMessage());
			e.printStackTrace();
			throw e;
		}
		return result;
	}

	@Override
	public boolean getContractCalculateFringes(long timecardHeaderId) {
		boolean result = true;
		result = (Boolean) sessionTemplate.selectOne("fringeSqlMap.getContractCalculateFringes", timecardHeaderId);
		return result;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
