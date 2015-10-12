package com.capspay.service.eor.impl;

import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.eor.BankAccountDao;
import com.capspay.dto.combo.BankAccountComboDto;
import com.capspay.dto.eor.BankAccountDto;
import com.capspay.service.eor.BankAccountService;


/**
 * This service class performs CRUD operation for the aa_bank table
 * 
 * @author pdevi
 * 
 */
@Service(value = "bankAccountService")
@Transactional

public class BankAccountServiceImpl implements BankAccountService {
	private static final Logger logger = LoggerFactory.getLogger(BankAccountServiceImpl.class);

	@Autowired
	BankAccountDao bankAccountDao;

	/**
	 * get all Bank Account values from database and assign it to list of
	 * Bank Account dtos.
	 */
	@Override
	public List<BankAccountDto> getBankAccountList(Long eorId) {
		List<BankAccountDto> bankAccountList = bankAccountDao.getBankAccountList(eorId);
		logger.info("BankAccountServiceImpl -> getBankAccountList");
		return bankAccountList;
	}
	
	@Override
	public List<BankAccountComboDto> getBankAccountComboListAP(Long eorId, String bankNumber) {
		logger.info("BankAccountServiceImpl -> getBankAccountComboListAP");
		if (bankNumber == null) {
			bankNumber = "";
		}
		List<BankAccountComboDto> bankAccountList = bankAccountDao.getBankAccountComboListAP(eorId, bankNumber);
		return bankAccountList;
	}

	public void setBankAccountDao(BankAccountDao bankAccountDao) {
		this.bankAccountDao = bankAccountDao;
	}

}
