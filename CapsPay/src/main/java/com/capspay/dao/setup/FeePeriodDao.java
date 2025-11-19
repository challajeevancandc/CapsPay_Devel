package com.capspay.dao.setup;

import com.capspay.model.setup.FeePeriod;

import java.util.Date;
import java.util.List;

/**
 * DAO interface for FeePeriod operations
 *
 * @author CAPSPay
 */
public interface FeePeriodDao {

    /**
     * Save or update fee period entity
     *
     * @param feePeriod FeePeriod entity
     * @return Saved/updated FeePeriod
     */
    FeePeriod saveOrUpdateFeePeriod(FeePeriod feePeriod);

    /**
     * Find fee period by ID
     *
     * @param feePeriodId Fee period ID
     * @return FeePeriod entity or null if not found
     */
    FeePeriod findById(Integer feePeriodId);

    /**
     * Soft delete fee period by ID
     *
     * @param feePeriodId Fee period ID
     */
    void deleteFeePeriod(Integer feePeriodId);

    /**
     * Get all non-deleted fee periods
     *
     * @return List of FeePeriod entities
     */
    List<FeePeriod> findAllActive();

    /**
     * Get all non-deleted fee periods filtered by year
     *
     * @param year Year to filter by
     * @return List of FeePeriod entities
     */
    List<FeePeriod> findAllActiveByYear(Integer year);

    /**
     * Find overlapping fee periods (excluding the current fee period if updating)
     * Used for validation to prevent date overlaps
     *
     * @param startDate          Start date
     * @param endDate            End date
     * @param excludeFeePeriodId Fee period ID to exclude (null for new records)
     * @return List of overlapping FeePeriod entities
     */
    List<FeePeriod> findOverlappingPeriods(Date startDate, Date endDate, Integer excludeFeePeriodId);

    /**
     * Get distinct years from start dates of all active fee periods
     *
     * @return List of distinct years in descending order
     */
    List<Integer> findDistinctYears();

    /**
     * Find fee period by date - returns period where date falls between start and end dates
     *
     * @param date Date to check
     * @return FeePeriod entity or null if no period found for the given date
     */
    FeePeriod findByDate(Date date);
}
