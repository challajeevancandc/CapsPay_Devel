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
import com.capspay.dto.gtn.PostGtnDto;
import com.capspay.model.gtn.Invoice;
import com.capspay.model.gtn.InvoiceGroup;
import com.capspay.utils.ApplicationConstants;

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
		parameters.put("batchType", (batchType == ApplicationConstants.EMPTY_STRING ? null : batchType));
		parameters.put("status", (status == ApplicationConstants.EMPTY_STRING ? null : status));
		parameters.put("loginUserId", loginUserId);


		if (searchStartDate == null || searchStartDate.length() <= 0 || searchStartDate == ApplicationConstants.EMPTY_STRING) {
			parameters.put("searchStartDate", null);
		} else {
			parameters.put("searchStartDate", searchStartDate);
		}
		
		if (searchEndDate == null || searchEndDate.length() <= 0 || searchEndDate == ApplicationConstants.EMPTY_STRING) {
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
		Query query = entityManager.createNativeQuery("EXEC capspay.usp_unconsol_invoice_group :invoiceGroupId, :updateUser, :procedureReturnCode"); 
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
		parameters.put("batchType", (batchType == ApplicationConstants.EMPTY_STRING ? null : batchType));
		parameters.put("status", (status == ApplicationConstants.EMPTY_STRING ? null : status));
		parameters.put("loginUserId", loginUserId);
		
		if (searchStartDate == null || searchStartDate.length() <= 0 || searchStartDate == ApplicationConstants.EMPTY_STRING) {
			parameters.put("searchStartDate", null);
		} else {
			parameters.put("searchStartDate", searchStartDate);
		}
		
		if (searchEndDate == null || searchEndDate.length() <= 0 || searchEndDate == ApplicationConstants.EMPTY_STRING) {
			parameters.put("searchEndDate", null);
		} else {
			parameters.put("searchEndDate", searchEndDate);
		}
		parameters.put("pageOffset", null);
		parameters.put("pageLimit", null);
		
		preInvoiceAuditListCount =  sessionTemplate.selectOne("preInvoiceAuditSqlMap.getPreInvoiceAuditListCount", parameters);
		return preInvoiceAuditListCount;
	}

	
	@Override
	public InvoiceGroup saveOrUpdateInvoiceGroup(InvoiceGroup invoiceGroup) {
		logger.info("PreInvoiceAuditDaoImpl -> saveOrUpdateInvoiceGroup");
		invoiceGroup = entityManager.merge(invoiceGroup);
		entityManager.flush();
		return invoiceGroup;
	}
	
	@Override
	public Invoice saveOrUpdateInvoice(Invoice invoice) {
		logger.info("PreInvoiceAuditDaoImpl -> saveOrUpdateInvoice");
		invoice = entityManager.merge(invoice);
		entityManager.flush();
		return invoice;
	}
	
	@Override
	public void updateTimecardGrossDefaults(Long batchId) {
		logger.info("PreInvoiceAuditDaoImpl -> updateTimecardGrossDefaults");
		sessionTemplate.update("preInvoiceAuditSqlMap.updateTimecardGrossDefaults", batchId);
	}
	
	@Override
	public String getCapsInvoiceSequenceNumber() {
		return sessionTemplate.selectOne("preInvoiceAuditSqlMap.getCapsInvoiceSequenceNumber");
	}

	@Override
	public String getPaiInvoiceSequenceNumber() {
		return sessionTemplate.selectOne("preInvoiceAuditSqlMap.getPaiInvoiceSequenceNumber");
	}
	
	@Override
	public int runPreGtnByInvoiceGroupId(final Long invoiceGroupId, final Integer updateUser, int isFinalized) {
		int returnCode;
		try {
			Map<String, Object> params = new HashMap<String, Object>();
			params.put("invoiceGroupId", invoiceGroupId);
			params.put("updateUser", updateUser);
			params.put("isFinalized", isFinalized);
			params.put("returnCode", null);
			
			sessionTemplate.selectOne("preInvoiceAuditSqlMap.runPreGtnByInvoiceGroupId", params);
			
			returnCode = Integer.parseInt(params.get("returnCode").toString());
		} catch (Exception e) {
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
			returnCode = -1;
		}
		return returnCode;
	}
	
	@Override
	public void deleteInvoiceMessage(final Long invoiceGroupId) {
		logger.info("PreInvoiceAuditDaoImpl -> deleteInvoiceMessage");
		sessionTemplate.delete("preInvoiceAuditSqlMap.deleteInvoiceMessage", invoiceGroupId);
	}
	
	

	@Override
	public void createPaySheetsByInvoiceGroup(final Long invoiceGroupId, final Integer updateUser, final String payDate) {
		logger.info("PreInvoiceAuditDaoImpl -> createPaySheetsByInvoiceGroup");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("updateUser", updateUser);
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("payDate", payDate);
		
		sessionTemplate.update("preInvoiceAuditSqlMap.createPaySheetsByInvoiceGroup", params);
	}
	
	@Override
	public PostGtnDto runPostGtnByInvoiceGroupId(PostGtnDto postGtnDto) {
		logger.info("PreInvoiceAuditDaoImpl -> runPostGtnByInvoiceGroupId");
		try {
			Map<String, Object> params = new HashMap<String, Object>();
			params.put("invoiceGroupId", postGtnDto.getInvoiceGroupId());
			params.put("updateUser", postGtnDto.getUpdateUser());
			params.put("isFinalized", postGtnDto.getIsFinalized());
			params.put("returnCode", null);
			params.put("errorMessage", "");

			sessionTemplate.selectOne("preInvoiceAuditSqlMap.runPostGtnByInvoiceGroupId", params);

			postGtnDto.setProcedureReturnCode(Integer.parseInt(params.get("returnCode").toString()));
			if (params.get("errorMessage") != null) {
				postGtnDto.setErrorMessage(params.get("errorMessage").toString());	
			} else {
				postGtnDto.setErrorMessage("");
			}
			
		} catch (Exception e) {
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
		}
		return postGtnDto;
	}
	
	@Override
	public void updateTaxIdsByInvoiceGroup(final Long invoiceGroupId, final Integer updateUser) {
		logger.info("PreInvoiceAuditDaoImpl -> updateTaxIdsByInvoiceGroup");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("updateUser", updateUser);
		params.put("invoiceGroupId", invoiceGroupId);
		
		sessionTemplate.update("preInvoiceAuditSqlMap.updateTaxIdsByInvoiceGroup", params);
	}
	
	@Override
	public PostGtnDto runSplitBillingByInvGroup(PostGtnDto postGtnDto) {
		logger.info("PreInvoiceAuditDaoImpl -> runSplitBillingByInvGroup");
		try {
			Map<String, Object> params = new HashMap<String, Object>();
			params.put("invoiceGroupId", postGtnDto.getInvoiceGroupId());
			params.put("updateUser", postGtnDto.getUpdateUser());
			params.put("isRecalcBilling", 0);
			params.put("returnCode", null);
			params.put("errorMessage", "");

			sessionTemplate.selectOne("preInvoiceAuditSqlMap.runSplitBillingByInvGroup", params);

			postGtnDto.setProcedureReturnCode(Integer.parseInt(params.get("returnCode").toString()));
			if (params.get("errorMessage") != null) {
				postGtnDto.setErrorMessage(params.get("errorMessage").toString());	
			} else {
				postGtnDto.setErrorMessage("");
			}
			
		} catch (Exception e) {
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
		}
		return postGtnDto;
	}
	
	@Override
	public void updateTimecardsWithPaySheetByInvoiceGroup(Long invoiceGroupId, Integer updateUser) {
		logger.info("PreInvoiceAuditDaoImpl -> updateTimecardsWithPaySheetByInvoiceGroup");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("updateUser", updateUser);
		
		sessionTemplate.update("preInvoiceAuditSqlMap.updateTimecardsWithPaySheetByInvoiceGroup", params);
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	

}
