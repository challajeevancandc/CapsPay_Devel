package com.capspay.dao.setup.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.BenefitGroupDao;
import com.capspay.model.setup.BenefitGroup;

/**
 * DB layer for cc_benefit_group(BenefitGroup) table
 * 
 * @author pdevi
 * 
 */
@Repository
public class BenefitGroupDaoImpl implements BenefitGroupDao {
	private static final Logger logger = LoggerFactory.getLogger(BenefitGroupDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<BenefitGroup> getBenefitGroupList() {
		logger.info("BenefitGroupDaoImpl -> getBenefitGroupList");
		return (List<BenefitGroup>) entityManager.createNamedQuery(BenefitGroup.GET_BENEFIT_GROUP_LIST).getResultList();
	}

	/**
	 * saving or update BenefitGroup data to database .
	 */
	@Override
	public BenefitGroup saveOrUpdateBenefitGroup(BenefitGroup benefitGroup) {
		logger.info("BenefitGroupDaoImpl -> saveOrUpdateBenefitGroup");
		benefitGroup = entityManager.merge(benefitGroup);
		return benefitGroup;
	}

	/**
	 * to get the all BenefitGroup combo list
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<BenefitGroup> getBenefitGroupComboList(String filterParam) {
		logger.info("BenefitGroupDaoImpl -> getBenefitGroupComboList");
		try {

			return (List<BenefitGroup>) entityManager.createNamedQuery(BenefitGroup.GET_BENEFIT_GROUP_COMBO_LIST).getResultList();

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
