package com.capspay.controller.system;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.combo.TrackingKeySetComboDto;
import com.capspay.dto.system.TrackingKeySetDto;
import com.capspay.service.system.TrackingKeySetService;

/**
 * 
 * @author svangara
 * 
 */

@RestController
public class TrackingKeySetController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(TrackingKeySetController.class);

	@Autowired
	private TrackingKeySetService trackingKeySetService;

	@RequestMapping(value = "/trackingKeySetController/getTrackingKeySetList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<TrackingKeySetDto> getTrackingKeySetList() throws Exception {
		logger.info("TrackingKeySetController -> getTrackingKeySetList");
		List<TrackingKeySetDto> trackingKeySetDtos = trackingKeySetService.getTrackingKeySetList();
		return trackingKeySetDtos;
	}

	@RequestMapping(value = "/trackingKeySetController/saveOrUpdateTrackingKeySet", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	TrackingKeySetDto saveOrUpdateTrackingKeySet(@RequestBody TrackingKeySetDto trackingKeySetDto) throws Exception {
		logger.info("TrackingKeySetController -> saveOrUpdateTrackingKeySet");
		try {
			trackingKeySetDto = encodeClass(TrackingKeySetDto.class, trackingKeySetDto);
			trackingKeySetDto = this.trackingKeySetService.saveOrUpdateTrackingKeySet(trackingKeySetDto);
			trackingKeySetDto.setSuccess(true);
			return trackingKeySetDto;
		} catch (Exception e) {
			throw e;
		}
	}

	@RequestMapping(value = "/trackingKeySetController/getCurrentTrackingKeySetDetailByTrackingKeySetId", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<TrackingKeySetDto> getCurrentTrackingKeySetDetailByTrackingKeySetId(final Integer trackingKeySetId) throws Exception {
		logger.info("TrackingKeySetController -> getCurrentTrackingKeySetDetailByTrackingKeySetId");
		List<TrackingKeySetDto> currentTrackingKeySetDtos = trackingKeySetService.getCurrentTrackingKeySetDetailByTrackingKeySetId(trackingKeySetId);
		return currentTrackingKeySetDtos;
	}

	@RequestMapping(value = "/trackingKeySetController/getTrackingKeySetComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<TrackingKeySetComboDto> getTrackingKeySetComboList() throws Exception {
		logger.info("TrackingKeySetController -> getTrackingKeySetComboList");
		List<TrackingKeySetComboDto> trackingKeySetComboList = new ArrayList<TrackingKeySetComboDto>();
		try {
			trackingKeySetComboList = this.trackingKeySetService.getTrackingKeySetComboList();
		} catch (Exception e) {
			throw e;
		}
		return trackingKeySetComboList;
	}

	public void setTrackingKeySetService(TrackingKeySetService trackingKeySetService) {
		this.trackingKeySetService = trackingKeySetService;
	}

}
