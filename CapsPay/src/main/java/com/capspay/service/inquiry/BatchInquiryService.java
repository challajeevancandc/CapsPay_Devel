package com.capspay.service.inquiry;

import java.util.List;

import com.capspay.dto.combo.ProjectHeaderComboDto;
import com.capspay.dto.inquiry.BatchInquiryDto;

public interface BatchInquiryService {

	public List<BatchInquiryDto> getBatchInquiryList(Integer batchId, Integer clientId, Integer projectId, String batchStatus, String invoiceNumber, Integer officeId, Integer allInvoice, String invoiceDateFrom,
			String invoiceDateTo, Integer allDue, String dueDateFrom, String dueDateTo, Integer allTrans, String transactionDateFrom, String transactionDateTo, String sortColumn, String sortOrder, Integer pageOffset, Integer pageLimit) throws Exception;
	public List<ProjectHeaderComboDto> getProjectComboListByClientId(final Integer clientId) throws Exception;
}
