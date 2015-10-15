package com.capspay.dao.system;

import java.util.List;

import com.capspay.dto.combo.TrackingKeySetComboDto;
import com.capspay.model.system.TrackingKeySet;

public interface TrackingKeySetDao {

	List<TrackingKeySet> getTrackingKeySetList();

	TrackingKeySet saveOrUpdateTrackingKeySet(TrackingKeySet trackingKeySet);
	
	List<TrackingKeySet> getCurrentTrackingKeySetDetailByTrackingKeySetId(Long trackingKeySetId);
	
	List<TrackingKeySetComboDto> getTrackingKeySetComboList();
}
