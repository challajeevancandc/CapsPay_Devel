package com.capspay.dao.eor.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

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
	private static final Logger logger = LoggerFactory
			.getLogger(BillingSuiDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Override
	@SuppressWarnings("unchecked")
	public List<BillingSui> getBillingSuiList(Long ideor, Integer year) {
		logger.info("BillingSuiDaoImpl -> getBillingSuiList");
		return (List<BillingSui>) entityManager.createNamedQuery(BillingSui.GET_BILLING_SUI_LIST_BY_EOR).getResultList();
		
/*		return (List<BillingSui>) this.sessionFactory.getCurrentSession()
				.createCriteria(BillingSui.class)
				.add(Restrictions.ne("deleted", 1))
				.add(Restrictions.isNull("idclient"))
				.add(Restrictions.eq("ideor", ideor))
				.add(Restrictions.eq("year", year))
				.addOrder(Order.asc("state")).addOrder(Order.asc("year"))
				.addOrder(Order.asc("effectiveDate"))
				.addOrder(Order.asc("updateDatetime")).list();*/
	}

	/**
	 * saving or update BillingSui data to database .
	 */
	@Override
	public BillingSui saveOrUpdateBillingSui(BillingSui billingSui) {/*
		Serializable idclientSui = null;
		Session session = this.sessionFactory.getCurrentSession();
		logger.info("BillingSuiDaoImpl -> saveOrUpdateBillingSui");
		try {
			// To update/delete BillingSui if idclientSui is already exist
			if (billingSui.getId() != null) {
				logger.info("BillingSuiDaoImpl -> Update BillingSui");
				session.update(billingSui);
				idclientSui = billingSui.getId();
			} else { // save EorSUI in case of new or copy
				logger.info("BillingSuiDaoImpl -> save BillingSui");
				Date today = new Date();
				billingSui.setCreateDatetime(today);
				idclientSui = session.save(billingSui);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		Object obj = session.get(BillingSui.class, idclientSui);
		BillingSui eorSUIObj = (BillingSui) obj;
		return eorSUIObj;
	*/
		return null;
	}

	/**
	 * to get the all Year combo list from BillingSui
	 * 
	 * @author svangara
	 */
	@Override
	@SuppressWarnings("unchecked")
	public List<BillingSui> getYearBillingSuiComboList(Long ideor,
			String filterParam) {
		List<BillingSui> billingSuiComboList = new ArrayList<BillingSui>();
		logger.info("BillingSuiDaoImpl -> getYearBillingSuiComboList");
		try {
			return (List<BillingSui>) entityManager.createNamedQuery(BillingSui.GET_BILLING_SUI_LIST_BY_EOR).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return billingSuiComboList;
	}
	

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}


}
