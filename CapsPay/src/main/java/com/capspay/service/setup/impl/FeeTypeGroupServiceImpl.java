package com.capspay.service.setup.impl;

import com.capspay.dao.setup.FeeTypeGroupDao;
import com.capspay.dto.setup.FeeTypeGroupDto;
import com.capspay.dto.setup.SyncFeeTypeGroupsRequest;
import com.capspay.mapper.setup.FeeTypeGroupMapper;
import com.capspay.model.setup.FeeType;
import com.capspay.model.setup.FeeTypeGroup;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.FeeTypeGroupService;
import org.apache.commons.collections4.CollectionUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.Collections;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.function.Function;
import java.util.stream.Collectors;

/**
 * Service implementation for FeeTypeGroup operations
 *
 * @author CAPSPay
 */
@Service(value = "feeTypeGroupService")
@Transactional
public class FeeTypeGroupServiceImpl extends ConcurrencyControllServiceUtility implements FeeTypeGroupService {

	private static final Logger logger = LoggerFactory.getLogger(FeeTypeGroupServiceImpl.class);

	private final FeeTypeGroupDao feeTypeGroupDao;
	private final FeeTypeGroupMapper feeTypeGroupMapper;

	/**
	 * Constructor-based injection
	 *
	 * @param feeTypeGroupDao FeeTypeGroupDao
	 * @param feeTypeGroupMapper FeeTypeGroupMapper
	 */
	public FeeTypeGroupServiceImpl(FeeTypeGroupDao feeTypeGroupDao, FeeTypeGroupMapper feeTypeGroupMapper) {
		this.feeTypeGroupDao = feeTypeGroupDao;
		this.feeTypeGroupMapper = feeTypeGroupMapper;
	}

	/**
	 * Get list of fee type groups
	 */
	@Override
	@Transactional(readOnly = true)
	public List<FeeTypeGroupDto> getFeeTypeGroupList() {
		logger.info("FeeTypeGroupServiceImpl -> getFeeTypeGroupList");

		List<FeeTypeGroup> feeTypeGroups = feeTypeGroupDao.findAllFeeTypeGroups();

		if (feeTypeGroups.isEmpty()) {
			return Collections.emptyList();
		}

		// Map entities to DTOs
		List<FeeTypeGroupDto> dtos = feeTypeGroups.stream()
			.map(feeTypeGroupMapper::toDto)
			.collect(Collectors.toList());

		// Enrich DTOs with feeType and description information
		enrichDtosWithFeeTypeInfo(dtos);

		return dtos;
	}

	/**
	 * Enrich DTOs with feeType and description from FeeType entities
	 * Uses batch fetching to avoid N+1 queries
	 *
	 * @param dtos List of FeeTypeGroupDto to enrich
	 */
	private void enrichDtosWithFeeTypeInfo(List<FeeTypeGroupDto> dtos) {
		if (dtos == null || dtos.isEmpty()) {
			return;
		}

		// Collect all unique fee type IDs
		List<Integer> feeTypeIds = dtos.stream()
			.map(FeeTypeGroupDto::getFeeTypeId)
			.filter(Objects::nonNull)
			.distinct()
			.collect(Collectors.toList());

		if (feeTypeIds.isEmpty()) {
			return;
		}

		// Batch fetch all FeeType entities to avoid N+1 queries
		Map<Integer, FeeType> feeTypeMap = feeTypeGroupDao.findFeeTypesByIds(feeTypeIds).stream()
			.collect(Collectors.toMap(FeeType::getFeeTypeId, Function.identity()));

		// Populate FeeType details in each DTO
		dtos.forEach(dto -> {
			if (dto.getFeeTypeId() != null) {
				FeeType feeType = feeTypeMap.get(dto.getFeeTypeId());
				if (feeType != null) {
					dto.setFeeType(feeType.getFeeType());
					dto.setDescription(feeType.getDescription());
				}
			}
		});
	}

	/**
	 * Get fee types not associated to any fee type group
	 *
	 * @param feeTypeGroupId Current fee type group id (optional, to exclude from results)
	 * @return List of available fee type groups
	 */
	@Override
	@Transactional(readOnly = true)
	public List<FeeTypeGroupDto> getFeesNotAssociatedToFeeTypeGroup(Integer feeTypeGroupId) {
		logger.info("FeeTypeGroupServiceImpl -> getFeesNotAssociatedToFeeTypeGroup feeTypeGroupId: {}", feeTypeGroupId);

		List<FeeType> unassociatedFeeTypes = feeTypeGroupDao.findFeeTypesNotInGroup(feeTypeGroupId);

		// Convert FeeType entities to FeeTypeGroupDto using mapper
		return unassociatedFeeTypes.stream()
			.map(feeTypeGroupMapper::feeTypeToDtoForUnassociated)
			.collect(Collectors.toList());
	}

	/**
	 * Synchronize fee type groups based on provided list of fee type IDs
	 * - Creates new fee type groups for fee types not yet grouped
	 * - Restores (undeletes) existing fee type groups that were soft-deleted
	 * - Soft-deletes fee type groups not included in the provided list
	 * Performance optimized with bulk operations to avoid N+1 queries
	 * @param request SyncFeeTypeGroupsRequest containing fee type IDs and user ID for audit
	 * @return List of synchronized fee type groups with feeType and description
	 */
	@Override
	public List<FeeTypeGroupDto> syncFeeTypeGroups(SyncFeeTypeGroupsRequest request) {
		List<Integer> feeTypeIds = request.getFeeTypeIds();
		Integer userId = request.getUserId();

		logger.info("FeeTypeGroupServiceImpl -> syncFeeTypeGroups with {} fee types by user: {}",
			feeTypeIds != null ? feeTypeIds.size() : 0, userId);

		// Normalize input: remove nulls, invalid IDs, and duplicates
		Set<Integer> requestedFeeTypeIds = CollectionUtils.emptyIfNull(feeTypeIds).stream()
			.filter(id -> id != null && id > 0)
			.collect(Collectors.toSet());

		// Bulk validate that all fee types exist
		List<Integer> existingFeeTypeIds = feeTypeGroupDao.findExistingFeeTypeIds(
			new ArrayList<>(requestedFeeTypeIds));

		Set<Integer> validFeeTypeIds = new HashSet<>(existingFeeTypeIds);
		Set<Integer> invalidFeeTypeIds = requestedFeeTypeIds.stream()
			.filter(id -> !validFeeTypeIds.contains(id))
			.collect(Collectors.toSet());

		if (!invalidFeeTypeIds.isEmpty()) {
			logger.warn("Invalid/inactive fee type IDs found and skipped: {}", invalidFeeTypeIds);
		}

		// Bulk fetch existing groups for all valid fee types
		List<FeeTypeGroup> existingGroups = feeTypeGroupDao.findByFeeTypeIds(
			new ArrayList<>(validFeeTypeIds));

		// Process existing groups (restore if soft-deleted, or keep active)
		List<FeeTypeGroupDto> result = existingGroups.stream()
			.map(group -> processExistingGroup(group, userId))
			.collect(Collectors.toList());
		Set<Integer> processedFeeTypeIds = result.stream().map(FeeTypeGroupDto::getFeeTypeId).collect(Collectors.toSet());

		// Create new groups for fee types that don't have groups yet
		validFeeTypeIds.stream()
			.filter(feeTypeId -> !processedFeeTypeIds.contains(feeTypeId))
			.map(feeTypeId -> createNewFeeTypeGroup(feeTypeId, userId))
			.map(feeTypeGroupMapper::toDto)
			.forEach(result::add);

		// Bulk soft-delete groups not in the request
		// When validFeeTypeIds is empty, this naturally soft-deletes all active groups
		softDeleteGroupsNotInSet(validFeeTypeIds, userId);

		// Enrich all DTOs with feeType and description information
		enrichDtosWithFeeTypeInfo(result);

		logger.info("Sync completed: {} fee type groups active", result.size());
		return result;
	}



	/**
	 * Soft-delete fee type groups whose feeTypeId is not in the provided set
	 * Uses bulk operation for better performance while tracking audit information
	 *
	 * @param requestedFeeTypeIds Set of fee type IDs to keep
	 * @param userId User ID for audit field (updateUser)
	 */
	private void softDeleteGroupsNotInSet(Set<Integer> requestedFeeTypeIds, Integer userId) {
		List<Integer> groupIdsToDelete = feeTypeGroupDao.findAllActive().stream()
			.filter(group -> group.getFeeTypeId() == null
				|| !requestedFeeTypeIds.contains(group.getFeeTypeId()))
			.map(FeeTypeGroup::getFeeTypeGroupId)
			.collect(Collectors.toList());

		if (!groupIdsToDelete.isEmpty()) {
			int deleted = feeTypeGroupDao.bulkSoftDelete(groupIdsToDelete, userId);
			logger.debug("Bulk soft-deleted {} fee type groups not in request by user {}", deleted, userId);
		}
	}

	/**
	 * Process an existing fee type group - restore if soft-deleted, or return as-is if active
	 *
	 * @param existingGroup Existing FeeTypeGroup (may be soft-deleted or active)
	 * @param userId User ID for audit field (updateUser)
	 * @return FeeTypeGroupDto
	 */
	private FeeTypeGroupDto processExistingGroup(FeeTypeGroup existingGroup, Integer userId) {
		if (existingGroup.getDeleted() == 1) {
			// Restore soft-deleted group
			logger.debug("Restoring FeeTypeGroup ID: {} for feeTypeId: {}",
				existingGroup.getFeeTypeGroupId(), existingGroup.getFeeTypeId());
			existingGroup.setDeleted(0);
			existingGroup.setUpdateUser(userId);
			FeeTypeGroup restored = feeTypeGroupDao.saveOrUpdateFeeTypeGroup(existingGroup);
			return feeTypeGroupMapper.toDto(restored);
		} else {
			// Already active
			logger.debug("FeeTypeGroup already active for feeTypeId: {}", existingGroup.getFeeTypeId());
			return feeTypeGroupMapper.toDto(existingGroup);
		}
	}

	/**
	 * Create a new FeeTypeGroup entity for the given fee type ID
	 * Note: feeTypeId is pre-validated by caller (syncFeeTypeGroups)
	 *
	 * @param feeTypeId Fee type ID (guaranteed to be non-null, > 0, and existing)
	 * @param userId User ID for audit field (createUser)
	 * @return Created FeeTypeGroup entity
	 */
	private FeeTypeGroup createNewFeeTypeGroup(Integer feeTypeId, Integer userId) {
		FeeTypeGroup feeTypeGroup = new FeeTypeGroup();
		feeTypeGroup.setFeeTypeId(feeTypeId);
		feeTypeGroup.setCreateUser(userId);
		feeTypeGroup.setUpdateUser(userId);
		return feeTypeGroupDao.saveOrUpdateFeeTypeGroup(feeTypeGroup);
	}

    @Override
    @Transactional(readOnly = true)
    public FeeTypeGroupDto getFeeTypeGroupByFeeTypeId(Integer feeTypeId) {
        logger.info("FeeTypeGroupServiceImpl -> getFeeTypeGroupByFeeTypeId feeTypeId: {}", feeTypeId);

        FeeTypeGroup feeTypeGroup = feeTypeGroupDao.findByFeeType(feeTypeId);
        if (feeTypeGroup == null) {
            return null;
        }

        FeeTypeGroupDto dto = feeTypeGroupMapper.toDto(feeTypeGroup);

        // Enrich DTO with feeType and description information
        enrichDtosWithFeeTypeInfo(Collections.singletonList(dto));

        return dto;
    }
}

