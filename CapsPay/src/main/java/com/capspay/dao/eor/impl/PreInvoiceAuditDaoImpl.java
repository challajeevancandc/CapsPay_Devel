package com.capspay.dao.eor.impl;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.eor.PreInvoiceAuditDao;
import com.capspay.dto.eor.PreInvoiceAuditDto;

@Repository
public class PreInvoiceAuditDaoImpl implements PreInvoiceAuditDao {
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	private static final Logger logger = LoggerFactory.getLogger(PreInvoiceAuditDaoImpl.class);

	@Override
	public List<PreInvoiceAuditDto> getPreInvoiceAuditList(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit) {
		logger.info("PreInvoiceAuditDaoImpl -> getPreInvoiceAuditList");
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("eorId",eorId);
		parameters.put("invoiceGroupId",invoiceGroupId);
		parameters.put("invoiceNumber", invoiceNumber);
		parameters.put("batchId", batchId);
		parameters.put("officeId", officeId);
		parameters.put("clientId", clientId);
		parameters.put("projectId", projectId);
		parameters.put("loginUserId", loginUserId);
		parameters.put("searchStartDate", searchStartDate);
		parameters.put("searchEndDate", searchEndDate);
		parameters.put("pageOffset", pageOffset);
		parameters.put("pageLimit", pageLimit);
		
		List<PreInvoiceAuditDto> preInvoiceList = sessionTemplate.selectList("preInvoiceAuditSqlMap.getPreInvoiceAuditList", parameters);
		return preInvoiceList;
	}
	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
 
}
