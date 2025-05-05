package com.capspay.controller.setup;

import java.util.ArrayList;
import java.util.List;

import com.capspay.dto.setup.FutaCreditReductionBCRDto;
import com.capspay.model.setup.FutaCreditReductionBCRBilling;
import com.capspay.utils.CommonUtil;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.setup.FutaCreditReductionDto;
import com.capspay.service.setup.FutaCreditReductionService;
import com.capspay.utils.ApplicationConstants;

/**
 * 
 * @author svangara
 * 
 */

@RestController
public class FutaCreditReductionController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(FutaCreditReductionController.class);

	@Autowired
	private FutaCreditReductionService futaCreditReductionService;

	@RequestMapping(value = "/futaCreditReductionController/getFutaCreditReductionList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<FutaCreditReductionDto> getFutaCreditReductionList() throws Exception {
		logger.info("FutaCreditReductionController -> getFutaCreditReductionList");
		List<FutaCreditReductionDto> futaCreditReductionDtos = new ArrayList<FutaCreditReductionDto>();
		try {
			futaCreditReductionDtos = futaCreditReductionService.getFutaCreditReductionList();
			return futaCreditReductionDtos;
		} catch (Exception e) {
			throw e;
		}
	}

	@RequestMapping(value = "/futaCreditReductionController/saveOrUpdateFutaCreditReduction", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	FutaCreditReductionDto saveOrUpdateFutaCreditReduction(@RequestBody FutaCreditReductionDto futaCreditReductionDto) throws Exception {
		logger.info("FutaCreditReductionController -> saveOrUpdateFutaCreditReduction");
		try {
			futaCreditReductionDto = encodeClass(FutaCreditReductionDto.class, futaCreditReductionDto);
			futaCreditReductionDto = this.futaCreditReductionService.saveOrUpdateFutaCreditReduction(futaCreditReductionDto);
			if (futaCreditReductionDto.getUpdateCount() == -1) {
				futaCreditReductionDto.setMessage("State, Year and Effective Date cannot be the same as an existing record");
			} else if (futaCreditReductionDto.getUpdateCount() == -2) {
				futaCreditReductionDto.setMessage("Can not delete-FutaCreditReductionBilling.");
			} else if (futaCreditReductionDto.getUpdateCount() == -3) {
				futaCreditReductionDto.setMessage("Someone updated the record, Please refresh before doing anything.");
			} else {
				futaCreditReductionDto.setMessage(ApplicationConstants.EMPTY_STRING);
			}
			return futaCreditReductionDto;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setFutaCreditReductionService(
			FutaCreditReductionService futaCreditReductionService) {
		this.futaCreditReductionService = futaCreditReductionService;
	}

	@RequestMapping(value = "/futaCreditReductionController/getFutaCreditReductionBCRList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<FutaCreditReductionBCRDto> getFutaCreditReductionBCRBillingList() throws Exception {
		logger.info("FutaCreditReductionController -> getFutaCreditReductionBCRBillingList");
		try {
			List<FutaCreditReductionBCRDto> futaCreditReductionBCRBillingList = futaCreditReductionService.getFutaCreditReductionBCRBillingList();
			return futaCreditReductionBCRBillingList;
		} catch (Exception e) {
			throw e;
		}
	}
	@RequestMapping(value = "/futaCreditReductionController/saveOrUpdateFutaCreditReductionBCR", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	FutaCreditReductionBCRDto saveOrUpdateFutaCreditReductionBCR (@RequestBody FutaCreditReductionBCRDto futaCreditReductionBCRDto) throws Exception {
		logger.info("FutaCreditReductionController -> saveOrUpdateFutaCreditReductionBCR");
		try {
			futaCreditReductionBCRDto = encodeClass(FutaCreditReductionBCRDto.class, futaCreditReductionBCRDto);
			Integer updateCount = CommonUtil.nullCheck(futaCreditReductionBCRDto.getUpdateCount());
			futaCreditReductionBCRDto = this.futaCreditReductionService.saveOrUpdateFutaCreditReductionBCR(futaCreditReductionBCRDto);
			if (futaCreditReductionBCRDto.getUpdateCount() == -1) {
				futaCreditReductionBCRDto.setUpdateCount(updateCount);
				futaCreditReductionBCRDto.setMessage("State, Year and Effective Date cannot be the same as an existing record");
			} else if (futaCreditReductionBCRDto.getUpdateCount() == -2) {
				futaCreditReductionBCRDto.setUpdateCount(updateCount);
				futaCreditReductionBCRDto.setMessage("Can not delete-FutaCreditReductionBilling.");
			} else if (futaCreditReductionBCRDto.getUpdateCount() == -3) {
				futaCreditReductionBCRDto.setUpdateCount(updateCount);
				futaCreditReductionBCRDto.setMessage("Someone updated the record, Please refresh before doing anything.");
			} else {
				futaCreditReductionBCRDto.setMessage(ApplicationConstants.EMPTY_STRING);
			}
			return futaCreditReductionBCRDto;
		} catch (Exception e) {
			throw e;
		}
	}

}
