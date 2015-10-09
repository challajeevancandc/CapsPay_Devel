package com.capspay.dao.system.impl;

import java.util.ArrayList;
import java.util.List;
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
	@SuppressWarnings("unchecked")
	public List<PayTypeMappingDto> getPayTypeMappingList() {
		List<PayTypeMappingDto> payTypeMappingList = new ArrayList<PayTypeMappingDto>();
		logger.info("PayTypeMappingDaoImpl -> getPayTypeMappingList");

		try {
			payTypeMappingList = sessionTemplate.selectList("payTypeMappingSqlMap.getPayTypeMappingList");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return payTypeMappingList;
	}

	/**
	 * saving or update PayType Mapping data to database .
	 */
	@Override
	public PayTypeMapping saveOrUpdatePayTypeMapping(PayTypeMapping payTypeMapping) {
		logger.info("PayTypeMappingDaoImpl -> save PayTypeMapping");
		payTypeMapping = entityManager.merge(payTypeMapping);
		return payTypeMapping;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
