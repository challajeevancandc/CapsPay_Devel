package com.capspay.dao.eor.impl;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.eor.PreInvoiceAuditDao;
import com.capspay.dto.common.NoteDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.eor.TimeCardMessageDto;

@Repository
public class PreInvoiceAuditDaoImpl implements PreInvoiceAuditDao {
	
	private static final Logger logger = LoggerFactory.getLogger(PreInvoiceAuditDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Override
	public List<PreInvoiceAuditDto> getPreInvoiceAuditList(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit, String batchType, String status) {
		
		logger.info("PreInvoiceAuditDaoImpl -> getPreInvoiceAuditList");
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("eorId", eorId);
		parameters.put("invoiceGroupId", invoiceGroupId);
		parameters.put("invoiceNumber", invoiceNumber);
		parameters.put("batchId", batchId);
		parameters.put("officeId", officeId);
		parameters.put("clientId", clientId);
		parameters.put("projectId", projectId);
		parameters.put("loginUserId", loginUserId);
		parameters.put("batchType", batchType);
		parameters.put("status", status);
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
		
		List<PreInvoiceAuditDto> preInvoiceList = sessionTemplate.selectList("preInvoiceAuditSqlMap.getPreInvoiceAuditList", parameters);
		return preInvoiceList;
	}
	
	
	
	@Override
	public Integer updateDueDateOfInvoiceGroup(String payDate,Integer updateUser, Long invoiceGroupId) {
		logger.info("PreInvoiceAuditDaoImpl -> updateDueDateOfInvoiceGroup");
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("payDate", payDate);
		parameterMap.put("updateUser", updateUser);
		parameterMap.put("invoiceGroupId", invoiceGroupId);
		return sessionTemplate.update("preInvoiceAuditSqlMap.updateDueDateOfInvoiceGroup", parameterMap);
	}
	
	@Override
	public Integer unconsolidateInvoiceGroup(Long invoiceGroupId, Integer updateUser, Integer procedureReturnCode) {
		logger.info("PreInvoiceAuditDaoImpl -> unconsolidateInvoiceGroup");
		Query query = entityManager.createNativeQuery("EXEC caps_pay_payroll_DEV.dbo.usp_unconsol_invoice_group :invoiceGroupId, :updateUser, :procedureReturnCode"); // has to be Pointed to redesign DB
		query.setParameter("invoiceGroupId", invoiceGroupId);
		query.setParameter("updateUser", updateUser);
		query.setParameter("procedureReturnCode", procedureReturnCode);
		query.executeUpdate();
		return query.getFirstResult();
	}
	
	@Override
	public Integer finalizeInvoiceGroup(Long invoiceGroupId, Integer updateUser, Integer procedureReturnCode) {
		logger.info("PreInvoiceAuditDaoImpl -> finalizeInvoiceGroup");
		
		Query query = entityManager.createNativeQuery("EXEC capspay.usp_finalize_invoice_group :invoiceGroupId, :updateUser, :procedureReturnCode");
		query.setParameter("invoiceGroupId", invoiceGroupId);
		query.setParameter("updateUser", updateUser);
		query.setParameter("procedureReturnCode", procedureReturnCode);
		query.executeUpdate();
		return query.getFirstResult();
	}
	
	@Override
	public List<TimeCardMessageDto> getMessagesOrWarnings(Long invoiceGroupId) {
		logger.info("PreInvoiceAuditDaoImpl -> getMessagesOrWarnings");
		return sessionTemplate.selectList("preInvoiceAuditSqlMap.getMessagesOrWarnings", invoiceGroupId);
	}
	
	@Override
	public List<NoteDto> getInvoiceNotes(Long invoiceGroupId) {
		logger.info("PreInvoiceAuditDaoImpl -> getInvoiceNotes");
		return sessionTemplate.selectList("preInvoiceAuditSqlMap.getInvoiceNotes", invoiceGroupId);
	}
	
	@Override
	public Integer getPreInvoiceAuditListCount(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit, String batchType, String status) {
		logger.info("PreInvoiceAuditDaoImpl -> getPreInvoiceAuditList");
		
		Integer preInvoiceAuditListCount = 0;
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("eorId", eorId);
		parameters.put("invoiceGroupId", invoiceGroupId);
		parameters.put("invoiceNumber", invoiceNumber);
		parameters.put("batchId", batchId);
		parameters.put("officeId", officeId);
		parameters.put("clientId", clientId);
		parameters.put("projectId", projectId);
		parameters.put("loginUserId", loginUserId);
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
		parameters.put("pageOffset", null);
		parameters.put("pageLimit", null);
		
		preInvoiceAuditListCount =  sessionTemplate.selectOne("preInvoiceAuditSqlMap.getPreInvoiceAuditListCount", parameters);
		return preInvoiceAuditListCount;
	}

	
	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
