package com.capspay.dao.rules.impl;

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

import com.capspay.dao.rules.NightPremiumDao;
import com.capspay.dto.rules.NightPremiumDto;
import com.capspay.model.rules.NightPremium;

/**
 * DB layer for hg_night_premium(NightPremium) table
 * 
 * @author svangara
 * 
 */
@Repository
public class NightPremiumDaoImpl implements NightPremiumDao {
	
	private static final Logger logger = LoggerFactory.getLogger(NightPremiumDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	/**
	 * Get Night Premium list
	 */
	@Override
	public List<NightPremiumDto> getNightPremiumList() {
		logger.info("NightPremiumDaoImpl -> getNightPremiumList");
		return sessionTemplate.selectList("getNightPremiumList");
	}

	/**
	 * saving or update Night Premium data to database .
	 */
	@Override
	public NightPremium saveOrUpdateNightPremium(NightPremium nightPremium) {
		nightPremium = entityManager.merge(nightPremium);
		return nightPremium;
	}

	/**
	 * Get NightPremium list for combo
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<NightPremium> getNightPremiumComboList() {
		List<NightPremium> nightPremiumComboList = new ArrayList<NightPremium>();
		logger.info("NightPremiumDaoImpl -> getNightPremiumComboList");
		Query resultQuery = entityManager.createNamedQuery(NightPremium.GET_NIGHT_PREMIUM_COMBO_LIST);
		nightPremiumComboList =  resultQuery.getResultList();
		return nightPremiumComboList;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
