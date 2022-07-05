package com.capspay.dao.rules.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.rules.OTRulesDao;
import com.capspay.model.rules.OTRules;

/**
 * DB layer for hg_rule(OTRules) table
 * 
 * @author svangara
 * 
 */
@Repository
public class OTRulesDaoImpl implements OTRulesDao {
	private static final Logger logger = LoggerFactory.getLogger(OTRulesDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	/**
	 * Get OT Rules list for combo
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<OTRules> getOTRulesComboList() {
		List<OTRules> otRulesComboList = new ArrayList<OTRules>();
		logger.info("OTRulesDaoImpl -> getOTRulesComboList");
		try {
			otRulesComboList = entityManager.createNamedQuery(OTRules.GET_OT_RULES_COMBO_LIST_BY_RULES).getResultList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return otRulesComboList;

		/*logger.info("OTRulesDaoImpl -> getOTRulesComboList");
		ArrayList<Object[]> otRulesArray = new ArrayList<Object[]>();
		try {
			List<Object[]> otRulesList = this.sessionFactory
					.getCurrentSession()
					.createCriteria(OTRules.class)
					.setProjection(
							Projections.projectionList()
									.add(Projections.property("id"))
									.add(Projections.property("ruleName"))
									.add(Projections.property("description")))
					.add(Restrictions.ne("deleted", 1))
					.addOrder(Order.asc("ruleName")).list();
			Iterator<Object[]> it = otRulesList.iterator();
			while (it.hasNext()) {
				Object[] otRulesObj = (Object[]) it.next();
				otRulesArray.add(otRulesObj);
			}
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		}
		return otRulesArray;*/
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
