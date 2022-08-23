package com.capspay.controller.eor;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.combo.BankAccountComboDto;
import com.capspay.dto.eor.BankAccountDto;
import com.capspay.service.eor.BankAccountService;



/**
 * Bank Account Controller
 * @author svangara
 *
 */

@RestController
public class BankAccountController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(BankAccountController.class);
	
	@Autowired
	private BankAccountService bankAccountService;
	
	/**
	 * get all Bank Account list of Eor section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/bankAccountController/getBankAccountList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody List<BankAccountDto> getBankAccountList(@RequestParam Integer eorId) throws Exception {
		logger.info("BankAccountController -> getBankAccountList");
		List<BankAccountDto> bankAccountList = null;
		try {
			bankAccountList = this.bankAccountService.getBankAccountList(eorId);
		} catch (Exception e) {
			throw e;
		}
		return bankAccountList;
	}
	
	@RequestMapping(value = "/bankAccountController/getBankAccountComboListAP", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody List<BankAccountComboDto> getBankAccountComboListAP(Integer eorId, String bankNumber) throws Exception {
		logger.info("BankAccountController -> getBankAccountComboListAP");
		bankNumber = escapeHtml(bankNumber);
		List<BankAccountComboDto> bankAccountList = null;
		try {
			bankAccountList = this.bankAccountService.getBankAccountComboListAP(eorId, bankNumber);
			return bankAccountList;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/bankAccountController/getBankAccountComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody List<BankAccountComboDto> getBankAccountComboList(Integer eorId, String bankNumber) throws Exception {
		logger.info("BankAccountController -> getBankAccountComboList");
		bankNumber = escapeHtml(bankNumber);
		List<BankAccountComboDto> bankAccountList = null;
		try {
			bankAccountList = this.bankAccountService.getBankAccountComboList(eorId, bankNumber);
			return bankAccountList;
		} catch (Exception e) {
			throw e;
		}
	}
	
}
