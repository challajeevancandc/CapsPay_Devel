package com.capspay.dao.setup;

import java.util.List;

import com.capspay.model.setup.FeeTypeGroup;
import com.capspay.model.setup.FeeType;

/**
 * DAO interface for FeeTypeGroup operations
 * DAOs should only return entities, not DTOs (Separation of Concerns)
 *
 * @author CAPSPay
 */
public interface FeeTypeGroupDao {

	/**
	 * Get list of fee type groups
	 *
	 * @return List of FeeTypeGroup entities
	 */
	List<FeeTypeGroup> findAllFeeTypeGroups();

	/**
	 * Find fee type entity by ID
	 *
	 * @param feeTypeId Fee type ID
	 * @return FeeType entity or null if not found
	 */
	FeeTypeGroup findByFeeType(Integer feeTypeId);

	/**
	 * Find multiple fee type entities by their IDs
	 *
	 * @param feeTypeIds List of fee type IDs
	 * @return List of FeeType entities
	 */
	List<FeeType> findFeeTypesByIds(List<Integer> feeTypeIds);

	/**
	 * Save or update fee type group entity
	 *
	 * @param feeTypeGroup FeeTypeGroup entity
	 * @return Saved/updated FeeTypeGroup
	 */
	FeeTypeGroup saveOrUpdateFeeTypeGroup(FeeTypeGroup feeTypeGroup);

	/**
	 * Get fee types not associated to any fee type group
	 *
	 * @param feeTypeGroupId Fee type group id (optional, to exclude current group's fee type)
	 * @return List of FeeType entities that are not associated
	 */
	List<FeeType> findFeeTypesNotInGroup(Integer feeTypeGroupId);

	/**
	 * Get all non-deleted fee type groups
	 *
	 * @return List of FeeTypeGroup entities
	 */
	List<FeeTypeGroup> findAllActive();

	/**
	 * Find fee type groups by multiple fee type IDs (including soft-deleted)
	 *
	 * @param feeTypeIds List of fee type IDs
	 * @return List of FeeTypeGroup entities
	 */
	List<FeeTypeGroup> findByFeeTypeIds(List<Integer> feeTypeIds);

	/**
	 * Bulk soft-delete fee type groups by their IDs
	 *
	 * @param groupIds List of fee type group IDs to soft-delete
	 * @param userId User ID for audit field (updateUser)
	 * @return Number of rows affected
	 */
	int bulkSoftDelete(List<Integer> groupIds, Integer userId);

	/**
	 * Validate if fee types exist
	 *
	 * @param feeTypeIds List of fee type IDs to validate
	 * @return List of existing fee type IDs
	 */
	List<Integer> findExistingFeeTypeIds(List<Integer> feeTypeIds);
}

