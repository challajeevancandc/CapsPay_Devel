package com.capspay.dao.rules.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.rules.FringeTypeDao;
import com.capspay.model.rules.FringeType;

/**
 * DB layer for fr_fringe_type(FringeType) table
 * 
 * @author svangara
 * 
 */
@Repository
public class FringeTypeDaoImpl implements FringeTypeDao {
	private static final Logger logger = LoggerFactory
			.getLogger(FringeTypeDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	/**
	 * Get Fringe Type list
	 */
	@Override
	@SuppressWarnings("unchecked")
	public List<FringeType> getFringeTypeList() {
		logger.info("FringeTypeDaoImpl -> getFringeTypeList");
		return (List<FringeType>) entityManager.createNamedQuery(FringeType.GET_FRINGE_TYPE_LIST_BY_RULES).getResultList();
		
		/*return (List<FringeType>) this.sessionFactory.getCurrentSession()
				.createCriteria(FringeType.class)
				.add(Restrictions.ne("deleted", 1))
				.addOrder(Order.asc("fringeType"))
				.addOrder(Order.asc("fringeSubType"))
				.addOrder(Order.asc("printOrder")).list();*/
	}

	/**
	 * saving or update FringeType data to database .
	 */
	@Override
	public FringeType saveOrUpdateFringeType(FringeType fringeType) {
		/*Serializable idfrFringeType = null;
		Session session = this.sessionFactory.getCurrentSession();
		logger.info("FringeTypeDaoImpl -> saveOrUpdateFringeType");
		try {
			// To update/delete FringeType if idfrFringeType is already exist
			if (fringeType.getId() != null) {
				logger.info("FringeTypeDaoImpl -> Update FringeType");
				session.update(fringeType);
				idfrFringeType = fringeType.getId();
			} else { // save FringeType in case of new or copy
				logger.info("FringeTypeDaoImpl -> save FringeType");
				idfrFringeType = session.save(fringeType);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		Object obj = session.get(FringeType.class, idfrFringeType);
		FringeType fringeTypeObj = (FringeType) obj;
		return fringeTypeObj;*/
		
		return null;
	}

	/**
	 * Get Fringe Type list for combo
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<FringeType> getFringeTypeComboList() {
		List<FringeType> fringeTypeComboList = new ArrayList<FringeType>();
		logger.info("FringeTypeDaoImpl -> getFringeTypeComboList");
		try {
			return (List<FringeType>) entityManager.createNamedQuery(FringeType.GET_FRINGE_TYPE_COMBO_LIST_BY_RULES);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return fringeTypeComboList;
		
		/*logger.info("FringeTypeDaoImpl -> getFringeTypeComboList");
		ArrayList<Object[]> fringeTypeArray = new ArrayList<Object[]>();
		try {
			List<Object[]> fringeTypeList = this.sessionFactory
					.getCurrentSession()
					.createCriteria(FringeType.class)
					.setProjection(
							Projections.projectionList()
									.add(Projections.property("id"))
									.add(Projections.property("fringeType"))
									.add(Projections.property("fringeSubType")))
					.add(Restrictions.ne("deleted", 1))
					.addOrder(Order.asc("fringeType"))
					.addOrder(Order.asc("fringeSubType")).list();
			Iterator<Object[]> it = fringeTypeList.iterator();
			while (it.hasNext()) {
				Object[] fringeTypeObj = (Object[]) it.next();
				fringeTypeArray.add(fringeTypeObj);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return fringeTypeArray;*/
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
