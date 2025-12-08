package com.capspay.service.setup;

import com.capspay.dto.setup.FeePeriodDto;

import java.util.Date;
import java.util.List;
import java.util.Optional;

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

	/**
	 * Get fee period for a given date
	 * Finds the fee period where the given date falls between start and end dates
	 *
	 * @param date Date to check
	 * @return Optional containing the fee period DTO if found, empty Optional otherwise
	 * @throws IllegalArgumentException if date is null
	 */
	Optional<FeePeriodDto> getFeePeriodByDate(Date date);
}

