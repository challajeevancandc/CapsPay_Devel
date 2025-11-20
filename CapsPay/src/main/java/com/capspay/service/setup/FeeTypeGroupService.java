package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.FeeTypeGroupDto;
import com.capspay.dto.setup.SyncFeeTypeGroupsRequest;

/**
 * Service interface for FeeTypeGroup operations
 *
 * @author CAPSPay
 */
public interface FeeTypeGroupService {

	/**
	 * Get list of fee type groups
	 *
	 * @return List of FeeTypeGroupDto
	 */
	List<FeeTypeGroupDto> getFeeTypeGroupList();

	/**
	 * Get fee types not associated to any fee type group
	 *
	 * @param feeTypeGroupId Fee type group id (optional, to exclude current group's fee type)
	 * @return List of available fee type groups
	 */
	List<FeeTypeGroupDto> getFeesNotAssociatedToFeeTypeGroup(Integer feeTypeGroupId);

	/**
	 * Synchronize fee type groups based on provided list of fee type IDs
	 * - Creates new fee type groups for fee types not yet grouped
	 * - Restores (undeletes) existing fee type groups that were soft-deleted
	 * - Soft-deletes fee type groups not included in the provided list
	 *
	 * @param request SyncFeeTypeGroupsRequest containing fee type IDs and user ID for audit
	 * @return List of synchronized FeeTypeGroupDto
	 */
	List<FeeTypeGroupDto> syncFeeTypeGroups(SyncFeeTypeGroupsRequest request);

    FeeTypeGroupDto getFeeTypeGroupByFeeTypeId(Integer feeTypeId);
}

