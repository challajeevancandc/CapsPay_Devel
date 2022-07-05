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

	@Override
	public WcGroup saveOrUpdateWcGroup(WcGroup wcGroup) {
		logger.info("WcGroupDaoImpl -> saveOrUpdateWcGroup");
		if (wcGroup.getDeleted() == 1) {
			wcGroup = entityManager.merge(wcGroup);
		} else {
			Integer cnt = checkWcGroupExistsOrNot(wcGroup);
			if (cnt > 0) {
				wcGroup.setUpdateCount(-1);
			} else {
				wcGroup = entityManager.merge(wcGroup);
			}
		}
		return wcGroup;
	}

	public Integer checkWcGroupExistsOrNot(WcGroup wcGroup) {
		logger.info("WcGroupDaoImpl -> checkWcGroupExistsOrNot");
		Integer cnt = 0;
		Query query = null;
		if (wcGroup.getWcGroupId() == null || wcGroup.getWcGroupId() < 1) {
			query = entityManager.createNativeQuery("SELECT COUNT(*) FROM capspay.cf_wc_group WHERE wc_group = :wcGroup AND is_deleted = 0");
		} else {
			query = entityManager.createNativeQuery("SELECT COUNT(*) FROM capspay.cf_wc_group WHERE wc_group = :wcGroup AND wc_group_id <> :wcGroupId AND is_deleted = 0");
			query.setParameter("wcGroupId", wcGroup.getWcGroupId());
		}
		query.setParameter("wcGroup", wcGroup.getWcGroup());
		cnt = (Integer) query.getSingleResult();
		return cnt;
	}

	@Override
	public List<WcGroupComboDto> getWcGroupComboList() {
		logger.info("WcGroupDaoImpl -> getWcGroupComboList");
		List<WcGroupComboDto> productLineComboList = new ArrayList<WcGroupComboDto>();
		try {
			productLineComboList = sessionTemplate.selectList("wcGroupComboSqlMap.getWcGroupComboList");
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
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
