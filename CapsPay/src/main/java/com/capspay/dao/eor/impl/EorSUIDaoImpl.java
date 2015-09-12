package com.capspay.dao.eor.impl;

import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.eor.EorSUIDao;
import com.capspay.model.eor.EorSUI;

/**
 * DB layer for aa_eor_sui(EorSUI) table
 * 
 * @author svangara
 * 
 */
@Repository
public class EorSUIDaoImpl implements EorSUIDao {
	
	private static final Logger logger = LoggerFactory.getLogger(EorSUIDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<EorSUI> getEorSUIList(final Long eorId, final Integer year) {
		logger.info("EorSUIDaoImpl -> getEorSUIList");
		List<EorSUI> eorSuiList = new ArrayList<EorSUI>();
		try {
			Query query = entityManager.createNamedQuery(EorSUI.GET_EOR_SUI_LIST_BY_EOR);
			query.setParameter("eorId", eorId);
			query.setParameter("year", year);
			eorSuiList = query.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return  eorSuiList;
	}

	/**
	 * saving or update EorSUI data to database .
	 */
	@Override
	public EorSUI saveOrUpdateEorSUI(EorSUI eorSUI) {/*
		Serializable ideorSui = null;
		Session session = this.sessionFactory.getCurrentSession();
		logger.info("EorSUIDaoImpl -> saveOrUpdateEorSUI");
		try {
			// To update/delete EorSUI if ideorSui is already exist
			if (eorSUI.getId() != null) {
				logger.info("EorSUIDaoImpl -> Update EorSUI");
				session.update(eorSUI);
				ideorSui = eorSUI.getId();
			} else { // save EorSUI in case of new or copy
				logger.info("EorSUIDaoImpl -> save EorSUI");
				Date today = new Date();
				eorSUI.setCreateDatetime(today);
				ideorSui = session.save(eorSUI);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		Object obj = session.get(EorSUI.class, ideorSui);
		EorSUI eorSUIObj = (EorSUI) obj;
		return eorSUIObj;
	*/
		return null;
	}

	/**
	 * to get the all Year combo list from EorSUI
	 * 
	 * @author svangara
	 */

	
	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getYearComboList(final Long eorId, final String filterParam) {
		
		logger.info("EorSUIDaoImpl -> getYearEorSUIComboList");
		ArrayList<Object[]> eorSuiComboList = new ArrayList<Object[]>();
		try {
			Query query = entityManager.createNamedQuery(EorSUI.GET_Eor_SUI_YEAR_COMBO_LIST_BY_EOR);
			query.setParameter("eorId", eorId);
			List<Object[]> yearList =  query.getResultList();
			Iterator<Object[]> it = yearList.iterator();
			while (it.hasNext()) {
				Object[] yearObj =  (Object[])it.next();
				eorSuiComboList.add(yearObj);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return eorSuiComboList;
		
		
		
		/*List<Integer> eorSuiComboList = new ArrayList<Integer>();
		logger.info("EorSUIDaoImpl -> getYearEorSUIComboList");
		try {
			Query query = entityManager.createNativeQuery("SELECT DISTINCT year FROM aa_eor_sui e WHERE e.deleted = 0 AND e.ideor = :eorId ORDER BY e.year");
			query.setParameter("eorId", eorId);
			return (List<Integer>) query.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return eorSuiComboList;*/
		
	}

}
