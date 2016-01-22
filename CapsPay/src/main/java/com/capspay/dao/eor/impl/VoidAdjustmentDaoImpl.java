package com.capspay.dao.eor.impl;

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

import com.capspay.dao.eor.VoidAdjustmentDao;
import com.capspay.dto.eor.VoidAdjustmentDto;

@Repository
public class VoidAdjustmentDaoImpl implements VoidAdjustmentDao {
	
	private static final Logger logger = LoggerFactory.getLogger(VoidAdjustmentDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<VoidAdjustmentDto> getVoidAdjustmentList(String ssn ,Integer eorEmployeeId ,Integer clientId ,Integer projectId ,Integer officeId ,Integer bankId ,Long invoiceGroupIdFrom ,Long invoiceGroupIdTo ,Long batchIdFrom ,Long batchIdTo ,Integer checkNumberFrom ,Integer checkNumberTo ,String payDateFrom ,String payDateTo ,Integer isReIssuechecks) {
		logger.info("VoidAdjustmentDaoImpl -> getVoidAdjustmentList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("ssn", ssn);
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("clientId", clientId);
		params.put("projectId", projectId);
		params.put("officeId", officeId);
		params.put("invoiceGroupIdFrom", invoiceGroupIdFrom);
		params.put("invoiceGroupIdTo", invoiceGroupIdTo);
		params.put("batchIdFrom", batchIdFrom);
		params.put("batchIdTo", batchIdTo);
		params.put("checkNumberFrom", checkNumberFrom);
		params.put("checkNumberTo", checkNumberTo);
		params.put("payDateFrom", payDateFrom);
		params.put("payDateTo", payDateTo);
		params.put("isReIssuechecks", isReIssuechecks);
		return sessionTemplate.selectList("voidAdjustmentSqlMap.getVoidAdjustmentList", params);
	}


	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}


	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
