package com.capspay.service.setup.impl;

import com.capspay.dao.setup.FeePeriodDao;
import com.capspay.dto.setup.FeePeriodDto;
import com.capspay.mapper.setup.FeePeriodMapper;
import com.capspay.model.setup.FeePeriod;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.FeePeriodService;
import com.capspay.validator.setup.FeePeriodValidator;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.context.support.DefaultMessageSourceResolvable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.validation.BeanPropertyBindingResult;
import org.springframework.validation.Errors;

import java.math.BigDecimal;
import java.util.Date;
import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

/**
 * Service implementation for FeePeriod operations
 * Business logic delegated to Spring Validator for better testability and standards compliance
 *
 * @author CAPSPay
 */
@Service(value = "feePeriodService")
@Transactional
public class FeePeriodServiceImpl extends ConcurrencyControllServiceUtility implements FeePeriodService {

    private static final Logger logger = LoggerFactory.getLogger(FeePeriodServiceImpl.class);

    private final FeePeriodDao feePeriodDao;
    private final FeePeriodMapper feePeriodMapper;
    private final FeePeriodValidator feePeriodValidator;

    /**
     * Constructor-based injection
     *
     * @param feePeriodDao       FeePeriodDao
     * @param feePeriodMapper    FeePeriodMapper
     * @param feePeriodValidator FeePeriodValidator
     */
    public FeePeriodServiceImpl(FeePeriodDao feePeriodDao, FeePeriodMapper feePeriodMapper, FeePeriodValidator feePeriodValidator) {
        this.feePeriodDao = feePeriodDao;
        this.feePeriodMapper = feePeriodMapper;
        this.feePeriodValidator = feePeriodValidator;
    }

    /**
     * Create a new fee period with validation
     */
    @Override
    public FeePeriodDto createFeePeriod(FeePeriodDto feePeriodDto) {
        logger.info("FeePeriodServiceImpl -> createFeePeriod");

        // Validate the fee period using Spring Validator
        Errors errors = new BeanPropertyBindingResult(feePeriodDto, "feePeriodDto");
        feePeriodValidator.validateForCreate(feePeriodDto, errors);

        if (errors.hasErrors()) {
            String errorMessage = formatValidationErrors(errors);
            logger.warn("Validation failed for createFeePeriod: {}", errorMessage);
            throw new IllegalArgumentException(errorMessage);
        }

        // Convert DTO to entity
        FeePeriod feePeriod = feePeriodMapper.toEntity(feePeriodDto);

        // Save the entity
        feePeriod = feePeriodDao.saveOrUpdateFeePeriod(feePeriod);

        // Convert back to DTO and return
        return feePeriodMapper.toDto(feePeriod);
    }

    /**
     * Update an existing fee period with validation
     */
    @Override
    public FeePeriodDto updateFeePeriod(FeePeriodDto feePeriodDto) {
        logger.info("FeePeriodServiceImpl -> updateFeePeriod feePeriodId: {}", feePeriodDto.getFeePeriodId());

        // Verify the fee period exists
        FeePeriod existingFeePeriod = Optional.ofNullable(feePeriodDao.findById(feePeriodDto.getFeePeriodId()))
                .orElseThrow(() -> new IllegalArgumentException("Fee period not found with ID: " + feePeriodDto.getFeePeriodId()));

        // Check if deleted
        if (existingFeePeriod.getDeleted() == 1) {
            throw new IllegalStateException("Cannot update a deleted fee period");
        }

        // Validate the fee period using Spring Validator
        Errors errors = new BeanPropertyBindingResult(feePeriodDto, "feePeriodDto");
        feePeriodValidator.validateForUpdate(feePeriodDto, feePeriodDto.getFeePeriodId(), errors);

        if (errors.hasErrors()) {
            String errorMessage = formatValidationErrors(errors);
            logger.warn("Validation failed for updateFeePeriod ID {}: {}", feePeriodDto.getFeePeriodId(), errorMessage);
            throw new IllegalArgumentException(errorMessage);
        }

        // Check concurrency control
        if (existingFeePeriod.getUpdateCount() != null && feePeriodDto.getUpdateCount() != null
                && !existingFeePeriod.getUpdateCount().equals(feePeriodDto.getUpdateCount())) {
            throw new IllegalStateException("Fee period has been modified by another user. Please refresh and try again.");
        }

        // Update the entity
        feePeriodMapper.updateEntityFromDto(feePeriodDto, existingFeePeriod);

        // Save the entity
        existingFeePeriod = feePeriodDao.saveOrUpdateFeePeriod(existingFeePeriod);

        // Convert back to DTO and return
        return feePeriodMapper.toDto(existingFeePeriod);
    }

    /**
     * Soft delete a fee period
     */
    @Override
    public void deleteFeePeriod(Integer feePeriodId) {
        logger.info("FeePeriodServiceImpl -> deleteFeePeriod feePeriodId: {}", feePeriodId);

        // Verify the fee period exists
        FeePeriod existingFeePeriod = Optional.ofNullable(feePeriodDao.findById(feePeriodId))
                .orElseThrow(() -> new IllegalArgumentException("Fee period not found with ID: " + feePeriodId));

        // Check if already deleted
        if (existingFeePeriod.getDeleted() == 1) {
            logger.warn("Fee period {} is already deleted", feePeriodId);
            throw new IllegalStateException("Fee period is already deleted");
        }

        // Soft delete
        feePeriodDao.deleteFeePeriod(feePeriodId);
    }

    /**
     * Get all active fee periods with optional year filter
     *
     * @param year Year to filter by (null returns all active periods)
     * @return List of FeePeriodDto
     */
    @Override
    @Transactional(readOnly = true)
    public List<FeePeriodDto> getFeePeriodList(Integer year) {
        logger.info("FeePeriodServiceImpl -> getFeePeriodList year: {}", year);

        List<FeePeriod> feePeriods = (year != null)
                ? feePeriodDao.findAllActiveByYear(year)
                : feePeriodDao.findAllActive();

        return feePeriods.stream()
                .map(feePeriodMapper::toDto)
                .collect(Collectors.toList());
    }

    /**
     * Get distinct years from start dates of all active fee periods
     *
     * @return List of distinct years in descending order
     */
    @Override
    @Transactional(readOnly = true)
    public List<Integer> getDistinctYears() {
        logger.info("FeePeriodServiceImpl -> getDistinctYears");
        return feePeriodDao.findDistinctYears();
    }

    /**
     * Get fee period for a given date
     * Finds the fee period where the given date falls between start and end dates
     *
     * @param date Date to check
     * @return Optional containing the fee period DTO if found, empty Optional otherwise
     * @throws IllegalArgumentException if date is null
     */
    @Override
    @Transactional(readOnly = true)
    public Optional<FeePeriodDto> getFeePeriodByDate(Date date) {
        logger.info("FeePeriodServiceImpl -> getFeePeriodByDate date: {}", date);

        if (date == null) {
            logger.warn("Date parameter is null");
            throw new IllegalArgumentException("Date cannot be null");
        }

        FeePeriod feePeriod = feePeriodDao.findByDate(date);

        if (feePeriod == null) {
            logger.info("No fee period found for date: {}", date);
            return Optional.empty();
        }

        return Optional.ofNullable(feePeriodMapper.toDto(feePeriod));
    }

    /**
     * Format validation errors into a readable message
     *
     * @param errors Errors object containing validation errors
     * @return Formatted error message
     */
    private String formatValidationErrors(Errors errors) {
        return errors.getAllErrors().stream()
                .map(DefaultMessageSourceResolvable::getDefaultMessage)
                .collect(Collectors.joining("; "));
    }
}

