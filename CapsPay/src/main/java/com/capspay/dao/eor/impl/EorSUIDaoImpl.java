package com.capspay.dao.eor.impl;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.eor.EorSUIDao;
import com.capspay.model.eor.EorSUI;

/**
 * DB layer for aa_eor_sui(EorSUI) table
 * 
 * @author svangara
 */
@Repository
public class EorSUIDaoImpl implements EorSUIDao {

	private static final Logger logger = LoggerFactory.getLogger(EorSUIDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	@SuppressWarnings("unchecked")
	public List<EorSUI> getEorSUIList(final Integer eorId, final Integer year) {
		logger.info("EorSUIDaoImpl -> getEorSUIList");
		List<EorSUI> eorSuiList = new ArrayList<EorSUI>();
		Query query = entityManager.createNamedQuery(EorSUI.GET_EOR_SUI_LIST_BY_EOR);
		query.setParameter("eorId", eorId);
		query.setParameter("year", year);
		eorSuiList = query.getResultList();
		return eorSuiList;
	}

	/**
	 * saving or update EorSUI data to database .
	 */
	@Override
	public EorSUI saveOrUpdateEorSUI(EorSUI eorSUI) {
		logger.info("EorSUIDaoImpl -> saveOrUpdateEorSUI");
		eorSUI = entityManager.merge(eorSUI);
		return eorSUI;
	}

	/**
	 * to get the all Year combo list from EorSUI
	 * @author svangara
	 */
	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getYearComboList(final Integer eorId,final String filterParam) {
		logger.info("EorSUIDaoImpl -> getYearEorSUIComboList");
		ArrayList<Object[]> eorSuiComboList = new ArrayList<Object[]>();
		Query query = entityManager.createNamedQuery(EorSUI.GET_Eor_SUI_YEAR_COMBO_LIST_BY_EOR);
		query.setParameter("eorId", eorId);
		List<Object[]> yearList = query.getResultList();
		Iterator<Object[]> it = yearList.iterator();
		while (it.hasNext()) {
			Object[] yearObj = (Object[]) it.next();
			eorSuiComboList.add(yearObj);
		}
		return eorSuiComboList;
	}
	
	@Override
	public Integer getExistingEorSuiId(Integer eorId, Integer year, String state, String effectiveDate) {
		logger.info("EorSUIDaoImpl -> getExistingEorSuiId");
		
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("year", year);
		params.put("state", state);
		params.put("effectiveDate", effectiveDate);
		
		return sessionTemplate.selectOne("eorSuiSqlMap.getExistingEorSuiId", params);
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
