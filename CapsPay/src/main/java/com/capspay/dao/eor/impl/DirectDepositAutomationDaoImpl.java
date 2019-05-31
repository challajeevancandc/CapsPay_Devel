package com.capspay.dao.eor.impl;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.eor.DirectDepositAutomationDao;
import com.capspay.dto.eor.DirectDepositAutomationDto;
import com.capspay.dto.eor.PaymentRecordUpdateDto;
import com.capspay.utils.ApplicationConstants;

@Repository
public class DirectDepositAutomationDaoImpl implements DirectDepositAutomationDao {
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	private static final Logger logger = LoggerFactory.getLogger(DirectDepositAutomationDaoImpl.class);

	@Override
	public List<DirectDepositAutomationDto> getDirectDepositAutomationList(Integer bankId, Integer pageOffset, String sortColumn, String sortOrder, Integer pageLimit, String filterParams, Integer eorId) {
		logger.info("DirectDepositAutomationDaoImpl -> getDirectDepositAutomationList");
		String orderCols = ApplicationConstants.EMPTY_STRING;
		Map<String, Object> parameters = new HashMap<String, Object>();
		
		if ((sortColumn == null) || (sortColumn.length() < 1)) {
			sortColumn = "checkNumber";
		}
		if ((sortOrder == null) || (sortOrder.length() < 1)) {
			sortOrder = "ASC";
		}		
		if ("checkDate".equalsIgnoreCase(sortColumn)) {
			orderCols = "checkDate "+ sortOrder; 
		}
		if ("checkNumber".equalsIgnoreCase(sortColumn)) {
			orderCols = "checkNumber "+ sortOrder; 
		}
		if ("empName".equalsIgnoreCase(sortColumn)) {
			orderCols = "empName "+ sortOrder; 
		}
		if ("ssn".equalsIgnoreCase(sortColumn)) {
			orderCols = "ssn "+ sortOrder; 
		}
		if ("amCustomerNumber".equalsIgnoreCase(sortColumn)) {
			orderCols = "amCustomerNumber "+ sortOrder; 
		}
		if ("invoiceGroupId".equalsIgnoreCase(sortColumn)) {
			orderCols = "invoiceGroupId "+ sortOrder; 
		}
		if ("invoiceIds".equalsIgnoreCase(sortColumn)) {
			orderCols = "invoiceIds "+ sortOrder; 
		}
		if ("batchIds".equalsIgnoreCase(sortColumn)) {
			orderCols = "batchIds "+ sortOrder; 
		}
		if ("checkAmount".equalsIgnoreCase(sortColumn)) {
			orderCols = "checkAmount "+ sortOrder; 
		}
		if ("employeeName".equalsIgnoreCase(sortColumn)) {
			orderCols = "employeeName "+ sortOrder; 
		}
		if (sortColumn.equalsIgnoreCase("ddEffectiveDate")) {
			orderCols = "ddEffectiveDate "+ sortOrder;
		}
		
		parameters.put("bankId", bankId);
		parameters.put("pageOffset", pageOffset);
		parameters.put("pageLimit", pageLimit);
		parameters.put("orderCols", orderCols);
		parameters.put("filterParams", filterParams);
		parameters.put("eorId", eorId);
		List<DirectDepositAutomationDto> directDepositAutomationList = sessionTemplate.selectList("directDepositAutomationSqlMap.getDirectDepositAutomationList", parameters);
		return directDepositAutomationList;
	}

	@Override
	public int updateChecksAsSentToBank(List<PaymentRecordUpdateDto> checkNumbers) {
		logger.info("DirectDepositAutomationDaoImpl -> updateChecksAsSentToBank");
		int numOfChecks = checkNumbers.size(); 
		int increament = 150; 
		int updateCount = 0;
		// update only hundred checks 
		for (int i = 0; i < numOfChecks; i += increament) {
			int updateCountStatus = sessionTemplate.update("directDepositAutomationSqlMap.updateChecksAsSentToBank", checkNumbers.subList(i, Math.min(numOfChecks, i + increament)));
			updateCount = updateCount + updateCountStatus;
		}
		return updateCount;
	}

	@Override
	public int getLatestBatchNumber() {
		logger.info("DirectDepositAutomationDaoImpl -> getLatestBatchNumber");
		return sessionTemplate.selectOne("directDepositAutomationSqlMap.getLatestBatchNumber");
	}

	@Override
	public void updateBatchNumberForBank(int batchNumber, int bankId) throws Exception {
		logger.info("DirectDepositAutomationDaoImpl -> updateBatchNumberForBank");
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("bankId", bankId);
		parameters.put("batchNumber", batchNumber);
		sessionTemplate.update("directDepositAutomationSqlMap.updateBatchNumberForBank", parameters);
	}
	
	@Override
	public int checkDDGeneratedOrNot(String checkNumbers, String psPaymentIds) {
		logger.info("DirectDepositAutomationDaoImpl -> checkDDGeneratedOrNot");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("checkNumbers", checkNumbers);
		params.put("psPaymentIds", psPaymentIds);
		return sessionTemplate.selectOne("directDepositAutomationSqlMap.checkDDGeneratedOrNot", params);
	}
}
