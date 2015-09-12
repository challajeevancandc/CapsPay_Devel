package com.capspay.dao.eor.impl;

import java.util.ArrayList;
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
	private static final Logger logger = LoggerFactory
			.getLogger(EorSUIDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<EorSUI> getEorSUIList(Long ideor, Integer year) {
		logger.info("EorSUIDaoImpl -> getEorSUIList");
		return (List<EorSUI>) entityManager.createNamedQuery(EorSUI.GET_EOR_SUI_LIST_BY_EOR).getResultList();
		
		/*
		logger.info("EorSUIDaoImpl -> getEorSUIList");
		return (List<EorSUI>) this.sessionFactory.getCurrentSession()
				.createCriteria(EorSUI.class)
				.add(Restrictions.ne("deleted", 1))
				.add(Restrictions.eq("ideor", ideor))
				.add(Restrictions.eq("year", year))
				.addOrder(Order.asc("state")).addOrder(Order.asc("year"))
				.addOrder(Order.asc("effectiveDate"))
				.addOrder(Order.asc("updateDatetime")).list();
	*/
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
	public List<Integer> getYearComboList(final Long eorId, final String filterParam) {
		
		List<Integer> eorSuiComboList = new ArrayList<Integer>();
		logger.info("EorSUIDaoImpl -> getYearEorSUIComboList");
		try {
			Query query = entityManager.createNativeQuery("SELECT DISTINCT year FROM aa_eor_sui e WHERE e.deleted = 0 AND e.ideor = :eorId ORDER BY e.year");
			query.setParameter("eorId", eorId);
			return (List<Integer>) query.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return eorSuiComboList;
		
		/*
		ArrayList<Object[]> yearArray = new ArrayList<Object[]>();
		logger.info("EorSUIDaoImpl -> getYearComboList");
		try {
			ProjectionList projectionList = Projections.projectionList();
			projectionList.add(Projections.property("year"));
			projectionList.add(Projections.property("deleted"));

			List<Object[]> yearList = this.sessionFactory.getCurrentSession()
					.createCriteria(EorSUI.class)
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
	*/
	}

}
