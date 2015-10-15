package com.capspay.service.system.impl;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.system.TrackingKeySetDao;
import com.capspay.dto.combo.TrackingKeySetComboDto;
import com.capspay.dto.system.TrackingKeySetDto;
import com.capspay.model.system.TrackingKeySet;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.system.TrackingKeySetService;

/**
 * This service class performs CRUD operation for the Tracking Key Set table
 * 
 * @author svangara
 * 
 */
@Service(value = "trackingKeySetService")
@Transactional
public class TrackingKeySetServiceImpl extends ConcurrencyControllServiceUtility implements TrackingKeySetService {
	private static final Logger logger = LoggerFactory.getLogger(TrackingKeySetServiceImpl.class);

	@Autowired
	TrackingKeySetDao trackingKeySetDao;

	/**
	 * get all tracking key set values from database and assign it to list of
	 * trackingkeyset dtos.
	 */
	@Override
	public List<TrackingKeySetDto> getTrackingKeySetList() throws Exception {
		logger.info("TrackingKeySetServiceImpl -> getTrackingKeySetList");
		try{		
		List<TrackingKeySet> trackingKeySetList = trackingKeySetDao.getTrackingKeySetList();
		List<TrackingKeySetDto> result = new ArrayList<TrackingKeySetDto>();
		for (TrackingKeySet trackingKeySet : trackingKeySetList) {
			TrackingKeySetDto trackingKeySetDto = new TrackingKeySetDto();
			BeanUtils.copyProperties(trackingKeySet, trackingKeySetDto);
			result.add(trackingKeySetDto);
		}
		return result;
		} catch (Exception e) {
    		throw e;
    	}
	}

	/**
	 * adding tracking key set values to database.
	 */
	@Override
	public TrackingKeySetDto saveOrUpdateTrackingKeySet(TrackingKeySetDto trackingKeySetDto) throws Exception {
		logger.info("TrackingKeySetServiceImpl -> saveOrUpdateTrackingKeySet");
		try{
		TrackingKeySet trackingKeySet = new TrackingKeySet();
		if (trackingKeySetDto.getTrackingKeySetId() != null && trackingKeySetDto.getTrackingKeySetId() > 0) {
			trackingKeySet = getEntityById(TrackingKeySet.class,trackingKeySetDto.getTrackingKeySetId());
			checkConcurrencyControl(trackingKeySet.getUpdateCount(),trackingKeySetDto.getUpdateCount());
		}
		BeanUtils.copyProperties(trackingKeySetDto, trackingKeySet);
		if(trackingKeySet.getTrackingKeySetId()<=0){
			trackingKeySet.setTrackingKeySetId(null);
		}
		trackingKeySet = this.trackingKeySetDao.saveOrUpdateTrackingKeySet(trackingKeySet);
		BeanUtils.copyProperties(trackingKeySet, trackingKeySetDto);
		return trackingKeySetDto;
		} catch (Exception e) {
    		throw e;
    	}
	}
	
	/**
	 * To get Current Tracking Key set by passing Client Id as Parameter
	 */
	
	@Override
	public List<TrackingKeySetDto> getCurrentTrackingKeySetDetailByTrackingKeySetId(Long trackingKeySetId) throws Exception {
		logger.info("TrackingKeySetServiceImpl -> getCurrentTrackingKeySetDetailByClientId");
		try{
		List<TrackingKeySet> trackingKeySetList = trackingKeySetDao.getCurrentTrackingKeySetDetailByTrackingKeySetId(trackingKeySetId);
		List<TrackingKeySetDto> result = new ArrayList<TrackingKeySetDto>();
		for (TrackingKeySet trackingKeySet : trackingKeySetList) {
			TrackingKeySetDto trackingKeySetDto = new TrackingKeySetDto();
			BeanUtils.copyProperties(trackingKeySet, trackingKeySetDto);
			result.add(trackingKeySetDto);
		}
		return result;
		} catch (Exception e) {
    		throw e;
    	}
	}
	
	
	/**
	 * To get Current Tracking Key set combo 
	 */
	
	@Override
	public List<TrackingKeySetComboDto> getTrackingKeySetComboList() throws Exception {
		logger.info("TrackingKeySetServiceImpl -> getTrackingKeySetComboList");
		List<TrackingKeySetComboDto> trackingKeySetComboList = new ArrayList<TrackingKeySetComboDto>();
		try {
			trackingKeySetComboList = trackingKeySetDao.getTrackingKeySetComboList();
		} catch (Exception e) {
			throw e;
		}
		return trackingKeySetComboList;
	}
	
	public void setTrackingKeySetDao(TrackingKeySetDao trackingKeySetDao) {
		this.trackingKeySetDao = trackingKeySetDao;
	}
	

}
