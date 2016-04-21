package com.capspay.dao.inquiry.impl;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.inquiry.BatchInquiryDao;
import com.capspay.dto.combo.ProjectHeaderComboDto;
import com.capspay.dto.inquiry.BatchInquiryDto;
import com.capspay.utils.ApplicationConstants;

@Repository
public class BatchInquiryDaoImpl implements BatchInquiryDao {

	private static final Logger logger = LoggerFactory.getLogger(BatchInquiryDaoImpl.class);
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Override
	public List<BatchInquiryDto> getBatchInquiryList(Integer batchId, Integer clientId, Integer projectId, String batchStatus, String invoiceNumber, Integer officeId, Integer allInvoice, String invoiceDateFrom,
			String invoiceDateTo, Integer allDue, String dueDateFrom, String dueDateTo, Integer allTrans, String transactionDateFrom, String transactionDateTo, String sortColumn, String sortOrder, Integer pageOffset, Integer pageLimit) {
		
		logger.info("BatchInquiryDaoImpl -> getBatchInquiryList");
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("batchId", batchId);
		parameters.put("clientId", clientId);
		parameters.put("projectId", projectId);
		parameters.put("batchStatus", batchStatus == ApplicationConstants.EMPTY_STRING ? '*' : batchStatus);
		parameters.put("invoiceNumber", invoiceNumber == ApplicationConstants.EMPTY_STRING ? null : invoiceNumber);
		parameters.put("officeId", officeId);
		parameters.put("allInvoice", allInvoice);
		parameters.put("invoiceDateFrom", invoiceDateFrom == ApplicationConstants.EMPTY_STRING ? null : invoiceDateFrom);
		parameters.put("invoiceDateTo", invoiceDateTo == ApplicationConstants.EMPTY_STRING ? null : invoiceDateTo);
		parameters.put("allDue", allDue);
		parameters.put("dueDateFrom", dueDateFrom == ApplicationConstants.EMPTY_STRING ? null : dueDateFrom);
		parameters.put("dueDateTo", dueDateTo == ApplicationConstants.EMPTY_STRING ? null : dueDateTo);
		parameters.put("allTrans", allTrans);
		parameters.put("transactionDateFrom", transactionDateFrom == ApplicationConstants.EMPTY_STRING ? null : transactionDateFrom);
		parameters.put("transactionDateTo",transactionDateTo == ApplicationConstants.EMPTY_STRING ? null : transactionDateTo);
		parameters.put("sortCol", sortColumn +" "+sortOrder);
		parameters.put("pageOffset", pageOffset);
		parameters.put("pageLimit", pageLimit);
		
		
		List<BatchInquiryDto> batchInquiryList = sessionTemplate.selectList("batchInquirySqlMap.getBatchInquiryList", parameters);
		
		return batchInquiryList;
	}
	
	
	public List<ProjectHeaderComboDto> getProjectComboListByClientId(final Integer clientId) {
		logger.info("BatchInquiryDaoImpl -> getProjectComboListByClientId");
		List<ProjectHeaderComboDto> projectHeaderComboDto = new ArrayList<ProjectHeaderComboDto>();
		try {
			projectHeaderComboDto = sessionTemplate.selectList("batchInquirySqlMap.getProjectComboListByClientId", clientId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return projectHeaderComboDto;
	}

}
