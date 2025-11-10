package com.capspay.validator.setup;

import com.capspay.dao.setup.FeePeriodDao;
import com.capspay.dto.setup.FeePeriodDto;
import com.capspay.model.setup.FeePeriod;
import org.springframework.stereotype.Component;
import org.springframework.validation.Errors;
import org.springframework.validation.Validator;
import org.springframework.validation.beanvalidation.LocalValidatorFactoryBean;

import javax.validation.ConstraintViolation;
import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;

/**
 * Spring Validator for FeePeriod business rules
 * Combines JSR-303 Bean Validation with custom business validation
 * Implements Spring's Validator interface for better integration
 * Separated from service layer for better testability and reusability
 *
 * @author CAPSPay
 */
@Component
public class FeePeriodValidator implements Validator {

	private final FeePeriodDao feePeriodDao;
	private final javax.validation.Validator javaxValidator;

	/**
	 * Constructor-based injection
	 *
	 * @param feePeriodDao FeePeriodDao
	 */
	public FeePeriodValidator(FeePeriodDao feePeriodDao) {
		this.feePeriodDao = feePeriodDao;

		// Initialize JSR-303 Bean Validator
		LocalValidatorFactoryBean factory = new LocalValidatorFactoryBean();
		factory.afterPropertiesSet();
		this.javaxValidator = factory;
	}

	/**
	 * Check if this validator supports the given class
	 */
	@Override
	public boolean supports(Class<?> clazz) {
		return FeePeriodDto.class.equals(clazz);
	}

	/**
	 * Validate the target object and populate errors
	 * First runs JSR-303 Bean Validation, then custom business rules
	 */
	@Override
	public void validate(Object target, Errors errors) {
		validateWithExclusion(target, null, errors);
	}

	/**
	 * Validate for create operation
	 *
	 * @param feePeriodDto FeePeriodDto to validate
	 * @param errors Errors object to collect validation errors
	 */
	public void validateForCreate(FeePeriodDto feePeriodDto, Errors errors) {
		validateWithExclusion(feePeriodDto, null, errors);
	}

	/**
	 * Validate for update operation
	 *
	 * @param feePeriodDto FeePeriodDto to validate
	 * @param existingFeePeriodId ID of the fee period being updated (excluded from overlap check)
	 * @param errors Errors object to collect validation errors
	 */
	public void validateForUpdate(FeePeriodDto feePeriodDto, Integer existingFeePeriodId, Errors errors) {
		validateWithExclusion(feePeriodDto, existingFeePeriodId, errors);
	}

	/**
	 * Core validation logic with optional exclusion for overlap checking
	 * Consolidates validation flow to eliminate code duplication
	 * Uses sequential validation pattern for easy extensibility
	 *
	 * @param target Target object to validate
	 * @param excludeFeePeriodId Fee period ID to exclude from overlap check (null for new records)
	 * @param errors Errors object to collect validation errors
	 */
	private void validateWithExclusion(Object target, Integer excludeFeePeriodId, Errors errors) {
		FeePeriodDto feePeriodDto = (FeePeriodDto) target;

		// Step 1: Run JSR-303 Bean Validation (@NotNull, etc.)
		validateBean(feePeriodDto, errors);

		// Early exit if basic field validation fails
		if (errors.hasFieldErrors()) {
			return;
		}

		// Step 2: Validate date range logic
		validateDateRange(feePeriodDto, errors);

		// Early exit if date range is invalid
		if (errors.hasErrors()) {
			return;
		}

		// Step 3: Validate no overlap with other periods
		validateNoOverlap(feePeriodDto, excludeFeePeriodId, errors);

	}

	/**
	 * Validate using JSR-303 Bean Validation annotations
	 * Processes @NotNull, @Size, @Pattern, etc. annotations on the DTO
	 *
	 * @param feePeriodDto FeePeriodDto to validate
	 * @param errors Errors object to collect validation errors
	 */
	private void validateBean(FeePeriodDto feePeriodDto, Errors errors) {
		Set<ConstraintViolation<FeePeriodDto>> violations = javaxValidator.validate(feePeriodDto);

		for (ConstraintViolation<FeePeriodDto> violation : violations) {
			String propertyPath = violation.getPropertyPath().toString();
			String message = violation.getMessage();
			errors.rejectValue(propertyPath, "validation.constraint", message);
		}
	}

	/**
	 * Validate that start date is not after end date
	 *
	 * @param feePeriodDto FeePeriodDto to validate
	 * @param errors Errors object to collect validation errors
	 */
	private void validateDateRange(FeePeriodDto feePeriodDto, Errors errors) {
		if (feePeriodDto.getStartDate() != null && feePeriodDto.getEndDate() != null) {
			if (feePeriodDto.getStartDate().after(feePeriodDto.getEndDate())) {
				errors.rejectValue("startDate", "date.range.invalid",
					"Start date cannot be greater than end date");
			}
		}
	}

	/**
	 * Validate that date range does not overlap with existing periods
	 *
	 * @param feePeriodDto FeePeriodDto to validate
	 * @param excludeFeePeriodId Fee period ID to exclude from overlap check (null for new records)
	 * @param errors Errors object to collect validation errors
	 */
	private void validateNoOverlap(FeePeriodDto feePeriodDto, Integer excludeFeePeriodId, Errors errors) {
		if (feePeriodDto.getStartDate() != null && feePeriodDto.getEndDate() != null) {
			List<FeePeriod> overlappingPeriods = feePeriodDao.findOverlappingPeriods(
				feePeriodDto.getStartDate(),
				feePeriodDto.getEndDate(),
				excludeFeePeriodId
			);

			if (!overlappingPeriods.isEmpty()) {
				String errorMessage = overlappingPeriods.stream()
					.map(fp -> String.format("Fee period (ID: %d) from %tF to %tF",
						fp.getFeePeriodId(),
						fp.getStartDate(),
						fp.getEndDate()))
					.collect(Collectors.joining(", "));

				errors.reject("date.range.overlap",
					"Date range overlaps with existing fee periods: " + errorMessage);
			}
		}
	}
}

