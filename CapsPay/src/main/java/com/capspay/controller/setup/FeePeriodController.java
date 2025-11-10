package com.capspay.controller.setup;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.common.ApiResponse;
import com.capspay.dto.setup.FeePeriodDto;
import com.capspay.service.setup.FeePeriodService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

/**
 * REST Controller for FeePeriod operations
 *
 * @author CAPSPay
 */
@RestController
@RequestMapping("/feePeriodController")
public class FeePeriodController extends ErrorHandlingController {

    private static final Logger logger = LoggerFactory.getLogger(FeePeriodController.class);

    private final FeePeriodService feePeriodService;

    /**
     * Constructor-based injection
     *
     * @param feePeriodService FeePeriodService
     */
    public FeePeriodController(FeePeriodService feePeriodService) {
        this.feePeriodService = feePeriodService;
    }

    /**
     * Get list of all active fee periods with optional year filter
     *
     * @param year Optional year filter (null returns all active periods)
     * @return ApiResponse with list of fee periods
     */
    @RequestMapping(value = "/getFeePeriodList", method = RequestMethod.GET, headers = "Accept=application/json")
    public @ResponseBody ApiResponse<List<FeePeriodDto>> getFeePeriodList(
            @RequestParam(required = false) Integer year) {
        logger.info("FeePeriodController -> getFeePeriodList year: {}", year);

        ApiResponse<List<FeePeriodDto>> response = new ApiResponse<>();

        try {
            List<FeePeriodDto> feePeriodList = feePeriodService.getFeePeriodList(year);
            response.setSuccess(true);
            response.setMessage("Fee periods retrieved successfully");
            response.setData(feePeriodList);
        } catch (Exception e) {
            logger.error("Error retrieving fee periods: {}", e.getMessage(), e);
            response.setSuccess(false);
            response.setMessage("Error retrieving fee periods: " + e.getMessage());
        }

        return response;
    }

    /**
     * Get distinct years from start dates of all active fee periods
     *
     * @return ApiResponse with list of distinct years
     */
    @RequestMapping(value = "/getDistinctYears", method = RequestMethod.GET, headers = "Accept=application/json")
    public @ResponseBody ApiResponse<List<Integer>> getDistinctYears() {
        logger.info("FeePeriodController -> getDistinctYears");

        ApiResponse<List<Integer>> response = new ApiResponse<>();

        try {
            List<Integer> years = feePeriodService.getDistinctYears();
            response.setSuccess(true);
            response.setMessage("Distinct years retrieved successfully");
            response.setData(years);
        } catch (Exception e) {
            logger.error("Error retrieving distinct years: {}", e.getMessage(), e);
            response.setSuccess(false);
            response.setMessage("Error retrieving distinct years: " + e.getMessage());
        }

        return response;
    }

    /**
     * Create a new fee period
     *
     * @param feePeriodDto FeePeriodDto
     * @return ApiResponse with created fee period
     */
    @RequestMapping(value = "/createFeePeriod", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody ApiResponse<FeePeriodDto> createFeePeriod(@RequestBody FeePeriodDto feePeriodDto) {
        logger.info("FeePeriodController -> createFeePeriod");

        ApiResponse<FeePeriodDto> response = new ApiResponse<>();

        try {
            FeePeriodDto encodedDto = encodeClass(FeePeriodDto.class, feePeriodDto);
            FeePeriodDto createdFeePeriod = feePeriodService.createFeePeriod(encodedDto);
            response.setSuccess(true);
            response.setMessage("Fee period created successfully");
            response.setData(createdFeePeriod);
        } catch (Exception e) {
            logger.error("Error creating fee period: {}", e.getMessage(), e);
            response.setSuccess(false);
            response.setMessage("Error creating fee period: " + e.getMessage());
        }

        return response;
    }

    /**
     * Update an existing fee period
     *
     * @param feePeriodDto FeePeriodDto
     * @return ApiResponse with updated fee period
     */
    @RequestMapping(value = "/updateFeePeriod", method = RequestMethod.PUT, headers = "Accept=application/json")
    public @ResponseBody ApiResponse<FeePeriodDto> updateFeePeriod(@RequestBody FeePeriodDto feePeriodDto) {
        logger.info("FeePeriodController -> updateFeePeriod feePeriodId: {}", feePeriodDto.getFeePeriodId());

        ApiResponse<FeePeriodDto> response = new ApiResponse<>();

        try {
            FeePeriodDto encodedDto = encodeClass(FeePeriodDto.class, feePeriodDto);
            FeePeriodDto updatedFeePeriod = feePeriodService.updateFeePeriod(encodedDto);
            response.setSuccess(true);
            response.setMessage("Fee period updated successfully");
            response.setData(updatedFeePeriod);
        } catch (Exception e) {
            logger.error("Error updating fee period: {}", e.getMessage(), e);
            response.setSuccess(false);
            response.setMessage("Error updating fee period: " + e.getMessage());
        }

        return response;
    }

    /**
     * Soft delete a fee period
     *
     * @param feePeriodId Fee period ID
     * @return ApiResponse with deletion result
     */
    @RequestMapping(value = "/deleteFeePeriod", method = RequestMethod.DELETE, headers = "Accept=application/json")
    public @ResponseBody ApiResponse<Void> deleteFeePeriod(
            @RequestParam Integer feePeriodId) {
        logger.info("FeePeriodController -> deleteFeePeriod feePeriodId: {}", feePeriodId);

        ApiResponse<Void> response = new ApiResponse<>();

        try {
            feePeriodService.deleteFeePeriod(feePeriodId);
            response.setSuccess(true);
            response.setMessage("Fee period deleted successfully");
        } catch (Exception e) {
            logger.error("Error deleting fee period: {}", e.getMessage(), e);
            response.setSuccess(false);
            response.setMessage("Error deleting fee period: " + e.getMessage());
        }

        return response;
    }
}

