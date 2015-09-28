package com.capspay.service.system;

import java.util.List;

import com.capspay.dto.system.TrackingKeySetDto;

public interface TrackingKeySetService {

	List<TrackingKeySetDto> getTrackingKeySetList();

	TrackingKeySetDto saveOrUpdateTrackingKeySet(TrackingKeySetDto trackingKeySetDto);
	
	List<TrackingKeySetDto> getCurrentTrackingKeySetDetailByTrackingKeySetId(Long trackingKeySetId);
}
