package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.WcGroupDao;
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
	
	@Override
	@SuppressWarnings("unchecked")
	public List<WcGroup> getWcGroupList() {
		logger.info("WcGroupDaoImpl -> getWcGroupList");
		List<WcGroup> wcGroupList = new ArrayList<WcGroup>();
		try {
			wcGroupList = entityManager.createNamedQuery(WcGroup.GET_WC_GROUP_LIST).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return wcGroupList;
	}

	/**
	 * saving or update WcGroup data to database .
	 */
	@Override
	public WcGroup saveOrUpdateWcGroup(WcGroup wcGroup) {
		
		logger.info("WcGroupDaoImpl -> saveOrUpdateWcGroup");
		try {
			if(wcGroup.getDeleted() == 1 ){
				wcGroup = entityManager.merge(wcGroup);
			}
			else{
				Long cnt = checkWcGroupExistsOrNot(wcGroup);
				if (cnt > 0) {
					wcGroup.setUpdateCount(-1);
				} else {
					wcGroup = entityManager.merge(wcGroup);
				}
			}
		} catch (Exception e) {
			e.printStackTrace();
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
		logger.info( "WcGroupDaoImpl -> checkWcGroupExistsOrNot");
		Long cnt = 0L;
		try {
			Query query = null;
			if(wcGroup.getWcGroupId() == null ||  wcGroup.getWcGroupId() < 1){
				 query = entityManager.createNativeQuery("SELECT count(*) FROM cf_wc_group	WHERE wc_group = :wcGroup AND DELETED = 0");
			} else {
				 query = entityManager.createNativeQuery("SELECT count(*) FROM cf_wc_group	WHERE wc_group = :wcGroup AND IDWC_GROUP <> :wcGroupId AND DELETED = 0");
				 query.setParameter("wcGroupId", wcGroup.getWcGroupId());
			}
			query.setParameter("wcGroup", wcGroup.getWcGroup());
			cnt = ((Number) query.getSingleResult()).longValue();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return cnt;
	}

	/**
	 * to get the all WcGroup combo list
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<WcGroup> getWcGroupComboList(String filterParam) {
		logger.info("WcGroupDaoImpl -> getWcGroupComboList");
		try {
			return (List<WcGroup>) entityManager.createNamedQuery(WcGroup.GET_WC_GROUP_COMBO_LIST).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
