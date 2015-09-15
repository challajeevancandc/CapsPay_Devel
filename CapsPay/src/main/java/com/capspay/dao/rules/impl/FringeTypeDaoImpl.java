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
	}

	/**
	 * saving or update FringeType data to database .
	 */
	@Override
	public FringeType saveOrUpdateFringeType(FringeType fringeType) {
		logger.info("FringeTypeDaoImpl -> saveOrUpdateFringeType");
		try {
			fringeType = entityManager.merge(fringeType);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return fringeType;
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
