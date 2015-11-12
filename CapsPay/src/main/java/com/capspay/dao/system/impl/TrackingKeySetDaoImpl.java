package com.capspay.dao.system.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.system.TrackingKeySetDao;
import com.capspay.dto.combo.TrackingKeySetComboDto;
import com.capspay.dto.system.TrackingKeySetDto;
import com.capspay.model.system.TrackingKeySet;

/**
 * DB layer for the Tracking Key Set table
 * 
 * @author svangara
 * 
 */
@Repository
public class TrackingKeySetDaoImpl implements TrackingKeySetDao {
	
	private static final Logger logger = LoggerFactory.getLogger(TrackingKeySetDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate; 
	

	@Override
	public List<TrackingKeySetDto> getTrackingKeySetList() {
		logger.info("TrackingKeySetDaoImpl -> getTrackingKeySetList");
		List<TrackingKeySetDto> trackingKeySetList = new ArrayList<TrackingKeySetDto>();
		trackingKeySetList = sessionTemplate.selectList("trackingKeySetSqlMap.getTrackingKeySetList");
		return trackingKeySetList;
	}

	/**
	 * saving or update tracking key set data to database .
	 */
	@Override
	public TrackingKeySet saveOrUpdateTrackingKeySet(TrackingKeySet trackingKeySet) {
		logger.info("TrackingKeySetDaoImpl -> save TrackingKeySet");
		trackingKeySet = entityManager.merge(trackingKeySet);
		return trackingKeySet;
	}
	
	@SuppressWarnings("unchecked")
	@Override
	public List<TrackingKeySetDto> getCurrentTrackingKeySetDetailByTrackingKeySetId(Long trackingKeySetId) {
		logger.info("TrackingKeySetDaoImpl -> getCurrentTrackingKeySetDetailByTrackingKeySetId");
		TrackingKeySetDto trackingKeySet = new TrackingKeySetDto();
		trackingKeySet.setTrackingKeySetId(trackingKeySetId);
		List<TrackingKeySetDto> trackingKeySetList = new ArrayList<TrackingKeySetDto>();
		trackingKeySetList = sessionTemplate.selectList("trackingKeySetSqlMap.getOneSuTrackingKeySetList",trackingKeySet);
		/*Query query = entityManager.createNamedQuery(TrackingKeySet.GET_TRACKING_KEY_SET_LIST_BY_CLIENT_TRACKING_KEY_SET_ID);
		query.setParameter("trackingKeySetId", trackingKeySetId);
		TrackingKeySetList = query.getResultList();*/
		return trackingKeySetList;
	}
	
	@Override
	public List<TrackingKeySetComboDto> getTrackingKeySetComboList() {
		logger.info("TrackingKeySetDaoImpl -> getTrackingKeySetComboList");
		List<TrackingKeySetComboDto> trackingKeySetComboList = new ArrayList<TrackingKeySetComboDto>();
		try {
			trackingKeySetComboList = sessionTemplate.selectList("trackingKeySetCombosqlMap.getTrackingKeySetComboList");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return trackingKeySetComboList;
	}


	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	

}
