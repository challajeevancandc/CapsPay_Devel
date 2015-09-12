package com.capspay.dao.eor.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.eor.GLAccountDao;
import com.capspay.model.eor.GLAccount;
import com.google.gson.JsonArray;
import com.google.gson.JsonElement;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;

/**
 * DB layer for pr_gl_acct(GLAccount) table
 * 
 * @author svangara
 * 
 */
@Repository
public class GLAccountDaoImpl implements GLAccountDao {
	private static final Logger logger = LoggerFactory
			.getLogger(GLAccountDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	
	@Override
	@SuppressWarnings("unchecked")
	public List<GLAccount> getGLAccountList(Integer page, Integer startIndex,
			Integer pageSize, String sortColumn, String sortDirection,
			String filter) {
		logger.info("GLAccountDaoImpl -> getGLAccountList");
		/*Query resultQuery = entityManager.createNamedQuery(GLAccount.GET_GLACCOUNT_LIST);
		if (filter != null) {
			JsonElement root = new JsonParser().parse(filter);
			JsonArray jsonArray = root.getAsJsonArray();
			JsonObject jsonObject = jsonArray.get(0).getAsJsonObject();
			String operator = jsonObject.get("operator").getAsString();
			String value = jsonObject.get("value").getAsString();
			String property = jsonObject.get("property").getAsString();

			if (operator.equalsIgnoreCase("like")) {
				resultQuery.
				criteria.add(Restrictions.like(property, value,
						MatchMode.ANYWHERE));
			}
			criteria.addOrder(Order.asc(property));
		} else {
			if (sortDirection.equalsIgnoreCase("asc")) {
				// criteria.addOrder(Order.asc(sortColumn));
				criteria.addOrder(Order.asc("glAcct"));
			} else {
				// criteria.addOrder(Order.asc(sortColumn));
				criteria.addOrder(Order.desc("glAcct"));
			}
		}		*/
				//.getResultList();
		
		return (List<GLAccount>) entityManager.createNamedQuery(GLAccount.GET_GLACCOUNT_LIST_BY_EOR).getResultList();
	}

	public Long getTotalGLAccount(String filter) {
		/*Session session = this.sessionFactory.getCurrentSession();
		Criteria criteria = session.createCriteria(GLAccount.class);
		criteria.add(Restrictions.ne("deleted", 1));
		if (filter != null) {
			JsonElement root = new JsonParser().parse(filter);
			JsonArray jsonArray = root.getAsJsonArray();
			JsonObject jsonObject = jsonArray.get(0).getAsJsonObject();
			String operator = jsonObject.get("operator").getAsString();
			String value = jsonObject.get("value").getAsString();
			String property = jsonObject.get("property").getAsString();

			if (operator.equalsIgnoreCase("like")) {
				criteria.add(Restrictions.like(property, value,
						MatchMode.ANYWHERE));
			}
		}
		logger.info("GLAccountDaoImpl -> getTotalGLAccount");
		Long totalResult = ((Long) criteria.setProjection(
				Projections.rowCount()).uniqueResult()).longValue();
		return totalResult;*/

		return null;
	}

	/**
	 * saving or update GLAccount data to database .
	 */
	@Override
	public GLAccount saveOrUpdateGLAccount(GLAccount glAccount) {
		glAccount = entityManager.merge(glAccount);
		return glAccount;
	}

	/**
	 * to get the all GLAccount combo list
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<GLAccount> getGLAccountComboList(String filterParam) {
		List<GLAccount> glAccountComboList = new ArrayList<GLAccount>();
		logger.info("GLAccountDaoImpl -> getGLAccountComboList");
		try {
			return (List<GLAccount>) entityManager.createNamedQuery(GLAccount.GET_GLACCOUNT_COMBO_LIST_BY_EOR).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return glAccountComboList;
		
		
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
