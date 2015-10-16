package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.WcGroupDao;
import com.capspay.dto.combo.WcGroupComboDto;
import com.capspay.model.setup.WcGroup;

/**
 * DB layer for cf_wc_group(WcGroup) table
 * 
 * @author svangara
 * 
 */
@Repository
public class WcGroupDaoImpl implements WcGroupDao {
	
	private static final Logger logger = LoggerFactory.getLogger(WcGroupDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	@SuppressWarnings("unchecked")
	public List<WcGroup> getWcGroupList() {
		logger.info("WcGroupDaoImpl -> getWcGroupList");
		List<WcGroup> wcGroupList = new ArrayList<WcGroup>();
		wcGroupList = entityManager.createNamedQuery(WcGroup.GET_WC_GROUP_LIST).getResultList();
		return wcGroupList;
	}

	/**
	 * saving or update WcGroup data to database .
	 */
	@Override
	public WcGroup saveOrUpdateWcGroup(WcGroup wcGroup) {
		logger.info("WcGroupDaoImpl -> saveOrUpdateWcGroup");
		if (wcGroup.getDeleted() == 1) {
			wcGroup = entityManager.merge(wcGroup);
		} else {
			Long cnt = checkWcGroupExistsOrNot(wcGroup);
			if (cnt > 0) {
				wcGroup.setUpdateCount(-1);
			} else {
				wcGroup = entityManager.merge(wcGroup);
			}
		}
		return wcGroup;
	}
	
	/**
	 * This method is used to check wc group already exist or not before creating new one
	 * @param wcGroup
	 * @return
	 */
	
	public Long checkWcGroupExistsOrNot(WcGroup wcGroup)
	{
		logger.info("WcGroupDaoImpl -> checkWcGroupExistsOrNot");
		Long cnt = 0L;
		Query query = null;
		if (wcGroup.getWcGroupId() == null || wcGroup.getWcGroupId() < 1) {
			query = entityManager.createNativeQuery("SELECT count(*) FROM cf_wc_group	WHERE wc_group = :wcGroup AND DELETED = 0");
		} else {
			query = entityManager.createNativeQuery("SELECT count(*) FROM cf_wc_group	WHERE wc_group = :wcGroup AND IDWC_GROUP <> :wcGroupId AND DELETED = 0");
			query.setParameter("wcGroupId", wcGroup.getWcGroupId());
		}
		query.setParameter("wcGroup", wcGroup.getWcGroup());
		cnt = ((Number) query.getSingleResult()).longValue();
		return cnt;
	}

	/**
	 * to get the all WcGroup combo list
	 * 
	 * @author svangara
	 */

	@Override
	public List<WcGroupComboDto> getWcGroupComboList() {
		logger.info("WcGroupDaoImpl -> getWcGroupComboList");
		List<WcGroupComboDto> productLineComboList = new ArrayList<WcGroupComboDto>();
		try {
			productLineComboList = sessionTemplate.selectList("wcGroupComboSqlMap.getWcGroupComboList");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return productLineComboList;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	
}
