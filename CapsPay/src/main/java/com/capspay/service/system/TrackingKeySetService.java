package com.capspay.service.system;

import java.util.List;

import com.capspay.dto.combo.TrackingKeySetComboDto;
import com.capspay.dto.system.TrackingKeySetDto;

public interface TrackingKeySetService {

	List<TrackingKeySetDto> getTrackingKeySetList() throws Exception;

	TrackingKeySetDto saveOrUpdateTrackingKeySet(TrackingKeySetDto trackingKeySetDto) throws Exception;

	List<TrackingKeySetDto> getCurrentTrackingKeySetDetailByTrackingKeySetId(Integer trackingKeySetId) throws Exception;

	List<TrackingKeySetComboDto> getTrackingKeySetComboList() throws Exception;
}
