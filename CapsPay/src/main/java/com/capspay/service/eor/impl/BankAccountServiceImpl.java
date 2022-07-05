package com.capspay.service.eor.impl;

import java.util.List;

import org.springframework.transaction.annotation.Transactional;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.eor.BankAccountDao;
import com.capspay.dto.combo.BankAccountComboDto;
import com.capspay.dto.eor.BankAccountDto;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.eor.BankAccountService;
import com.capspay.utils.ApplicationConstants;

/**
 * This service class performs CRUD operation for the aa_bank table
 * 
 * @author pdevi
 * 
 */
@Service(value = "bankAccountService")
@Transactional
public class BankAccountServiceImpl extends ConcurrencyControllServiceUtility implements BankAccountService {

	private static final Logger logger = LoggerFactory.getLogger(BankAccountServiceImpl.class);

	@Autowired
	BankAccountDao bankAccountDao;

	@Override
	public List<BankAccountDto> getBankAccountList(Integer eorId) throws Exception {
		logger.info("BankAccountServiceImpl -> getBankAccountList");
		try {
			//Reading bank Account List
			List<BankAccountDto> bankAccountList = bankAccountDao.getBankAccountList(eorId);
			return bankAccountList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<BankAccountComboDto> getBankAccountComboListAP(Integer eorId, String bankNumber) throws Exception {
		logger.info("BankAccountServiceImpl -> getBankAccountComboListAP");
		try {
			if (bankNumber == null) {
				bankNumber = ApplicationConstants.EMPTY_STRING;
			}
			//Reading Bank Account List For Combo
			List<BankAccountComboDto> bankAccountList = bankAccountDao.getBankAccountComboListAP(eorId, bankNumber);
			return bankAccountList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<BankAccountComboDto> getBankAccountComboList(Integer eorId, String bankNumber) throws Exception {
		logger.info("BankAccountServiceImpl -> getBankAccountComboList");
		try {
			if (bankNumber == null) {
				bankNumber = ApplicationConstants.EMPTY_STRING;
			}
			//Reading Bank Account List For Combo
			List<BankAccountComboDto> bankAccountList = bankAccountDao.getBankAccountComboList(eorId, bankNumber);
			return bankAccountList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setBankAccountDao(BankAccountDao bankAccountDao) {
		this.bankAccountDao = bankAccountDao;
	}

}
