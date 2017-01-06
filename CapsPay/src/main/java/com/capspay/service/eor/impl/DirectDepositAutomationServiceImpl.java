package com.capspay.service.eor.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.DirectDepositAutomationDao;
import com.capspay.dto.eor.DirectDepositAutomationDto;
import com.capspay.service.eor.DirectDepositAutomationService;
import com.capspay.utils.Filter;
import com.capspay.utils.JsonUtil;

@Transactional
@Service(value = "directDepositAutomationService")
public class DirectDepositAutomationServiceImpl implements DirectDepositAutomationService {
private static final Logger logger = LoggerFactory.getLogger(DirectDepositAutomationServiceImpl.class);
	
	@Autowired
	DirectDepositAutomationDao directDepositAutomationDao; 
	
	@Override
	public List<DirectDepositAutomationDto> getDirectDepositAutomationList(Integer bankId, Integer pageOffset, String sortColumn, String sortOrder, Integer pageLimit, String filter) throws Exception {
		logger.info("DirectDepositAutomationServiceImpl -> getDirectDepositAutomationList");
		try {
			StringBuilder filterParams = getFilterParams(filter);
			List<DirectDepositAutomationDto> directDepositAutomationList = directDepositAutomationDao.getDirectDepositAutomationList(bankId, pageOffset, sortColumn, sortOrder, pageLimit, filterParams.toString());
			return directDepositAutomationList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	private StringBuilder getFilterParams(String filterParam) {

		StringBuilder filterParams = new StringBuilder();

		if (filterParam != null && !filterParam.isEmpty()) {

			List<Filter> filterList = JsonUtil.getJsonFilterObject(filterParam);

			for (Filter filter : filterList) {
				if ("checkNumber".equals(filter.getProperty())) {
					filterParams.append(" AND checkNumber LIKE '%" + filter.getValue() + "%'");
				} else if ("employeeName".equals(filter.getProperty())) {
					filterParams.append(" AND employeeName LIKE '%" + filter.getValue() + "%'");
				} else if ("ssn".equals(filter.getProperty())) {
					filterParams.append(" AND ssn LIKE '%" + filter.getValue() + "%'");
				} else if ("amCustomerNumber".equals(filter.getProperty())) {
					filterParams.append(" AND amCustomerNumber LIKE '%" + filter.getValue() + "%'");
				} else if ("invoiceGroupId".equals(filter.getProperty())) {
					filterParams.append(" AND invoiceGroupId LIKE '%" + filter.getValue() + "%'");
				} else if ("invoiceId".equals(filter.getProperty())) {
					filterParams.append(" AND invoiceId LIKE '%" + filter.getValue() + "%'");
				} else if ("batchId".equals(filter.getProperty())) {
					filterParams.append(" AND batchId LIKE '%" + filter.getValue() + "%'");
				} else if ("checkAmount".equals(filter.getProperty())) {
					filterParams.append(" AND checkAmount LIKE '%" + filter.getValue() + "%'");
				}
			}
		} else {
			filterParams.append(EMPTY_STRING);
		}
		return filterParams;
	}
}
