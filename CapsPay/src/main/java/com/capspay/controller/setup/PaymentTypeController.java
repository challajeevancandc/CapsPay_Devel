package com.capspay.controller.setup;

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
import com.capspay.dto.setup.PaymentTypeDto;
import com.capspay.service.setup.PaymentTypeService;
import com.capspay.utils.ResponseList;

/**
 * This controller is used to perform CRUD operation on pr_pay_type(setup
 * Payment Type) table.
 * 
 * @author svangara
 * 
 */

@RestController
public class PaymentTypeController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(PaymentTypeController.class);

	@Autowired
	private PaymentTypeService paymentTypeService;

	/**
	 * get all Payment Type list of setup section
	 * 
	 * @return
	 */

	@RequestMapping(value = "/paymentTypeController/getPaymentTypeList", method = RequestMethod.GET)
	public @ResponseBody ResponseList<List<PaymentTypeDto>> getPaymentTypeList(
			@RequestParam Integer page, @RequestParam Integer startIndex,
			@RequestParam Integer pageSize, @RequestParam String sortColumn,
			@RequestParam String sortDirection, String filter) throws Exception {
		logger.info("PaymentTypeController -> getPaymentTypeList");
		try {
			List<PaymentTypeDto> paymentTypeDtos = paymentTypeService.getPaymentTypeList(page, startIndex, pageSize, sortColumn,sortDirection, filter);
			Long total = paymentTypeService.getTotalPaymentType(filter);

			ResponseList<List<PaymentTypeDto>> response = new ResponseList<List<PaymentTypeDto>>(paymentTypeDtos, total, true);

			return response;

		} catch (Exception e) {
			throw e;
			//return new ResponseList<List<PaymentTypeDto>>(null, 0L, false);
		}

	}

	/**
	 * For adding/Updating/Deleting(means just update deleted column)
	 * pr_pay_type(paymentType) table data
	 * 
	 */
	@RequestMapping(value = "/paymentTypeController/saveOrUpdatePaymentType", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody PaymentTypeDto saveOrUpdatePaymentType(@RequestBody PaymentTypeDto paymentTypeDto) throws Exception {
		logger.info("PaymentTypeController -> saveOrUpdatePaymentType");
		try {
			paymentTypeDto = this.paymentTypeService.saveOrUpdatePaymentType(paymentTypeDto);
			paymentTypeDto.setSuccess(true);
			return paymentTypeDto;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setPaymentTypeService(PaymentTypeService paymentTypeService) {
		this.paymentTypeService = paymentTypeService;
	}

}
