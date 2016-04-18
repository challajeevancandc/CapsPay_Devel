package com.capspay.dao.gtn.impl;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.gtn.CheckPrintDao;
import com.capspay.dto.gtn.BankCheckNumberDto;

@Repository
public class CheckPrintDaoImpl implements CheckPrintDao {

private static final Logger logger = LoggerFactory.getLogger(CheckPrintDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Override
	public int lockCheckNumberForBank(BankCheckNumberDto bankCheckNumber) {
		logger.info("CheckPrintDaoImpl -> lockCheckNumberForBank");
		int updated = 0;
		try{
			updated = sessionTemplate.update("checkPrintSqlMap.lockCheckNumberForBank", bankCheckNumber);
		}catch(Exception e){
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
		}
		return updated;
	}

	@Override
	public BankCheckNumberDto getNextBankCheckNumber(BankCheckNumberDto checkNumber) {
		logger.info("CheckPrintDaoImpl -> getNextBankCheckNumber");
		try{
			checkNumber = sessionTemplate.selectOne("checkPrintSqlMap.getNextBankCheckNumber", checkNumber);
		}catch(Exception e){
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
		}
		return checkNumber;
	}

	@Override
	public int unLockBankCheckNumber(BankCheckNumberDto checkNumber) {
		logger.info("CheckPrintDaoImpl -> unLockBankCheckNumber");
		int updated = 0;
		try{
			updated = sessionTemplate.update("checkPrintSqlMap.unLockBankCheckNumber", checkNumber);
		}catch(Exception e){
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
		}
		return updated;
	}

	@Override
	public BankCheckNumberDto countChecks(BankCheckNumberDto checkNumber) {
		logger.info("CheckPrintDaoImpl -> countChecks");
		try{
			checkNumber = sessionTemplate.selectOne("checkPrintSqlMap.countChecks", checkNumber);
		}catch(Exception e){
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
		}
		return checkNumber;
	}

	@Override
	public int updateBankNextCheckNumber(BankCheckNumberDto checkNumber) {
		logger.info("CheckPrintDaoImpl -> updateBankNextCheckNumber");
		int updated = 0;
		try{
			updated = sessionTemplate.update("checkPrintSqlMap.updateBankNextCheckNumber", checkNumber);
		}catch(Exception e){
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
		}
		return updated;
	}

	@Override
	public int testCheckNumbersAssigned(BankCheckNumberDto checkNumber) {
		logger.info("CheckPrintDaoImpl -> testCheckNumbersAssigned");
		int result = 0;
		try{
			result = sessionTemplate.selectOne("checkPrintSqlMap.testCheckNumbersAssigned", checkNumber);
		}catch(Exception e){
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
		}
		return result;
	}

	@Override
	public int applyCheckNumbersToPaySheet(BankCheckNumberDto checkNumber) {
		logger.info("CheckPrintDaoImpl -> applyCheckNumbersToPaySheet");
		int result = 0;
		try{
			result = sessionTemplate.update("checkPrintSqlMap.applyCheckNumbersToPaySheet", checkNumber);
		}catch(Exception e){
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
		}
		return result;
	}

	@Override
	public String checkMissingPaySheetCheckNumbers(BankCheckNumberDto checkNumber) {
		logger.info("CheckPrintDaoImpl -> checkMissingPaySheetCheckNumbers");
		String result = null;
		try{
			result = sessionTemplate.selectOne("checkPrintSqlMap.checkMissingPaySheetCheckNumbers", checkNumber);
		}catch(Exception e){
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
		}
		return result;
	}

	@Override
	public String checkMissingPayments(BankCheckNumberDto checkNumber) {
		logger.info("CheckPrintDaoImpl -> checkMissingPayments");
		String result = null;
		try{
			result = sessionTemplate.selectOne("checkPrintSqlMap.checkMissingPayments", checkNumber);
		}catch(Exception e){
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
		}
		return result;
	}

	@Override
	public int applyCheckNumbersToPayments(BankCheckNumberDto checkNumber) {
		logger.info("CheckPrintDaoImpl -> applyCheckNumbersToPayments");
		int result = 0;
		try{
			result = sessionTemplate.update("checkPrintSqlMap.applyCheckNumbersToPayments", checkNumber);
		}catch(Exception e){
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
		}
		return result;
	}

	@Override
	public void applyMemoLinesToChecks(BankCheckNumberDto checkNumber) {
		logger.info("CheckPrintDaoImpl -> applyMemoLinesToChecks");
		try{
			sessionTemplate.update("checkPrintSqlMap.applyMemoLinesToChecks", checkNumber);
		}catch(Exception e){
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
		}
		return;
	}

	@Override
	public int updateInvoiceGroupBank(BankCheckNumberDto checkNumber) {
		logger.info("CheckPrintDaoImpl -> updateInvoiceGroupBank");
		int result = 0;
		try{
			result = sessionTemplate.update("checkPrintSqlMap.updateInvoiceGroupBank", checkNumber);
		}catch(Exception e){
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
		}
		return result;
	}

	@Override
	public void createCheckNumberAudit(BankCheckNumberDto checkNumber) {
		logger.info("CheckPrintDaoImpl -> createCheckNumberAudit");
		try{
			sessionTemplate.insert("checkPrintSqlMap.createCheckNumberAudit", checkNumber);
		}catch(Exception e){
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
		}
	}

}
