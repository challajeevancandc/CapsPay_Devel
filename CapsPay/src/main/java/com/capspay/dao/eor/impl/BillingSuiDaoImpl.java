package com.capspay.dao.eor.impl;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.Date;
import java.util.Iterator;
import java.util.List;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.hibernate.criterion.Order;
import org.hibernate.criterion.ProjectionList;
import org.hibernate.criterion.Projections;
import org.hibernate.criterion.Restrictions;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.eor.BillingSuiDao;
import com.capspay.model.eor.BillingSui;

/**
 * DB layer for cl_client_sui(BillingSui) table
 * 
 * @author svangara
 * 
 */
@Repository
public class BillingSuiDaoImpl implements BillingSuiDao {
	private static final Logger logger = LoggerFactory
			.getLogger(BillingSuiDaoImpl.class);

	@Autowired
	SessionFactory sessionFactory;

	@Override
	@SuppressWarnings("unchecked")
	public List<BillingSui> getBillingSuiList(Long ideor, Integer year) {
		logger.info("BillingSuiDaoImpl -> getBillingSuiList");
		return (List<BillingSui>) this.sessionFactory.getCurrentSession()
				.createCriteria(BillingSui.class)
				.add(Restrictions.ne("deleted", 1))
				.add(Restrictions.isNull("idclient"))
				.add(Restrictions.eq("ideor", ideor))
				.add(Restrictions.eq("year", year))
				.addOrder(Order.asc("state")).addOrder(Order.asc("year"))
				.addOrder(Order.asc("effectiveDate"))
				.addOrder(Order.asc("updateDatetime")).list();
	}

	/**
	 * saving or update BillingSui data to database .
	 */
	@Override
	public BillingSui saveOrUpdateBillingSui(BillingSui billingSui) {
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
	}

	/**
	 * to get the all Year combo list from BillingSui
	 * 
	 * @author svangara
	 */
	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getYearBillingSuiComboList(Long ideor,
			String filterParam) {
		ArrayList<Object[]> yearArray = new ArrayList<Object[]>();
		logger.info("BillingSuiDaoImpl -> getYearBillingSuiComboList");
		try {
			ProjectionList projectionList = Projections.projectionList();
			projectionList.add(Projections.property("year"));
			projectionList.add(Projections.property("deleted"));

			List<Object[]> yearList = this.sessionFactory.getCurrentSession()
					.createCriteria(BillingSui.class)
					.setProjection(Projections.distinct(projectionList))
					.add(Restrictions.ne("deleted", 1))
					.add(Restrictions.eq("ideor", ideor))
					.addOrder(Order.asc("year")).list();

			Iterator<Object[]> it = yearList.iterator();
			while (it.hasNext()) {
				Object[] yearObj = (Object[]) it.next();
				yearArray.add(yearObj);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return yearArray;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}
}
