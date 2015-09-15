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
	
	private static final Logger logger = LoggerFactory.getLogger(UnionDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<Union> getUnionList() {
		logger.info("UnionDaoImpl -> getUnionList");
		List<Union> unionList = new ArrayList<Union>();
		try {
			unionList = entityManager.createNamedQuery(Union.GET_UNION_LIST).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return unionList;
	}

	/**
	 * saving or update Unions data to database .
	 */
	@Override
	public Union saveOrUpdateUnion(Union union) {
		logger.info("UnionDaoImpl -> saveOrUpdateUnion");
		try {
			union = entityManager.merge(union);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return union;
	}

	/**
	 * to get the all Union combo list
	 * 
	 * @author pdevi
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Union> getUnionComboList(String filterParam) {
		logger.info("UnionDaoImpl -> getUnionComboList");
		List<Union> unionComboList = new ArrayList<Union>();
		try {
			unionComboList = entityManager.createNamedQuery(Union.GET_UNION_COMBO_LIST).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return unionComboList;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
