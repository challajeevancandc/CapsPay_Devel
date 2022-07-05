package com.capspay.service.system.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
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

	@Override
	@Transactional(readOnly = true)
	public List<TrackingKeySetDto> getTrackingKeySetList() throws Exception {
		logger.info("TrackingKeySetServiceImpl -> getTrackingKeySetList");
		try {
			List<TrackingKeySetDto> trackingKeySetList = trackingKeySetDao.getTrackingKeySetList();
			return trackingKeySetList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public TrackingKeySetDto saveOrUpdateTrackingKeySet(TrackingKeySetDto trackingKeySetDto) throws Exception {
		logger.info("TrackingKeySetServiceImpl -> saveOrUpdateTrackingKeySet");
		try {
			TrackingKeySet trackingKeySet = new TrackingKeySet();
			if (trackingKeySetDto.getTrackingKeySetId() != null && trackingKeySetDto.getTrackingKeySetId() > 0) {
				trackingKeySet = getEntityById(TrackingKeySet.class, trackingKeySetDto.getTrackingKeySetId());
				checkConcurrencyControl(trackingKeySet.getUpdateCount(), trackingKeySetDto.getUpdateCount());
			}
			BeanUtils.copyProperties(trackingKeySetDto, trackingKeySet);
			if (trackingKeySet.getTrackingKeySetId() == null || trackingKeySet.getTrackingKeySetId() <= 0) {
				trackingKeySet.setTrackingKeySetId(null);
				trackingKeySet.setUpdateCount(0);
			} else {
				trackingKeySet.setUpdateCount(trackingKeySetDto.getUpdateCount() + 1);
			}
			if (trackingKeySet.getTk1Req() == null) {
				trackingKeySet.setTk1Req(0);
			}
			if (trackingKeySet.getTk2Req() == null) {
				trackingKeySet.setTk2Req(0);
			}
			if (trackingKeySet.getTk3Req() == null) {
				trackingKeySet.setTk3Req(0);
			}
			if (trackingKeySet.getTk4Req() == null) {
				trackingKeySet.setTk4Req(0);
			}
			if (trackingKeySet.getTk5Req() == null) {
				trackingKeySet.setTk5Req(0);
			}
			if (trackingKeySet.getTk6Req() == null) {
				trackingKeySet.setTk6Req(0);
			}
			if (trackingKeySet.getTk7Req() == null) {
				trackingKeySet.setTk7Req(0);
			}
			if (trackingKeySet.getTk8Req() == null) {
				trackingKeySet.setTk8Req(0);
			}
			if (trackingKeySet.getTk9Req() == null) {
				trackingKeySet.setTk9Req(0);
			}
			if (trackingKeySet.getTk10Req() == null) {
				trackingKeySet.setTk10Req(0);
			}
			trackingKeySet.setUpdateDatetime(new Date());
			trackingKeySet = this.trackingKeySetDao.saveOrUpdateTrackingKeySet(trackingKeySet);
			BeanUtils.copyProperties(trackingKeySet, trackingKeySetDto);
			return trackingKeySetDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional(readOnly = true)
	public List<TrackingKeySetDto> getCurrentTrackingKeySetDetailByTrackingKeySetId(Integer trackingKeySetId) throws Exception {
		logger.info("TrackingKeySetServiceImpl -> getCurrentTrackingKeySetDetailByClientId");
		try {
			List<TrackingKeySetDto> trackingKeySetList = trackingKeySetDao.getCurrentTrackingKeySetDetailByTrackingKeySetId(trackingKeySetId);
			return trackingKeySetList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional(readOnly = true)
	public List<TrackingKeySetComboDto> getTrackingKeySetComboList() throws Exception {
		logger.info("TrackingKeySetServiceImpl -> getTrackingKeySetComboList");
		List<TrackingKeySetComboDto> trackingKeySetComboList = new ArrayList<TrackingKeySetComboDto>();
		try {
			trackingKeySetComboList = trackingKeySetDao.getTrackingKeySetComboList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return trackingKeySetComboList;
	}

	public void setTrackingKeySetDao(TrackingKeySetDao trackingKeySetDao) {
		this.trackingKeySetDao = trackingKeySetDao;
	}

}
