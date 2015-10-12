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

import com.capspay.dto.combo.BankAccountComboDto;
import com.capspay.dto.eor.BankAccountDto;
import com.capspay.service.eor.BankAccountService;



/**
 * Bank Account Controller
 * @author svangara
 *
 */

@RestController
public class BankAccountController {
	private static final Logger logger = LoggerFactory.getLogger(BankAccountController.class);
	
	@Autowired
	private BankAccountService bankAccountService;
	
	/**
	 * get all Bank Account list of Eor section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/bankAccountController/getBankAccountList", method = RequestMethod.GET)
	public @ResponseBody List<BankAccountDto> getBankAccountList(@RequestParam Long eorId) {
		List<BankAccountDto> bankAccountList = null;
		try {
			logger.info("BankAccountController -> getBankAccountList");
			bankAccountList = this.bankAccountService.getBankAccountList(eorId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return bankAccountList;
	}
	
	@RequestMapping(value = "/bankAccountController/getBankAccountComboListAP", method = RequestMethod.GET)
	public @ResponseBody List<BankAccountComboDto> getBankAccountComboListAP(Long eorId, String bankNumber) {
		List<BankAccountComboDto> bankAccountList = null;
		try {
			logger.info("BankAccountController -> getBankAccountList");
			bankAccountList = this.bankAccountService.getBankAccountComboListAP(eorId, bankNumber);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return bankAccountList;
	}
	
}
