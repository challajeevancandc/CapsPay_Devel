package com.capspay.controller.setup;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.setup.FeeTypeComboDto;
import com.capspay.dto.setup.FeeTypeDto;
import com.capspay.dto.setup.FeeWorkersCompensationDto;
import com.capspay.service.setup.FeeTypeService;
import com.capspay.utils.ResponseList;

/**
 * 
 * @author svangara
 * 
 */

@RestController
public class FeeTypeController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(FeeTypeController.class);

	@Autowired
	private FeeTypeService feeTypeService;

	@RequestMapping(value = "/feeTypeController/getFeeTypeList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	ResponseList<List<FeeTypeDto>> getFeeTypeList(@RequestParam Integer page, @RequestParam Integer startIndex, @RequestParam Integer pageSize, @RequestParam String sortColumn, @RequestParam String sortDirection, String filter) throws Exception {
		try {
			logger.info("FeeTypeController -> getFeeTypeList");
			sortColumn = escapeHtml(sortColumn);
			sortDirection = escapeHtml(sortDirection);
			filter = escapeHtml(filter);
			filter = unescapeHtml(filter);
			List<FeeTypeDto> feeTypeDtos = feeTypeService.getFeeTypeList(page, startIndex, pageSize, sortColumn, sortDirection, filter);
			Integer totalRecords = feeTypeService.getTotalFeeType(filter);
			ResponseList<List<FeeTypeDto>> response = new ResponseList<List<FeeTypeDto>>(feeTypeDtos, totalRecords, true);
			return response;
		} catch (Exception e) {
			return new ResponseList<List<FeeTypeDto>>(null, 0, false);
		}
	}

	@RequestMapping(value = "/feeTypeController/saveOrUpdateFeeType", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	FeeTypeDto saveOrUpdateFeeType(@RequestBody FeeTypeDto feeTypeDto) throws Exception {
		logger.info("FeeTypeController -> saveOrUpdateFeeType");
		try {
			feeTypeDto = encodeClass(FeeTypeDto.class, feeTypeDto);
			feeTypeDto = this.feeTypeService.saveOrUpdateFeeType(feeTypeDto);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return feeTypeDto;
	}

	@RequestMapping(value = "/feeTypeController/getFeeTypeComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<FeeTypeComboDto> getFeeTypeComboList(String feeType, Integer feeTypeId, Integer isGlBreakdown, Integer isBatchFee) throws Exception {
		logger.info("FeeTypeController -> getFeeTypeComboList");
		feeType = escapeHtml(feeType);
		List<FeeTypeComboDto> feeTypeComboList = new ArrayList<FeeTypeComboDto>();
		try {
			feeTypeComboList = feeTypeService.getFeeTypeComboList(feeType, feeTypeId, isGlBreakdown, isBatchFee);
			return feeTypeComboList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@RequestMapping(value = "/feeTypeController/getFeeWcCompList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<FeeWorkersCompensationDto> getFeeWcCompList(final Integer feeTypeId) throws Exception {
		logger.info("FeeTypeController -> getFeeWcCompList");
		return feeTypeService.getFeeWcCompList(feeTypeId);
	}

	public void setFeeTypeService(FeeTypeService feeTypeService) {
		this.feeTypeService = feeTypeService;
	}
}
