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

}
