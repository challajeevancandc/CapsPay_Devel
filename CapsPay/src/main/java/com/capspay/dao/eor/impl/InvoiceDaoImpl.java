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

import com.capspay.dao.eor.InvoiceDao;
import com.capspay.dto.eor.InvoiceGroupDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.gtn.PostGtnDto;
import com.capspay.model.gtn.InvoiceGroup;
import com.capspay.utils.ApplicationConstants;

@Repository
public class InvoiceDaoImpl implements InvoiceDao {
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@PersistenceContext
	private EntityManager entityManager;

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
		if (batchType == null || batchType.length() <= 0 || batchType == ApplicationConstants.EMPTY_STRING) {
			parameters.put("batchType", null);
		} else {
			parameters.put("batchType", batchType);
		}

		if (status == null || status.length() <= 0 || status == ApplicationConstants.EMPTY_STRING) {
			parameters.put("status", null);
		} else {
			parameters.put("status", status);
		}
		parameters.put("showActive", showActive);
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
		List<PreInvoiceAuditDto> invoiceList = sessionTemplate.selectList("invoiceSqlMap.getInvoiceList", parameters);
		return invoiceList;
	}

	public Integer unFinalizeInvoice(Integer invoiceGroupId, Integer userId, Integer procedureReturnCode, Integer isExecutivePay) {
		/*
		 * Map<String, Object> parameters = new HashMap<String, Object>();
		 * parameters.put("invoiceGroupId", invoiceGroupId);
		 * parameters.put("userId", userId);
		 * parameters.put("procedureReturnCode", procedureReturnCode);
		 */

		if ("1".equals(isExecutivePay)) {
			Query query = entityManager.createNativeQuery("EXEC capspay.usp_unfinalize_executive_invoice_group :invoiceGroupId, :userId, :procedureReturnCode");
			query.setParameter("invoiceGroupId", invoiceGroupId);
			query.setParameter("userId", userId);
			query.setParameter("procedureReturnCode", procedureReturnCode);
			query.executeUpdate();
			return query.getFirstResult();
			// result =
			// sessionTemplate.selectOne("invoiceSqlMap.unfinalizeInvoiceGroup",
			// parameters);
		} else {
			Query query = entityManager.createNativeQuery("EXEC capspay.usp_unfinalize_invoice_group :invoiceGroupId, :userId, :procedureReturnCode");
			query.setParameter("invoiceGroupId", invoiceGroupId);
			query.setParameter("userId", userId);
			query.setParameter("procedureReturnCode", procedureReturnCode);
			query.executeUpdate();
			return query.getFirstResult();
			// result =
			// sessionTemplate.selectOne("invoiceSqlMap.unfinalizeExecutiveInvoiceGroup",
			// parameters);
		}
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

		invoiceListCount = sessionTemplate.selectOne("invoiceSqlMap.getInvoiceListCount", parameters);
		return invoiceListCount;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	@Override
	public InvoiceGroupDto getInvoiceGroupById(Long invoiceGroupId) {
		logger.info("InvoiceDaoImpl -> getInvoiceGroupById");
		InvoiceGroupDto invoiceGroup = null;
		List<InvoiceGroupDto> resultList;
		try {
			resultList = sessionTemplate.selectList("invoiceSqlMap.getInvoiceGroupById", invoiceGroupId);
			if (resultList.size() > 0) {
				invoiceGroup = resultList.get(0);
			}
		} catch (Exception e) {
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
		}
		return invoiceGroup;
	}

	@Override
	public Long getReportGroupByProjectId(Integer projectId) {
		logger.info("InvoiceDaoImpl -> getInvoiceGroupById");
		Long reportGroupId = null;
		try {
			reportGroupId = sessionTemplate.selectOne("invoiceSqlMap.getReportGroupByProjectId", projectId);
		} catch (Exception e) {
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
		}
		return reportGroupId;
	}

	@Override
	public InvoiceGroup updateInvoiceGroup(InvoiceGroup invoiceGroup) throws Exception {
		logger.info("InvoiceDaoImpl -> updateInvoiceGroup");
		invoiceGroup = entityManager.merge(invoiceGroup);
		return invoiceGroup;
	}

	@Override
	public int updateInvoiceGroupPayDate(long invoiceGroupId, String payDate, long userId) {
		logger.info("InvoiceDaoImpl -> updateInvoiceGroupPayDate");
		int updated = 0;
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("updateUser", userId);
		params.put("payDate", payDate);
		updated = sessionTemplate.update("invoiceSqlMap.updateInvoiceGroupPayDateForCheckPrint", params);
		return updated;
	}

	@Override
	public PostGtnDto runPostGtnByInvoiceGroupId(PostGtnDto postGtnDto) {
		logger.info("InvoiceDaoImpl -> runPostGtnByInvoiceGroupId");
		try {
			Map<String, Object> params = new HashMap<String, Object>();
			params.put("invoiceGroupId", postGtnDto.getInvoiceGroupId());
			params.put("updateUser", postGtnDto.getUpdateUser());
			params.put("isFinalized", postGtnDto.getIsFinalized());
			params.put("returnCode", null);
			params.put("errorMessage", null);
			
			sessionTemplate.selectOne("preInvoiceAuditSqlMap.runPostGtnByInvoiceGroupId", params);
			
			postGtnDto.setProcedureReturnCode(Integer.parseInt(params.get("returnCode").toString()));
			postGtnDto.setErrorMessage(params.get("errorMessage") !=  null ? params.get("errorMessage").toString() : null);
		} catch (Exception e) {
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
		}
		return postGtnDto;
	}

	@Override
	public void detachInvoiceGroup(InvoiceGroup invoiceGroup) {
		logger.info("InvoiceDaoImpl -> detachInvoiceGroup");
		entityManager.flush();
		entityManager.detach(invoiceGroup);
	}
}
