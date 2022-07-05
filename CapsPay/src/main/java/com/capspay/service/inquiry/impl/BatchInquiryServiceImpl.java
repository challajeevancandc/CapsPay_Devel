package com.capspay.service.inquiry.impl;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.inquiry.BatchInquiryDao;
import com.capspay.dto.combo.ProjectHeaderComboDto;
import com.capspay.dto.inquiry.BatchInquiryDto;
import com.capspay.service.inquiry.BatchInquiryService;

@Transactional
@Service(value = "batchInquiryService")
public class BatchInquiryServiceImpl implements BatchInquiryService {
	private static final Logger logger = LoggerFactory.getLogger(BatchInquiryServiceImpl.class);

	@Autowired
	BatchInquiryDao batchInquiryDao;

	@Override
	public List<BatchInquiryDto> getBatchInquiryList(Integer batchId, Integer clientId, Integer projectId, String batchStatus, String invoiceNumber, Integer officeId, Integer allInvoice, String invoiceDateFrom,
			String invoiceDateTo, Integer allDue, String dueDateFrom, String dueDateTo, Integer allTrans, String transactionDateFrom, String transactionDateTo, String sortColumn, String sortOrder, Integer pageOffset, Integer pageLimit) throws Exception {
		logger.info("BatchInquiryServiceImpl -> getBatchInquiryList");
		try {
			List<BatchInquiryDto> batchInquiryList = batchInquiryDao.getBatchInquiryList(batchId, clientId, projectId, batchStatus, invoiceNumber, officeId, allInvoice, invoiceDateFrom, invoiceDateTo, allDue, dueDateFrom, dueDateTo, allTrans, transactionDateFrom, transactionDateTo, sortColumn, sortOrder, pageOffset, pageLimit);
			
			return batchInquiryList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	public List<ProjectHeaderComboDto> getProjectComboListByClientId(final Integer clientId) throws Exception {
		logger.info("BatchInquiryServiceImpl -> getProjectComboListByClientId");
		try {
			List<ProjectHeaderComboDto> projectHeaderComboDto = batchInquiryDao.getProjectComboListByClientId(clientId);
			return projectHeaderComboDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
}
