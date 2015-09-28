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
import com.capspay.dto.system.TrackingKeySetDto;
import com.capspay.model.system.TrackingKeySet;
import com.capspay.service.system.TrackingKeySetService;

/**
 * This service class performs CRUD operation for the Tracking Key Set table
 * 
 * @author svangara
 * 
 */
@Service(value = "trackingKeySetService")
@Transactional
public class TrackingKeySetServiceImpl implements TrackingKeySetService {
	private static final Logger logger = LoggerFactory.getLogger(TrackingKeySetServiceImpl.class);

	@Autowired
	TrackingKeySetDao trackingKeySetDao;

	/**
	 * get all tracking key set values from database and assign it to list of
	 * trackingkeyset dtos.
	 */
	@Override
	public List<TrackingKeySetDto> getTrackingKeySetList() {
		List<TrackingKeySet> trackingKeySetList = trackingKeySetDao.getTrackingKeySetList();
		logger.info("TrackingKeySetServiceImpl -> getTrackingKeySetList");
		List<TrackingKeySetDto> result = new ArrayList<TrackingKeySetDto>();
		for (TrackingKeySet trackingKeySet : trackingKeySetList) {
			TrackingKeySetDto trackingKeySetDto = new TrackingKeySetDto();
			BeanUtils.copyProperties(trackingKeySet, trackingKeySetDto);
			result.add(trackingKeySetDto);
		}
		return result;
	}

	/**
	 * adding tracking key set values to database.
	 */
	@Override
	public TrackingKeySetDto saveOrUpdateTrackingKeySet(TrackingKeySetDto trackingKeySetDto) {
		//trackingKeySetDto.setUpdateUser(8264L);
		TrackingKeySet trackingKeySet = new TrackingKeySet();
		BeanUtils.copyProperties(trackingKeySetDto, trackingKeySet);
		if(trackingKeySet.getTrackingKeySetId()<=0){
			trackingKeySet.setTrackingKeySetId(null);
		}
		trackingKeySet = this.trackingKeySetDao.saveOrUpdateTrackingKeySet(trackingKeySet);
		logger.info("TrackingKeySetServiceImpl -> saveOrUpdateTrackingKeySet");
		BeanUtils.copyProperties(trackingKeySet, trackingKeySetDto);
		return trackingKeySetDto;
	}
	
	/**
	 * To get Current Tracking Key set by passing Client Id as Parameter
	 */
	
	@Override
	public List<TrackingKeySetDto> getCurrentTrackingKeySetDetailByTrackingKeySetId(Long trackingKeySetId) {
		logger.info("TrackingKeySetServiceImpl -> getCurrentTrackingKeySetDetailByClientId");
		List<TrackingKeySet> trackingKeySetList = trackingKeySetDao.getCurrentTrackingKeySetDetailByTrackingKeySetId(trackingKeySetId);
		List<TrackingKeySetDto> result = new ArrayList<TrackingKeySetDto>();
		for (TrackingKeySet trackingKeySet : trackingKeySetList) {
			TrackingKeySetDto trackingKeySetDto = new TrackingKeySetDto();
			BeanUtils.copyProperties(trackingKeySet, trackingKeySetDto);
			result.add(trackingKeySetDto);
		}
		return result;
	}
	
	public void setTrackingKeySetDao(TrackingKeySetDao trackingKeySetDao) {
		this.trackingKeySetDao = trackingKeySetDao;
	}
	

}
