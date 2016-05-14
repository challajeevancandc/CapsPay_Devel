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
import com.capspay.model.gtn.PrinterAudit;

@Repository
public class CheckPrintDaoImpl implements CheckPrintDao {

	private static final Logger logger = LoggerFactory.getLogger(CheckPrintDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public int lockCheckNumberForBank(BankCheckNumberDto bankCheckNumberDto) {
		logger.info("CheckPrintDaoImpl -> lockCheckNumberForBank");
		int updated = 0;
		try {
			updated = sessionTemplate.update("checkPrintSqlMap.lockCheckNumberForBank", bankCheckNumberDto);
		} catch (Exception e) {
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
		}
		return updated;
	}

	@Override
	public BankCheckNumberDto getNextBankCheckNumber(BankCheckNumberDto checkNumberDto) {
		logger.info("CheckPrintDaoImpl -> getNextBankCheckNumber");
		try {
			checkNumberDto = sessionTemplate.selectOne("checkPrintSqlMap.getNextBankCheckNumber", checkNumberDto);
		} catch (Exception e) {
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
		}
		return checkNumberDto;
	}

	@Override
	public int unLockBankCheckNumber(BankCheckNumberDto checkNumberDto) throws Exception {
		logger.info("CheckPrintDaoImpl -> unLockBankCheckNumber");
		int updated = 0;
		try {
			updated = sessionTemplate.update("checkPrintSqlMap.unLockBankCheckNumber", checkNumberDto);
		} catch (Exception e) {
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
			throw e;
		}
		return updated;
	}

	@Override
	public BankCheckNumberDto countChecks(BankCheckNumberDto checkNumberDto) {
		logger.info("CheckPrintDaoImpl -> countChecks");
		try {
			checkNumberDto = sessionTemplate.selectOne("checkPrintSqlMap.countChecks", checkNumberDto);
		} catch (Exception e) {
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
		}
		return checkNumberDto;
	}

	@Override
	public int updateBankNextCheckNumber(BankCheckNumberDto checkNumberDto) {
		logger.info("CheckPrintDaoImpl -> updateBankNextCheckNumber");
		int updated = 0;
		try {
			updated = sessionTemplate.update("checkPrintSqlMap.updateBankNextCheckNumber", checkNumberDto);
		} catch (Exception e) {
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
		}
		return updated;
	}

	@Override
	public int testCheckNumbersAssigned(BankCheckNumberDto checkNumberDto) {
		logger.info("CheckPrintDaoImpl -> testCheckNumbersAssigned");
		int result = 0;
		try {
			result = sessionTemplate.selectOne("checkPrintSqlMap.testCheckNumbersAssigned", checkNumberDto);
		} catch (Exception e) {
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
		}
		return result;
	}

	@Override
	public int applyCheckNumbersToPaySheet(BankCheckNumberDto checkNumberDto) {
		logger.info("CheckPrintDaoImpl -> applyCheckNumbersToPaySheet");
		int result = 0;
		try {
			result = sessionTemplate.update("checkPrintSqlMap.applyCheckNumbersToPaySheet", checkNumberDto);
		} catch (Exception e) {
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
		}
		return result;
	}

	@Override
	public String checkMissingPaySheetCheckNumbers(BankCheckNumberDto checkNumberDto) throws Exception {
		logger.info("CheckPrintDaoImpl -> checkMissingPaySheetCheckNumbers");
		String result = null;
		try {
			result = sessionTemplate.selectOne("checkPrintSqlMap.checkMissingPaySheetCheckNumbers", checkNumberDto);
		} catch (Exception e) {
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
			throw e;
		}
		return result;
	}

	@Override
	public String checkMissingPayments(BankCheckNumberDto checkNumberDto) throws Exception {
		logger.info("CheckPrintDaoImpl -> checkMissingPayments");
		String result = null;
		try {
			result = sessionTemplate.selectOne("checkPrintSqlMap.checkMissingPayments", checkNumberDto);
		} catch (Exception e) {
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
			throw e;
		}
		return result;
	}

	@Override
	public int applyCheckNumbersToPayments(BankCheckNumberDto checkNumberDto) {
		logger.info("CheckPrintDaoImpl -> applyCheckNumbersToPayments");
		int result = 0;
		try {
			result = sessionTemplate.update("checkPrintSqlMap.applyCheckNumbersToPayments", checkNumberDto);
		} catch (Exception e) {
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
		}
		return result;
	}

	@Override
	public void applyMemoLinesToChecks(BankCheckNumberDto checkNumberDto) throws Exception {
		logger.info("CheckPrintDaoImpl -> applyMemoLinesToChecks");
		try {
			sessionTemplate.update("checkPrintSqlMap.applyMemoLinesToChecks", checkNumberDto);
		} catch (Exception e) {
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
			throw e;
		}
		return;
	}

	@Override
	public int updateInvoiceGroupBank(BankCheckNumberDto checkNumberDto) {
		logger.info("CheckPrintDaoImpl -> updateInvoiceGroupBank");
		int result = 0;
		try {
			result = sessionTemplate.update("checkPrintSqlMap.updateInvoiceGroupBank", checkNumberDto);
		} catch (Exception e) {
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
		}
		return result;
	}

	@Override
	public void createCheckNumberAudit(BankCheckNumberDto checkNumberDto) throws Exception {
		logger.info("CheckPrintDaoImpl -> createCheckNumberAudit");
		try {
			sessionTemplate.insert("checkPrintSqlMap.createCheckNumberAudit", checkNumberDto);
		} catch (Exception e) {
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
			throw e;
		}
	}

	@Override
	public PrinterAudit insertPrinterAudit(PrinterAudit printerAudit) {
		logger.info("CheckPrintDaoImpl -> insertPrinterAudit");
		try {
			printerAudit = entityManager.merge(printerAudit);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return printerAudit;
	}

}
