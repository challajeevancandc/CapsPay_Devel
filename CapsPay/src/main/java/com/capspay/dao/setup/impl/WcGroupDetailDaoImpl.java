package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.WcGroupDetailDao;
import com.capspay.model.setup.WcCode;
import com.capspay.model.setup.WcGroupDetail;

@Repository
@SuppressWarnings("unchecked")
public class WcGroupDetailDaoImpl implements WcGroupDetailDao {
	
	private static final Logger logger = LoggerFactory.getLogger(WcGroupDetailDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	/**
	 * get all WcGroupDetail values from database and assign it to list of
	 * WcGroupDetail dtos.
	 */

	
	@Override
	public List<WcGroupDetail> getWcGroupDetailList(Long wcGroupId, String state) {
		logger.info("WcGroupDetailDaoImpl -> getWcGroupDetailList");
		List<WcGroupDetail> wcGroupDetails = new ArrayList<WcGroupDetail>();
		Query resultQuery = null;
		try {
			resultQuery = entityManager.createNamedQuery(WcGroupDetail.GET_WC_GROUP_DETAIL_LIST_BY_WC_GROUP);
			resultQuery.setParameter("wcGroupId", wcGroupId);
			resultQuery.setParameter("state", state);
			wcGroupDetails = resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return wcGroupDetails;
	}
	
	/**
	 * adding/updating/deleting  WcGroupDetail values to database.
	 */

	@Override
	public WcGroupDetail saveOrUpateWcGroupDetail(WcGroupDetail wcGroupDetail) {
		logger.info("WcGroupDetailDaoImpl -> saveOrUpateWcGroupDetail");
		try {
			wcGroupDetail = entityManager.merge(wcGroupDetail);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return wcGroupDetail;
	}

	/**
	 * Get WcCode information based upon wcCodeId
	 */
	
	@Override
	public WcCode getWcCodeById(final Long wcCodeId){
		logger.info("WcGroupDetailDaoImpl -> getWcCodeById");
		WcCode wcCode = new WcCode();
		try {
			wcCode = (WcCode)entityManager.find(WcCode.class, wcCodeId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return wcCode;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
