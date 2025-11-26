package com.capspay.controller.setup;

import java.util.List;

import com.capspay.dto.setup.SyncFeeTypeGroupsRequest;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.common.ApiResponse;
import com.capspay.dto.setup.FeeTypeGroupDto;
import com.capspay.service.setup.FeeTypeGroupService;

/**
 * REST Controller for FeeTypeGroup operations
 *
 * @author CAPSPay
 */
@RestController
@RequestMapping("/feeTypeGroupController")
public class FeeTypeGroupController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(FeeTypeGroupController.class);

	private final FeeTypeGroupService feeTypeGroupService;

	/**
	 * Constructor-based injection
	 *
	 * @param feeTypeGroupService FeeTypeGroupService
	 */
	public FeeTypeGroupController(FeeTypeGroupService feeTypeGroupService) {
		this.feeTypeGroupService = feeTypeGroupService;
	}

	/**
	 * Get list of fee type groups
	 *
	 * @return ApiResponse with fee type group data
	 */
	@RequestMapping(value = "/getFeeTypeGroupList", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody ApiResponse<List<FeeTypeGroupDto>> getFeeTypeGroupList() {
		logger.info("FeeTypeGroupController -> getFeeTypeGroupList");

		ApiResponse<List<FeeTypeGroupDto>> response = new ApiResponse<>();

		try {
			List<FeeTypeGroupDto> feeTypeGroupDtos = feeTypeGroupService.getFeeTypeGroupList();
			response.setSuccess(true);
			response.setMessage("Fee type groups retrieved successfully");
			response.setData(feeTypeGroupDtos);
		} catch (Exception e) {
			logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() +
					" and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
			response.setSuccess(false);
			response.setMessage("Error retrieving fee type groups: " + e.getMessage());
		}

		return response;
	}

	/**
	 * Get fee type groups not associated to any fee type group
	 *
	 * @param feeTypeGroupId Current fee type group id (optional)
	 * @return ApiResponse with list of available fee type groups
	 */
	@RequestMapping(value = "/getFeesNotAssociatedToFeeTypeGroup", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody ApiResponse<List<FeeTypeGroupDto>> getFeesNotAssociatedToFeeTypeGroup(
			@RequestParam(required = false) Integer feeTypeGroupId) {
		logger.info("FeeTypeGroupController -> getFeesNotAssociatedToFeeTypeGroup");

		ApiResponse<List<FeeTypeGroupDto>> response = new ApiResponse<>();

		try {
			List<FeeTypeGroupDto> feeTypeGroupList = feeTypeGroupService.getFeesNotAssociatedToFeeTypeGroup(feeTypeGroupId);
			response.setSuccess(true);
			response.setMessage("Available fee type groups retrieved successfully");
			response.setData(feeTypeGroupList);
		} catch (Exception e) {
			logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() +
					" and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
			response.setSuccess(false);
			response.setMessage("Error retrieving available fee type groups: " + e.getMessage());
		}

		return response;
	}

	/**
	 * Synchronize fee type groups based on list of fee type IDs
	 * Creates new groups for fee types not yet grouped
	 * Restores (undeletes) existing groups that were soft-deleted
	 * Soft-deletes groups not included in the request
	 *
	 * @param request SyncFeeTypeGroupsRequest containing fee type IDs and user ID for audit
	 * @return ApiResponse with list of synchronized fee type groups
	 */
	@RequestMapping(value = "/syncFeeTypeGroups", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody ApiResponse<List<FeeTypeGroupDto>> syncFeeTypeGroups(@RequestBody SyncFeeTypeGroupsRequest request) {
		logger.info("FeeTypeGroupController -> syncFeeTypeGroups with " +
				(request != null && request.getFeeTypeIds() != null ? request.getFeeTypeIds().size() : 0) +
				" fee types by user: " + (request != null ? request.getUserId() : null));

		ApiResponse<List<FeeTypeGroupDto>> response = new ApiResponse<>();

		try {
			List<FeeTypeGroupDto> result = feeTypeGroupService.syncFeeTypeGroups(request);
			response.setSuccess(true);
			response.setMessage("Fee Type Groups synchronized successfully");
			response.setData(result);
		} catch (Exception e) {
			logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() +
					" and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
			response.setSuccess(false);
			response.setMessage("Error synchronizing fee type groups: " + e.getMessage());
		}

		return response;
	}
}
