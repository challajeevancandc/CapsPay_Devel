package com.capspay.dao.system;

import java.util.List;

import com.capspay.dto.combo.TrackingKeySetComboDto;
import com.capspay.dto.system.TrackingKeySetDto;
import com.capspay.model.system.TrackingKeySet;

public interface TrackingKeySetDao {

	List<TrackingKeySetDto> getTrackingKeySetList();

	TrackingKeySet saveOrUpdateTrackingKeySet(TrackingKeySet trackingKeySet);

	List<TrackingKeySetDto> getCurrentTrackingKeySetDetailByTrackingKeySetId(Integer trackingKeySetId);

	List<TrackingKeySetComboDto> getTrackingKeySetComboList();

	TrackingKeySetDto getTrackingKeySetByBatchId(Long batchId);
}
