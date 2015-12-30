package com.capspay.dao.setup.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.BenefitGroupDao;
import com.capspay.dto.setup.BenefitGroupDto;
import com.capspay.model.setup.BenefitGroup;

/**
 * 
 * @author pdevi
 * 
 */

@Repository
public class BenefitGroupDaoImpl implements BenefitGroupDao {
	
	private static final Logger logger = LoggerFactory.getLogger(BenefitGroupDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Override
	public List<BenefitGroupDto> getBenefitGroupList() {
		logger.info("BenefitGroupDaoImpl -> getBenefitGroupList");
		return sessionTemplate.selectList("benefitGroupSqlMap.getBenefitGroupList");
	}

	@Override
	public BenefitGroup saveOrUpdateBenefitGroup(BenefitGroup benefitGroup) {
		logger.info("BenefitGroupDaoImpl -> saveOrUpdateBenefitGroup");
		benefitGroup = entityManager.merge(benefitGroup);
		return benefitGroup;
	}

	@Override
	@SuppressWarnings("unchecked")
	public List<BenefitGroup> getBenefitGroupComboList(String filterParam) {
		logger.info("BenefitGroupDaoImpl -> getBenefitGroupComboList");
		return (List<BenefitGroup>) entityManager.createNamedQuery(BenefitGroup.GET_BENEFIT_GROUP_COMBO_LIST).getResultList();
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
