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
	public List<PreInvoiceAuditDto> getInvoiceList(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, String batchType, String status, Integer showActive, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit) {
		logger.info("InvoiceDaoImpl -> getInvoiceList");

		
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("eorId", eorId);
		parameters.put("invoiceGroupId", invoiceGroupId);
		parameters.put("invoiceNumber", invoiceNumber);
		parameters.put("batchId", batchId);
		parameters.put("officeId", officeId);
		parameters.put("clientId", clientId);
		parameters.put("projectId", projectId);
		if (batchType == null || batchType.length() <= 0 || batchType == "") {
			parameters.put("batchType", null);
		} else {
			parameters.put("batchType", batchType);
		}

		if (status == null || status.length() <= 0 || status == "") {
			parameters.put("status", null);
		} else {
			parameters.put("status", status);
		}
		parameters.put("showActive", showActive);
		parameters.put("loginUserId", loginUserId);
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
		parameters.put("pageOffset", pageOffset);
		parameters.put("pageLimit", pageLimit);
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
		return result;
	}
	
	public Integer updateInvoiceGroupOnHold(String invoiceGroups, Integer isOnHold) {
		Integer result;
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("invoiceGroups", invoiceGroups);
		parameters.put("isOnHold", isOnHold);
		result = sessionTemplate.selectOne("invoiceSqlMap.updateInvoiceGroupOnHold", parameters);
		return result;
	}
	
	@Override
	public Integer getInvoiceListCount(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, String batchType, String status, Integer showActive, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit) {
		logger.info("InvoiceDaoImpl -> getInvoiceList");
       
		Integer invoiceListCount = 0;
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("eorId", eorId);
		parameters.put("invoiceGroupId", invoiceGroupId);
		parameters.put("invoiceNumber", invoiceNumber);
		parameters.put("batchId", batchId);
		parameters.put("officeId", officeId);
		parameters.put("clientId", clientId);
		parameters.put("projectId", projectId);
		parameters.put("batchType", batchType);
		parameters.put("status", status);
		parameters.put("showActive", showActive);
		parameters.put("loginUserId", loginUserId);
		parameters.put("pageOffset", null);
		parameters.put("pageLimit", null);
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
		
		invoiceListCount =  sessionTemplate.selectOne("invoiceSqlMap.getInvoiceListCount", parameters);
		return invoiceListCount;
	}
	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
}
