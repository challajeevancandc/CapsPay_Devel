package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.List;
import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;
import com.capspay.dao.setup.BenefitGroupDao;
import com.capspay.model.setup.BenefitGroup;

/**
 * DB layer for cc_benefit_group(BenefitGroup) table
 * 
 * @author pdevi
 * 
 */
@Repository
public class BenefitGroupDaoImpl implements BenefitGroupDao {
	private static final Logger logger = LoggerFactory
			.getLogger(BenefitGroupDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<BenefitGroup> getBenefitGroupList() {
		logger.info("BenefitGroupDaoImpl -> getBenefitGroupList");
		return (List<BenefitGroup>) entityManager
				.createNamedQuery(BenefitGroup.GET_BENEFIT_GROUP_LIST);
		/*
		 * return (List<BenefitGroup>) this.sessionFactory.getCurrentSession()
		 * .createCriteria(BenefitGroup.class) .add(Restrictions.ne("deleted",
		 * 1)) .addOrder(Order.asc("benefitGroup"))
		 * .addOrder(Order.asc("description")).list();
		 */
	}

	/**
	 * saving or update BenefitGroup data to database .
	 */
	@Override
	public BenefitGroup saveOrUpdateBenefitGroup(BenefitGroup benefitGroup) {
		/*
		 * Serializable idbenefitGroup = null; Session session =
		 * this.sessionFactory.getCurrentSession();
		 * logger.info("BenefitGroupDaoImpl -> saveOrUpdateBenefitGroup"); try {
		 * // To update/delete BenefitGroup if idbenefitGroup is already exist
		 * if (benefitGroup.getId() != null) {
		 * logger.info("BenefitGroupDaoImpl -> Update BenefitGroup");
		 * session.update(benefitGroup); idbenefitGroup = benefitGroup.getId();
		 * } else { // save BenefitGroup in case of new or copy
		 * logger.info("BenefitGroupDaoImpl -> save BenefitGroup");
		 * idbenefitGroup = session.save(benefitGroup); } } catch (Exception e)
		 * { e.printStackTrace(); } Object obj = session.get(BenefitGroup.class,
		 * idbenefitGroup); BenefitGroup benefitGroupObj = (BenefitGroup) obj;
		 */
		return null;
	}

	/**
	 * to get the all BenefitGroup combo list
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getBenefitGroupComboList(String filterParam) {
		ArrayList<Object[]> benefitGroupArray = new ArrayList<Object[]>();
		logger.info("BenefitGroupDaoImpl -> getBenefitGroupComboList");
		try {

			return (List<Object[]>) entityManager
					.createNamedQuery(BenefitGroup.GET_BENEFIT_GROUP_COMBO_LIST);
			/*
			 * List<Object[]> benefitGroupList = this.sessionFactory
			 * .getCurrentSession() .createCriteria(BenefitGroup.class)
			 * .setProjection( Projections.projectionList()
			 * .add(Projections.property("id"))
			 * .add(Projections.property("benefitGroup"))
			 * .add(Projections.property("description")))
			 * .add(Restrictions.ne("deleted", 1))
			 * .addOrder(Order.asc("benefitGroup"))
			 * .addOrder(Order.asc("description")).list(); Iterator<Object[]> it
			 * = benefitGroupList.iterator(); while (it.hasNext()) { Object[]
			 * benefitGroupObj = (Object[]) it.next();
			 * benefitGroupArray.add(benefitGroupObj); }
			 */

		} catch (Exception e) {
			e.printStackTrace();
		}
		return benefitGroupArray;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
