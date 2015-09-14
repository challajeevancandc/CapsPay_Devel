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

import com.capspay.dao.eor.BillingSuiDao;
import com.capspay.model.eor.BillingSui;

/**
 * DB layer for cl_client_sui(BillingSui) table
 * 
 * @author bpatil
 * 
 */
@Repository
public class BillingSuiDaoImpl implements BillingSuiDao {
	private static final Logger logger = LoggerFactory.getLogger(BillingSuiDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Override
	@SuppressWarnings("unchecked")
	public List<BillingSui> getBillingSuiList(Long eorId, Integer year) {

		logger.info("BillingSuiDaoImpl -> getBillingSuiList");
		List<BillingSui> billingSuiList = new ArrayList<BillingSui>();
		try {
			Query query = entityManager.createNamedQuery(BillingSui.GET_BILLING_SUI_LIST_BY_YEAR);
			query.setParameter("eorId", eorId);
			query.setParameter("year", year);
			billingSuiList = query.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return  billingSuiList;
	
		
		
		/*
		logger.info("BillingSuiDaoImpl -> getBillingSuiList");
		List<BillingSui> billingSuiList = new ArrayList<BillingSui>();
			Query query =  entityManager.createNativeQuery("SELECT b.* FROM cl_client_sui b WHERE b.deleted = 0 AND b.year = :year AND b.ideor = :eorId ORDER BY b.state,b.year");
			query.setParameter("eorId", eorId);
			query.setParameter("year", year);
			billingSuiList = (List<BillingSui>) query.getResultList();
			return billingSuiList;
	*/}

	/**
	 * saving or update BillingSui data to database .
	 */
	@Override
	public BillingSui saveOrUpdateBillingSui(BillingSui billingSui) {
		logger.info("BillingSuiDaoImpl -> saveOrUpdateBillingSui");
		billingSui = entityManager.merge(billingSui);
		return billingSui;
	}

	/**
	 * to get the all Year combo list from BillingSui
	 * 
	 * @author apuppala
	 */
	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getYearBillingSuiComboList(final Long eorId, final String filterParam) {
		
		logger.info("BillingSuiDaoImpl -> getYearBillingSuiComboList");
		ArrayList<Object[]> billingSuiComboList = new ArrayList<Object[]>();
		try {
			Query query = entityManager.createNamedQuery(BillingSui.GET_Billing_SUI_YEAR_COMBO_LIST_BY_EOR);
			query.setParameter("eorId", eorId);
			List<Object[]> yearList =  query.getResultList();
			Iterator<Object[]> it = yearList.iterator();
			while (it.hasNext()) {
				Object[] yearObj =  (Object[])it.next();
				billingSuiComboList.add(yearObj);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return billingSuiComboList;
	}
		
	

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}


}
