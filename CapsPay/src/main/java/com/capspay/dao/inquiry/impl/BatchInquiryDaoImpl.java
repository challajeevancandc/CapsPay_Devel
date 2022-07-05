package com.capspay.dao.inquiry.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_SPACE;
import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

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

@Repository
public class BatchInquiryDaoImpl implements BatchInquiryDao {

	private static final Logger logger = LoggerFactory.getLogger(BatchInquiryDaoImpl.class);
	@Autowired
	private SqlSessionTemplate rptSessionTemplate;
	
	@Override
	public List<BatchInquiryDto> getBatchInquiryList(Integer batchId, Integer clientId, Integer projectId, String batchStatus, String invoiceNumber, Integer officeId, Integer allInvoice, String invoiceDateFrom,
			String invoiceDateTo, Integer allDue, String dueDateFrom, String dueDateTo, Integer allTrans, String transactionDateFrom, String transactionDateTo, String sortColumn, String sortOrder, Integer pageOffset, Integer pageLimit) {
		
		logger.info("BatchInquiryDaoImpl -> getBatchInquiryList");
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("batchId", batchId);
		parameters.put("clientId", clientId);
		parameters.put("projectId", projectId);
		parameters.put("batchStatus", (batchStatus == null || batchStatus.equals(EMPTY_STRING)) ? "All" : batchStatus);
		parameters.put("invoiceNumber", (invoiceNumber == null || invoiceNumber.equals(EMPTY_STRING)) ? null : invoiceNumber);
		parameters.put("officeId", officeId == null || officeId == 0 ? null : officeId);
		parameters.put("allInvoice", allInvoice == null || allInvoice == 0 ? null : allInvoice);
		parameters.put("invoiceDateFrom", (invoiceDateFrom == null || invoiceDateFrom.equals(EMPTY_STRING)) ? null : invoiceDateFrom);
		parameters.put("invoiceDateTo", (invoiceDateTo == null || invoiceDateTo.equals(EMPTY_STRING)) ? null : invoiceDateTo);
		parameters.put("allDue", allDue == null || allDue == 0 ? null : allDue);
		parameters.put("dueDateFrom", (dueDateFrom == null || dueDateFrom.equals(EMPTY_STRING)) ? null : dueDateFrom);
		parameters.put("dueDateTo", (dueDateTo == null || dueDateTo.equals(EMPTY_STRING)) ? null : dueDateTo);
		parameters.put("allTrans", allTrans == null || allTrans == 0 ? null : allTrans);
		parameters.put("transactionDateFrom", (transactionDateFrom == null || transactionDateFrom.equals(EMPTY_STRING)) ? null : transactionDateFrom);
		parameters.put("transactionDateTo", (transactionDateTo == null || transactionDateTo.equals(EMPTY_STRING)) ? null : transactionDateTo);
		parameters.put("sortCol", sortColumn + EMPTY_SPACE + sortOrder);
		parameters.put("pageOffset", pageOffset);
		parameters.put("pageLimit", pageLimit);
		
		List<BatchInquiryDto> batchInquiryList = rptSessionTemplate.selectList("batchInquirySqlMap.getBatchInquiryList", parameters);
		
		return batchInquiryList;
	}
	
	
	public List<ProjectHeaderComboDto> getProjectComboListByClientId(final Integer clientId) {
		logger.info("BatchInquiryDaoImpl -> getProjectComboListByClientId");
		List<ProjectHeaderComboDto> projectHeaderComboDto = new ArrayList<ProjectHeaderComboDto>();
		try {
			projectHeaderComboDto = rptSessionTemplate.selectList("batchInquirySqlMap.getProjectComboListByClientId", clientId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return projectHeaderComboDto;
	}

}
