package com.capspay.dao.rules.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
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

	@PersistenceContext
	private EntityManager entityManager;

	/**
	 * Get Consec Day Pay Band list for combo
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<ConsecDayPayBand> getConsecDayPayBandComboList() {
		List<ConsecDayPayBand> consecDayPayBandComboList = new ArrayList<ConsecDayPayBand>();
		logger.info("ConsecDayPayBandDaoImpl -> getConsecDayPayBandComboList");
		try {
			return (List<ConsecDayPayBand>) entityManager.createNamedQuery(ConsecDayPayBand.GET_CONSEC_DAY_PAY_BAND_COMBO_LIST_BY_RULES).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return consecDayPayBandComboList;
		
		/*logger.info("ConsecDayPayBandDaoImpl -> getConsecDayPayBandComboList");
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
		return consecDayPayBandArray;*/
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
