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

	@Override
	public TrackingKeySet saveOrUpdateTrackingKeySet(TrackingKeySet trackingKeySet) {
		logger.info("TrackingKeySetDaoImpl -> save TrackingKeySet");
		trackingKeySet = entityManager.merge(trackingKeySet);
		return trackingKeySet;
	}

	@Override
	public List<TrackingKeySetDto> getCurrentTrackingKeySetDetailByTrackingKeySetId(Integer trackingKeySetId) {
		logger.info("TrackingKeySetDaoImpl -> getCurrentTrackingKeySetDetailByTrackingKeySetId");
		TrackingKeySetDto trackingKeySet = new TrackingKeySetDto();
		trackingKeySet.setTrackingKeySetId(trackingKeySetId);
		List<TrackingKeySetDto> trackingKeySetList = new ArrayList<TrackingKeySetDto>();
		trackingKeySetList = sessionTemplate.selectList("trackingKeySetSqlMap.getOneSuTrackingKeySetList",trackingKeySet);
		return trackingKeySetList;
	}

	@Override
	public TrackingKeySetDto getTrackingKeySetByBatchId(Long batchId) {
		logger.info("TrackingKeySetDaoImpl -> getCurrentTrackingKeySetDetailByTrackingKeySetId");
		TrackingKeySetDto trackingKeySet = new TrackingKeySetDto();
		trackingKeySet = sessionTemplate.selectOne("trackingKeySetSqlMap.getOneSuTrackingKeySetList",batchId);
		return trackingKeySet;
	}

	@Override
	public List<TrackingKeySetComboDto> getTrackingKeySetComboList() {
		logger.info("TrackingKeySetDaoImpl -> getTrackingKeySetComboList");
		List<TrackingKeySetComboDto> trackingKeySetComboList = new ArrayList<TrackingKeySetComboDto>();
		trackingKeySetComboList = sessionTemplate.selectList("trackingKeySetCombosqlMap.getTrackingKeySetComboList");
		return trackingKeySetComboList;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
