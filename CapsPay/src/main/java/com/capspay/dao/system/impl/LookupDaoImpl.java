package com.capspay.dao.system.impl;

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

import com.capspay.dao.system.LookupDao;
import com.capspay.dto.combo.LookupComboDto;
import com.capspay.dto.system.LookupDto;
import com.capspay.dto.system.PayTypeMappingDto;
import com.capspay.model.system.Lookup;

/**
 * DB layer for the su_lookup table
 * 
 * @author svangara
 * 
 */
@Repository
public class LookupDaoImpl implements LookupDao {
	private static final Logger logger = LoggerFactory.getLogger(LookupDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Override
	@SuppressWarnings("unchecked")
	public List<LookupDto> getAllLookupDetails() {
		logger.info("LookupDaoImpl -> getAllLookupDetails");
		List<LookupDto> lookupList = new ArrayList<LookupDto>();
		lookupList = sessionTemplate.selectList("lookupSqlMap.getLookupList");
		return lookupList;
	}

	/**
	 * saving or update lookup data to database .
	 */
	@Override
	public Lookup addLookupForm(Lookup lookup) {
		logger.info("LookupDaoImpl -> addLookupForm");
		lookup = entityManager.merge(lookup);
		return lookup;
	}

	/**
	 * This is common code to get the list of values of lookup table for combo
	 * field based upon some filter criteria
	 * 
	 * @author svangara
	 */

	@Override
	public List<LookupComboDto> getLookupComboList(String lookupName) {
		logger.info("LookupDaoImpl -> getLookupComboList");
		List<LookupComboDto> lookupComboList = new ArrayList<LookupComboDto>();
		try {
			lookupComboList = sessionTemplate.selectList("lookUpTableComboSqlMap.getLookUpTableComboList", lookupName);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return lookupComboList;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
