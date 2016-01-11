package com.capspay.dao.eor.impl;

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

import com.capspay.dao.eor.ConsolidateDao;
import com.capspay.dto.eor.ConsolidateDto;

@Repository
public class ConsolidateDaoImpl implements ConsolidateDao {
	private static final Logger logger = LoggerFactory.getLogger(ConsolidateDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<ConsolidateDto> getConsolidateList(final Integer eorId, final Integer clientId, final Integer officeId, final Integer projectId, final Integer clientParentId, final Integer billingPoolId, final Integer userId, String batchDueDateFrom, String batchDueDateTo, Integer pageOffset, Integer pageLimit) {
		logger.info("ConsolidateDaoImpl -> getConsolidateList");
		List<ConsolidateDto> consolidateDtoList = new ArrayList<ConsolidateDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("clientId", clientId);
		params.put("officeId", officeId);
		params.put("projectId", projectId);
		params.put("clientParentId", clientParentId);
		params.put("billingPoolId", billingPoolId);
		params.put("userId", userId);
		params.put("batchDueDateFrom", batchDueDateFrom);
		params.put("batchDueDateTo", batchDueDateTo);
		params.put("pageOffset", pageOffset);
		params.put("pageLimit", pageLimit);
		consolidateDtoList = sessionTemplate.selectList("consolidateSqlMap.getConsolidateList", params);
		return consolidateDtoList;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
