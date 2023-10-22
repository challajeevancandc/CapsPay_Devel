package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.StateMinCallDao;
import com.capspay.dto.setup.StateMinCallDto;
import com.capspay.model.setup.StateMinCall;

@Repository
public class StateMinCallDaoImpl implements StateMinCallDao {

	private static final Logger logger = LoggerFactory.getLogger(StateMinCallDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<StateMinCallDto> getStateMinCallList(Integer unionLocalId) {
		logger.info("StateMinCallDaoImpl -> getStateMinCallList");
		List<StateMinCallDto> stateMinCallList = new ArrayList<StateMinCallDto>();
		stateMinCallList = sessionTemplate.selectList("stateMinCallsSqlMap.getStateMinCallsList", unionLocalId);
		return stateMinCallList;
	}
	
	@Override
	public Integer checkStateMinCallExistsOrNot(final Integer unionLocalId, final String stateCode, final Integer locationId, final String effectiveDate) {
		logger.info("StateMinCallDaoImpl -> checkStateMinCallExistsOrNot");
		Query query = entityManager
				.createNativeQuery("SELECT COUNT(*) AS count FROM capspay.Hg_State_Min_Call  WHERE is_deleted = 0 "
						+ " AND union_local_id = :unionLocalId"
						+ " AND state_code = :stateCode "
						+ (locationId != null ? "AND Location_Id = :locationId " : "")
						+ " AND effective_Date = :effectiveDate"
						+ " AND is_active =1 ");
		query.setParameter("unionLocalId", unionLocalId);
		query.setParameter("stateCode", stateCode);
		if (locationId != null) {
		query.setParameter("locationId", locationId);
		}
		query.setParameter("effectiveDate", effectiveDate);
		
		Integer count = (Integer) query.getSingleResult();
		return count;
	}

	@Override
	public StateMinCall saveOrUpdateStateMinCall(StateMinCall stateMinCall) {
		logger.info("StateMinCallDaoImpl -> save StateMinCall");
		stateMinCall = entityManager.merge(stateMinCall);
		return stateMinCall;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
