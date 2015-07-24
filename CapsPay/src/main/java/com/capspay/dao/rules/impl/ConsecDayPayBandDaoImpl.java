package com.capspay.dao.rules.impl;

import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

import org.hibernate.SessionFactory;
import org.hibernate.criterion.Order;
import org.hibernate.criterion.Projections;
import org.hibernate.criterion.Restrictions;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.rules.ConsecDayPayBandDao;
import com.capspay.model.rules.ConsecDayPayBand;

/**
 * DB layer for hg_consec_day_pay_band(ConsecDayPayBand) table
 * 
 * @author svangara
 * 
 */
@Repository
public class ConsecDayPayBandDaoImpl implements ConsecDayPayBandDao {
	private static final Logger logger = LoggerFactory
			.getLogger(ConsecDayPayBandDaoImpl.class);

	@Autowired
	SessionFactory sessionFactory;

	/**
	 * Get Consec Day Pay Band list for combo
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getConsecDayPayBandComboList() {
		logger.info("ConsecDayPayBandDaoImpl -> getConsecDayPayBandComboList");
		ArrayList<Object[]> consecDayPayBandArray = new ArrayList<Object[]>();
		try {
			List<Object[]> consecDayPayBandList = this.sessionFactory
					.getCurrentSession()
					.createCriteria(ConsecDayPayBand.class)
					.setProjection(
							Projections.projectionList()
									.add(Projections.property("id"))
									.add(Projections.property("payBandName"))
									.add(Projections.property("description")))
					.add(Restrictions.ne("deleted", 1))
					.addOrder(Order.asc("id"))
					.addOrder(Order.asc("payBandName"))
					.addOrder(Order.asc("description")).list();
			Iterator<Object[]> it = consecDayPayBandList.iterator();
			while (it.hasNext()) {
				Object[] consecDayPayBandObj = (Object[]) it.next();
				consecDayPayBandArray.add(consecDayPayBandObj);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return consecDayPayBandArray;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}
}
