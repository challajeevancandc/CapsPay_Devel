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
			System.out.println("eorId "+eorId);
			System.out.println("invoiceGroupId "+invoiceGroupId);
			System.out.println("invoiceNumber "+ invoiceNumber);
			System.out.println("batchId "+ batchId);
			System.out.println("officeId "+ officeId);
			System.out.println("clientId "+ clientId);
			System.out.println("projectId "+ projectId);
			System.out.println("showActive "+ showActive);
			System.out.println("loginUserId "+ loginUserId);
			System.out.println("searchStartDate "+ searchStartDate);
			System.out.println("searchEndDate "+ searchEndDate);
			System.out.println("pageOffset "+ pageOffset);
			System.out.println("pageLimit "+ pageLimit); 

		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("eorId",eorId);
		parameters.put("invoiceGroupId",invoiceGroupId);
		parameters.put("invoiceNumber", invoiceNumber);
		parameters.put("batchId", batchId);
		parameters.put("officeId", officeId);
		parameters.put("clientId", clientId);
		parameters.put("projectId", projectId);
		parameters.put("showActive", showActive);
		parameters.put("loginUserId", loginUserId);
/*		parameters.put("searchStartDate", searchStartDate);
		parameters.put("searchEndDate", searchEndDate);*/
		parameters.put("pageOffset", 0);
		parameters.put("pageLimit", 25);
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
	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
}
