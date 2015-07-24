package com.capspay.dao.eor.impl;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

import org.hibernate.Criteria;
import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.hibernate.criterion.MatchMode;
import org.hibernate.criterion.Order;
import org.hibernate.criterion.ProjectionList;
import org.hibernate.criterion.Projections;
import org.hibernate.criterion.Restrictions;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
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

	@Autowired
	SessionFactory sessionFactory;

	@Override
	@SuppressWarnings("unchecked")
	public List<GLAccount> getGLAccountList(Integer page, Integer startIndex,
			Integer pageSize, String sortColumn, String sortDirection,
			String filter) {
		logger.info("GLAccountDaoImpl -> getGLAccountList");

		Criteria criteria = this.sessionFactory.getCurrentSession()
				.createCriteria(GLAccount.class);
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
			criteria.addOrder(Order.asc(property));
		} else {
			if (sortDirection.equalsIgnoreCase("asc")) {
				// criteria.addOrder(Order.asc(sortColumn));
				criteria.addOrder(Order.asc("glAcct"));
			} else {
				// criteria.addOrder(Order.asc(sortColumn));
				criteria.addOrder(Order.desc("glAcct"));
			}
		}
		criteria.setFirstResult(startIndex);
		criteria.setMaxResults(pageSize);

		return (List<GLAccount>) criteria.list();

	}

	public Long getTotalGLAccount(String filter) {
		Session session = this.sessionFactory.getCurrentSession();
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
		return totalResult;

	}

	/**
	 * saving or update GLAccount data to database .
	 */
	@Override
	public GLAccount saveOrUpdateGLAccount(GLAccount glAccount) {
		Serializable idglacct = null;
		Session session = this.sessionFactory.getCurrentSession();
		logger.info("GLAccountDaoImpl -> saveOrUpdateGLAccount");
		try {
			// To update/delete GLAccount if idglacct is already exist
			if (glAccount.getId() != null) {
				logger.info("GLAccountDaoImpl -> Update GLAccount");
				session.update(glAccount);
				idglacct = glAccount.getId();
			} else { // save GLAccount in case of new or copy
				logger.info("GLAccountDaoImpl -> save GLAccount");
				idglacct = session.save(glAccount);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		Object obj = session.get(GLAccount.class, idglacct);
		GLAccount glAccountObj = (GLAccount) obj;
		return glAccountObj;
	}

	/**
	 * to get the all GLAccount combo list
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getGLAccountComboList(String filterParam) {
		ArrayList<Object[]> glAccountArray = new ArrayList<Object[]>();
		logger.info("GLAccountDaoImpl -> getGLAccountComboList");
		try {
			ProjectionList projectionList = Projections.projectionList();
			// projectionList.add(Projections.property("id"));
			projectionList.add(Projections.property("glAcct"));
			projectionList.add(Projections.property("description"));

			List<Object[]> glAccountList = this.sessionFactory
					.getCurrentSession().createCriteria(GLAccount.class)
					.setProjection(Projections.distinct(projectionList))
					.add(Restrictions.ne("deleted", 1))
					.addOrder(Order.asc("glAcct"))
					.addOrder(Order.asc("description")).setFirstResult(0)
					.setMaxResults(50).list();

			Iterator<Object[]> it = glAccountList.iterator();
			while (it.hasNext()) {
				Object[] glAccountObj = (Object[]) it.next();
				glAccountArray.add(glAccountObj);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return glAccountArray;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}
}
