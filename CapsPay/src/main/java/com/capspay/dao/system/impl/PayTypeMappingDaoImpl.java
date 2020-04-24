package com.capspay.dao.system.impl;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.system.PayTypeMappingDao;
import com.capspay.dto.system.PayTypeMappingDto;
import com.capspay.model.system.PayTypeMapping;

@Repository
public class PayTypeMappingDaoImpl implements PayTypeMappingDao {

	private static final Logger logger = LoggerFactory.getLogger(PayTypeMappingDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<PayTypeMappingDto> getPayTypeMappingList() {
		logger.info("PayTypeMappingDaoImpl -> getPayTypeMappingList");
		List<PayTypeMappingDto> payTypeMappingList = new ArrayList<PayTypeMappingDto>();
		payTypeMappingList = sessionTemplate.selectList("payTypeMappingSqlMap.getPayTypeMappingList");
		return payTypeMappingList;
	}

	@Override
	public PayTypeMapping saveOrUpdatePayTypeMapping(PayTypeMapping payTypeMapping) {
		logger.info("PayTypeMappingDaoImpl -> save PayTypeMapping");
		payTypeMapping = entityManager.merge(payTypeMapping);
		return payTypeMapping;
	}
	
	@Override
	public PayTypeMappingDto getPayTypeMappingByPaycode(Map<String, Object> params) {
		logger.info("PayTypeMappingDaoImpl -> getPayTypeMappingByPaycode");
		PayTypeMappingDto payTypeMapping = sessionTemplate.selectOne("payTypeMappingSqlMap.getPayTypeMappingByPaycode", params);
		return payTypeMapping;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
