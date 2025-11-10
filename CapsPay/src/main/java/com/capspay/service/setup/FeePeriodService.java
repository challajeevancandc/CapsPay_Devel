package com.capspay.service.setup;

import com.capspay.dto.setup.FeePeriodDto;

import java.util.List;

/**
 * Service interface for FeePeriod operations
 *
 * @author CAPSPay
 */
public interface FeePeriodService {

	/**
	 * Create a new fee period
	 * Validates date ranges and checks for overlaps
	 *
	 * @param feePeriodDto FeePeriodDto
	 * @return Created FeePeriodDto
	 * @throws IllegalArgumentException if validation fails
	 */
	FeePeriodDto createFeePeriod(FeePeriodDto feePeriodDto);

	/**
	 * Update an existing fee period
	 * Validates date ranges and checks for overlaps
	 *
	 * @param feePeriodDto FeePeriodDto
	 * @return Updated FeePeriodDto
	 * @throws IllegalArgumentException if validation fails
	 * @throws IllegalStateException if concurrency conflict or updating deleted record
	 */
	FeePeriodDto updateFeePeriod(FeePeriodDto feePeriodDto);

	/**
	 * Soft delete a fee period by ID
	 *
	 * @param feePeriodId Fee period ID
	 * @throws IllegalArgumentException if fee period not found
	 * @throws IllegalStateException if already deleted
	 */
	void deleteFeePeriod(Integer feePeriodId);

	/**
	 * Get all active fee periods with optional year filter
	 *
	 * @param year Year to filter by (null returns all active periods)
	 * @return List of FeePeriodDto
	 */
	List<FeePeriodDto> getFeePeriodList(Integer year);

	/**
	 * Get distinct years from start dates of all active fee periods
	 *
	 * @return List of distinct years in descending order
	 */
	List<Integer> getDistinctYears();
}

