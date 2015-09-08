package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.UnionDao;
import com.capspay.model.setup.Union;

/**
 * DB layer for ax_union_local(Unions) table
 * 
 * @author pdevi
 * 
 */
@Repository
public class UnionDaoImpl implements UnionDao {
	private static final Logger logger = LoggerFactory
			.getLogger(UnionDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<Union> getUnionList() {
		logger.info("UnionDaoImpl -> getUnionList");
		return (List<Union>) entityManager.createNamedQuery(Union.GET_UNION_LIST);
		/*
		 * return (List<Union>) this.sessionFactory.getCurrentSession()
		 * .createCriteria(Union.class).add(Restrictions.ne("deleted", 1))
		 * .addOrder(Order.asc("unionId")) .addOrder(Order.asc("description"))
		 * .addOrder(Order.asc("parentUnion")).list();
		 */
	}

	/**
	 * saving or update Unions data to database .
	 */
	@Override
	public Union saveOrUpdateUnion(Union union) {
		/*
		 * Serializable idunionlocal = null; Session session =
		 * this.sessionFactory.getCurrentSession();
		 * logger.info("UnionDaoImpl -> saveOrUpdateUnion"); try { // To
		 * update/delete Unions if idunionlocal is already exist if
		 * (union.getId() != null) {
		 * logger.info("UnionDaoImpl -> Update Union"); session.update(union);
		 * idunionlocal = union.getId(); } else { // save Unions in case of new
		 * or copy logger.info("UnionDaoImpl -> save Union"); idunionlocal =
		 * session.save(union); } } catch (Exception e) { e.printStackTrace(); }
		 * Object obj = session.get(Union.class, idunionlocal); Union unionObj =
		 * (Union) obj;
		 */
		return null;
	}

	/**
	 * to get the all Union combo list
	 * 
	 * @author pdevi
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getUnionComboList(String filterParam) {
		ArrayList<Object[]> unionArray = new ArrayList<Object[]>();
		logger.info("UnionDaoImpl -> getUnionComboList");
		try {
			return (List<Object[]>) entityManager.createNamedQuery(Union.GET_UNION_COMBO_LIST);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return unionArray;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
