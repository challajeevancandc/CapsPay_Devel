package com.capspay.controller.setup;

import java.util.ArrayList;
import java.util.List;

import com.capspay.dto.combo.EmployeeTypeComboDto;
import com.capspay.utils.IntString;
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
import com.capspay.dto.setup.PaymentTypeDto;
import com.capspay.service.setup.PaymentTypeService;
import com.capspay.utils.ResponseList;

/**
 * 
 * @author svangara
 * 
 */

@RestController
public class PaymentTypeController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(PaymentTypeController.class);

	@Autowired
	private PaymentTypeService paymentTypeService;

	@RequestMapping(value = "/paymentTypeController/getPaymentTypeList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	ResponseList<List<PaymentTypeDto>> getPaymentTypeList(@RequestParam Integer page, @RequestParam Integer startIndex, @RequestParam Integer pageSize, @RequestParam String sortColumn, @RequestParam String sortDirection, String filter) throws Exception {
		logger.info("PaymentTypeController -> getPaymentTypeList");
		try {
			sortColumn = escapeHtml(sortColumn);
			sortDirection = escapeHtml(sortDirection);
			filter = escapeHtml(filter);
			filter = unescapeHtml(filter);
			List<PaymentTypeDto> paymentTypeDtos = paymentTypeService.getPaymentTypeList(page, startIndex, pageSize, sortColumn, sortDirection, filter);
			Integer totalRecords = paymentTypeService.getTotalPaymentType(filter);
			ResponseList<List<PaymentTypeDto>> response = new ResponseList<List<PaymentTypeDto>>(paymentTypeDtos, totalRecords, true);
			return response;
		} catch (Exception e) {
			return new ResponseList<List<PaymentTypeDto>>(null, 0, false);
		}
	}

	@RequestMapping(value = "/paymentTypeController/getDeductionTypeList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<IntString> getDeductionTypeList() throws Exception {
		logger.info("paymentTypeController -> getDeductionTypeList");
		List<IntString> deductionTypeList = new ArrayList<IntString>();
		try {
			deductionTypeList = this.paymentTypeService.getDeductionTypeList();
			return deductionTypeList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@RequestMapping(value = "/paymentTypeController/saveOrUpdatePaymentType", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	PaymentTypeDto saveOrUpdatePaymentType(@RequestBody PaymentTypeDto paymentTypeDto) throws Exception {
		logger.info("PaymentTypeController -> saveOrUpdatePaymentType");
		try {
			paymentTypeDto = encodeClass(PaymentTypeDto.class, paymentTypeDto);
			paymentTypeDto = this.paymentTypeService.saveOrUpdatePaymentType(paymentTypeDto);
			return paymentTypeDto;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setPaymentTypeService(PaymentTypeService paymentTypeService) {
		this.paymentTypeService = paymentTypeService;
	}

}
