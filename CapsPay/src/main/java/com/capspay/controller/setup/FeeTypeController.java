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
 * Fee Type Controller
 * @author svangara
 *
 */

@RestController
public class FeeTypeController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(FeeTypeController.class);
	
	@Autowired
	private FeeTypeService feeTypeService;
	
	/**
	 * get all Fee Type list of Setup section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/feeTypeController/getFeeTypeList", method = RequestMethod.GET)
	public @ResponseBody
	ResponseList<List<FeeTypeDto>> getFeeTypeList(@RequestParam Integer page, @RequestParam Integer startIndex, @RequestParam Integer pageSize, @RequestParam String sortColumn,
			@RequestParam String sortDirection, String filter) throws Exception {
		try {
			logger.info("FeeTypeController -> getFeeTypeList");
			List<FeeTypeDto> feeTypeDtos = feeTypeService.getFeeTypeList(page, startIndex, pageSize, sortColumn, sortDirection, filter);
			Long totalRecords = feeTypeService.getTotalFeeType(filter);
			ResponseList<List<FeeTypeDto>> response = new ResponseList<List<FeeTypeDto>>(feeTypeDtos, totalRecords, true);
			return response;

		} catch (Exception e) {
			return new ResponseList<List<FeeTypeDto>>(null, 0L, false);
		}
	}
	
	/**
	 * For adding/Updating/Deleting Fee Type
	 * 
	 */
	@RequestMapping(value = "/feeTypeController/saveOrUpdateFeeType", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	FeeTypeDto saveOrUpdateFeeType(@RequestBody FeeTypeDto feeTypeDto) throws Exception {
		logger.info("FeeTypeController -> saveOrUpdateFeeType");
		try {
			feeTypeDto = this.feeTypeService.saveOrUpdateFeeType(feeTypeDto);
			return feeTypeDto;
		} catch (Exception e) {
			e.printStackTrace();
			return feeTypeDto;
		}
	}
	/**
	 * get all Fee Type combo list 
	 * 
	 * @return FeeTypeComboDto List
	 * @throws Exception 
	 */
	@RequestMapping(value = "/feeTypeController/getFeeTypeComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<FeeTypeComboDto> getFeeTypeComboList(String feeType, Long feeTypeId, Integer isGlBreakdown) throws Exception {
		logger.info("FeeTypeController -> getFeeTypeComboList");
		List<FeeTypeComboDto> feeTypeComboList = new ArrayList<FeeTypeComboDto>();
		try {
			feeTypeComboList = feeTypeService.getFeeTypeComboList(feeType, feeTypeId, isGlBreakdown);
			return feeTypeComboList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	/**
	 * get Wc Comp list 
	 * 
	 * @return FeeWorkersCompensationDto List
	 * @throws Exception 
	 */
	@RequestMapping(value = "/feeTypeController/getFeeWcCompList", method = RequestMethod.GET)
	public @ResponseBody
	List<FeeWorkersCompensationDto> getFeeWcCompList(final Long feeTypeId) throws Exception {
		logger.info("FeeTypeController -> getFeeWcCompList");
		return feeTypeService.getFeeWcCompList(feeTypeId);
	}

	public void setFeeTypeService(FeeTypeService feeTypeService) {
		this.feeTypeService = feeTypeService;
	}
}
