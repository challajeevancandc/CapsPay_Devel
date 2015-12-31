package com.capspay.controller.eor;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.eor.BillingSuiDto;
import com.capspay.service.eor.BillingSuiService;

/**
 * This controller is used to perform CRUD operation on cl_client_sui(eor
 * EorSUI) table.
 * 
 * @author svangara
 * 
 */

@RestController
public class BillingSuiController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(BillingSuiController.class);

	@Autowired
	private BillingSuiService billingSuiService;

	/**
	 * get all BillingSui list of eor section
	 * 
	 * @return
	 */
	@RequestMapping(value = "/billingSuiController/getBillingSuiList", method = RequestMethod.GET)
	@ResponseBody
	public List<BillingSuiDto> getBillingSuiList(Integer eorId, Integer year) throws Exception {
		logger.info("BillingSuiController -> getBillingSuiList");
		List<BillingSuiDto> billingSuiDto = billingSuiService.getBillingSuiList(eorId, year);
		return billingSuiDto;
	}

	/**
	 * For adding/Updating/Deleting(means just update deleted column)
	 * cl_client_sui(BillingSui) table data
	 * 
	 */
	@RequestMapping(value = "/billingSuiController/saveOrUpdateBillingSui", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	BillingSuiDto saveOrUpdateBillingSui(@RequestBody BillingSuiDto billingSuiDto) throws Exception {
		try {
			logger.info("BillingSuiController -> saveOrUpdateBillingSui");
			billingSuiDto = this.billingSuiService.saveOrUpdateBillingSui(billingSuiDto);
			billingSuiDto.setSuccess(true);
			return billingSuiDto;
		} catch (Exception e) {
			throw e;
		}
	}

	/**
	 * this return all Year combo list
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/billingSuiController/getYearBillingSuiComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<BillingSuiDto> getYearBillingSuiComboList(Integer eorId, String filterParam) throws Exception {
		logger.info("billingSuiController -> getYearBillingSuiComboList");
		
		if(eorId == null || eorId < 1){
			eorId = 1;
		}
		return this.billingSuiService.getYearBillingSuiComboList(eorId, filterParam);
	}

	public void setBillingSuiService(BillingSuiService billingSuiService) {
		this.billingSuiService = billingSuiService;
	}

}
