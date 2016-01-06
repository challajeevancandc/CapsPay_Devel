package com.capspay.dao.eor.impl;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.eor.InvoiceDao;
import com.capspay.dto.eor.PreInvoiceAuditDto;

@Repository
public class InvoiceDaoImpl implements InvoiceDao {
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	private static final Logger logger = LoggerFactory.getLogger(InvoiceDaoImpl.class);

	@Override
	public List<PreInvoiceAuditDto> getInvoiceList(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, Integer showActive, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit) {
		logger.info("InvoiceDaoImpl -> getInvoiceList");

		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("eorId", eorId);
		parameters.put("invoiceGroupId", invoiceGroupId);
		parameters.put("invoiceNumber", invoiceNumber);
		parameters.put("batchId", batchId);
		parameters.put("officeId", officeId);
		parameters.put("clientId", clientId);
		parameters.put("projectId", projectId);
		parameters.put("showActive", showActive);
		parameters.put("loginUserId", loginUserId);
		parameters.put("pageOffset", pageOffset);
		parameters.put("pageLimit", pageLimit);
		if (searchStartDate == null || searchStartDate.length() <= 0 || searchStartDate == "") {
			parameters.put("searchStartDate", null);
		} else {
			parameters.put("searchStartDate", searchStartDate);
		}

		if (searchEndDate == null || searchEndDate.length() <= 0 || searchEndDate == "") {
			parameters.put("searchEndDate", null);
		} else {
			parameters.put("searchEndDate", searchEndDate);
		}
		List<PreInvoiceAuditDto> invoiceList = sessionTemplate.selectList("invoiceSqlMap.getInvoiceList", parameters);
		return invoiceList;
	}
	
	public Integer unFinalizeInvoice(Integer invoiceGroupId, Integer userId, Integer procedureReturnCode, Integer isExecutivePay) {
		Integer result;
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("invoiceGroupId", invoiceGroupId);
		parameters.put("userId", userId);
		parameters.put("procedureReturnCode", procedureReturnCode);
		
		if ("1".equals(isExecutivePay)) {
			result = sessionTemplate.selectOne("invoiceSqlMap.unfinalizeInvoiceGroup", parameters);
		} else {
			result = sessionTemplate.selectOne("invoiceSqlMap.unfinalizeExecutiveInvoiceGroup", parameters);
		}
		System.out.println("the result is :" +result);
		return result;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
}
