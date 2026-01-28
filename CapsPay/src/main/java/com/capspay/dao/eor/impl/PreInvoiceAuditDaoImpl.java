package com.capspay.dao.eor.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import com.capspay.dto.eor.InvoiceGroupStatusDto;
import com.capspay.utils.CommonUtil;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.apache.ibatis.session.TransactionIsolationLevel;
import org.apache.commons.lang3.StringUtils;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.PreInvoiceAuditDao;
import com.capspay.dto.common.NoteDto;
import com.capspay.dto.eor.NetCalcDetailsDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.dto.gtn.GtnInvoiceGroupTotalsDto;
import com.capspay.dto.gtn.PostGtnDto;
import com.capspay.model.gtn.Invoice;
import com.capspay.model.gtn.InvoiceGroup;
import com.capspay.model.gtn.InvoiceGroupTotals;


@Repository
public class PreInvoiceAuditDaoImpl implements PreInvoiceAuditDao {
	
	private static final Logger logger = LoggerFactory.getLogger(PreInvoiceAuditDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Autowired
	private SqlSessionTemplate rptSessionTemplate;
	
	@Autowired
	CommonDao commonDao;
	
	@Override
	public List<PreInvoiceAuditDto> getPreInvoiceAuditList(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer showAutoMode, Integer clientId, Integer projectId, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit, String batchType, String status) {
		
		logger.info("PreInvoiceAuditDaoImpl -> getPreInvoiceAuditList");
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("eorId", eorId);
		parameters.put("invoiceGroupId", invoiceGroupId);
		parameters.put("invoiceNumber", invoiceNumber);
		parameters.put("batchId", batchId);
		parameters.put("officeId", officeId);
		parameters.put("showAutoMode", showAutoMode);
		parameters.put("clientId", clientId);
		parameters.put("projectId", projectId);
		parameters.put("batchType", (batchType == null || batchType.equals(EMPTY_STRING) ? null : batchType));
		parameters.put("status", (status == null || status.equals(EMPTY_STRING) ? null : status));
		parameters.put("loginUserId", loginUserId);


		if (StringUtils.isBlank(searchStartDate)) {
			parameters.put("searchStartDate", null);
		} else {
			parameters.put("searchStartDate", searchStartDate);
		}
		
		if (StringUtils.isBlank(searchEndDate)) {
			parameters.put("searchEndDate", null);
		} else {
			parameters.put("searchEndDate", searchEndDate);
		}
		parameters.put("pageOffset", pageOffset);
		parameters.put("pageLimit", pageLimit);
		
		List<PreInvoiceAuditDto> preInvoiceList =sessionTemplate.selectList("preInvoiceAuditSqlMap.getPreInvoiceAuditList", parameters);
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
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public Integer unConsolidateInvoiceGroup(Long invoiceGroupId, Integer updateUser, Integer procedureReturnCode1) {
		logger.info("PreInvoiceAuditDaoImpl -> unconsolidateInvoiceGroup " + invoiceGroupId);
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("updateUser", updateUser);
		parameters.put("invoiceGroupId", invoiceGroupId);
		parameters.put("procedureReturnCode", procedureReturnCode1);
		sessionTemplate.selectOne("preInvoiceAuditSqlMap.unConsolidateInvoiceGroup", parameters);
		return Integer.parseInt(parameters.get("procedureReturnCode").toString());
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
		return rptSessionTemplate.selectList("preInvoiceAuditSqlMap.getMessagesOrWarnings", invoiceGroupId);
	}
	
	@Override
	public List<NoteDto> getInvoiceNotes(Long invoiceGroupId) {
		logger.info("PreInvoiceAuditDaoImpl -> getInvoiceNotes");
		return rptSessionTemplate.selectList("preInvoiceAuditSqlMap.getInvoiceNotes", invoiceGroupId);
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
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			logger.error(e.getLocalizedMessage());
			returnCode = -1;
		}
		return returnCode;
	}
	
	@Override
	public void deleteInvoiceMessage(final Long invoiceGroupId) {		
		sessionTemplate.delete("preInvoiceAuditSqlMap.deleteInvoiceMessage", invoiceGroupId);
	}

	@Override
	public void createPaySheetsByInvoiceGroup(final Long invoiceGroupId, final Integer updateUser, final String payDate) {
		//logger.info("PreInvoiceAuditDaoImpl -> createPaySheetsByInvoiceGroup");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "GTN", "createPaySheetsByInvoiceGroup", updateUser.toString());
		Map<String, Object> params = new HashMap<String, Object>();
		try {
		params.put("updateUser", updateUser);
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("payDate", payDate);
		sessionTemplate.update("preInvoiceAuditSqlMap.createPaySheetsByInvoiceGroup", params);
		}catch(Exception e){
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+ExceptionUtils.getStackTrace(e), updateUser.toString());
			throw e;
		}
		
	}
	
	@Override
	public void createPaySheetsW4StateByInvoiceGroup(final Long invoiceGroupId, final Integer updateUser, final String payDate) {
		//logger.info("PreInvoiceAuditDaoImpl -> createPaySheetsW4StateByInvoiceGroup");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "GTN", "createPaySheetsW4StateByInvoiceGroup",  updateUser.toString());
		Map<String, Object> params = new HashMap<String, Object>();
		try {
		params.put("updateUser", updateUser);
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("payDate", payDate);
		sessionTemplate.update("preInvoiceAuditSqlMap.createPaySheetsW4StateByInvoiceGroup", params);
		}catch(Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+ExceptionUtils.getStackTrace(e), updateUser.toString());
			throw e;
		}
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
			params.put("errorMessage", EMPTY_STRING);
			params.put("isCheckPrinting", postGtnDto.getIsCheckPrinting());

			sessionTemplate.selectOne("preInvoiceAuditSqlMap.runPostGtnByInvoiceGroupId", params);

			postGtnDto.setProcedureReturnCode(Integer.parseInt(params.get("returnCode").toString()));
			if (params.get("errorMessage") != null) {
				postGtnDto.setErrorMessage(params.get("errorMessage").toString());	
			} else {
				postGtnDto.setErrorMessage(EMPTY_STRING);
			}
			
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			logger.error(e.getLocalizedMessage());
			postGtnDto.setErrorMessage(e.getMessage());
			postGtnDto.setProcedureReturnCode(-1);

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
			params.put("errorMessage", EMPTY_STRING);

			sessionTemplate.selectOne("preInvoiceAuditSqlMap.runSplitBillingByInvGroup", params);

			if (params.get("returnCode") != null) {
				postGtnDto.setProcedureReturnCode(Integer.parseInt(params.get("returnCode").toString()));
			} else {
				postGtnDto.setProcedureReturnCode(0);
			}
			if (params.get("errorMessage") != null) {
				postGtnDto.setErrorMessage(params.get("errorMessage").toString());	
			} else {
				postGtnDto.setErrorMessage(EMPTY_STRING);
			}
			
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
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
	
	@Override
	public void createRecoupDeduction(Long invoiceGroupId, Integer updateUser) throws Exception {
		//logger.info("PreInvoiceAuditDaoImpl -> createREcoupDeduction");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "INVOICE", "createREcoupDeduction", null);
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("updateUser", updateUser);
		try {
		sessionTemplate.update("preInvoiceAuditSqlMap.createRecoupDeduction", params);
		}catch(Exception e) {
			commonDao.saveAPILog(methodName, "INVOICE", "Exception Message : "+ExceptionUtils.getStackTrace(e), updateUser.toString());
		}
		
	}

	@Override
	public PreInvoiceAuditDto checkFinalizedOrNot(Long invoiceGroupId) {
		logger.info("PreInvoiceAuditDaoImpl -> checkFinalizedOrNot");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			commonDao.saveAPILog(methodName, "GTN", "checkFinalizedOrNot",  null);
			return sessionTemplate.selectOne("preInvoiceAuditSqlMap.checkFinalizedOrNot", invoiceGroupId);		
		}catch(Exception e) {
			 commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+ExceptionUtils.getStackTrace(e), null);
			throw e;
		}
		
	}
	
	@Override
	public List<PreInvoiceAuditDto> getInvoiceDataForReport(Long invoiceGroupId)throws Exception {
		//logger.info("PreInvoiceAuditDaoImpl -> getInvoiceDataForReport" + " Invoice Group Id " + invoiceGroupId);
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "GTN", " Invoice Group Id "+ invoiceGroupId,null);
	try {
		return sessionTemplate.selectList("preInvoiceAuditSqlMap.getInvoiceDataForReport", invoiceGroupId);
		}catch(Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+ExceptionUtils.getStackTrace(e), null);
			throw e;
		}
	}
	
	@Override
	public Integer checkInvoiceGroupLocked(Long invoiceGroupId) {
		logger.info("PreInvoiceAuditDaoImpl -> checkInvoiceGroupLocked");
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("invoiceGroupId", invoiceGroupId);
		String result = sessionTemplate.selectOne("preInvoiceAuditSqlMap.checkInvoiceGroupLocked", parameters);
		if (result == null || result.isEmpty()) {
			return 0;
		} else {
			return Integer.parseInt(result);
		}
	}
	
	public int updateInvoiceGroup(String invoiceGroupIds, Date checkPrintDate, String approvalStatus, Integer userId, Boolean isAutoMode) throws Exception {
		logger.info("PreInvoiceAuditDaoImpl -> updateInvoiceGroup");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupIds", invoiceGroupIds);
		params.put("checkPrintDate", checkPrintDate);
		params.put("approvalStatus", approvalStatus);
		params.put("userId", userId);
		params.put("isAutoMode", isAutoMode);
		return sessionTemplate.update("preInvoiceAuditSqlMap.updateCheckPrintDate", params);
	}
	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	
	@Override
	public Integer getBankIdForOfficeLoc(Integer officeId, Integer eorId, Long invoiceGroupId) {
		logger.info("PreInvoiceAuditDaoImpl -> getBankIdForOfficeLoc");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "TIMECARD", "getAutomateTimecards", null);
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("officeId", officeId);
		parameters.put("eorId", eorId);
		parameters.put("invoiceGroupId", invoiceGroupId);
		try {
		Integer bankId = sessionTemplate.selectOne("preInvoiceAuditSqlMap.getBankIdForOfficeLoc", parameters);
		return bankId;
		}catch(Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+ExceptionUtils.getStackTrace(e), null);
			throw e;
		}
	}
	
	@Override
	public List<PreInvoiceAuditDto> getAutoChecksList(Long invoiceGroupId){
		logger.info("PreInvoiceAuditDaoImpl -> getAutoChecksList");
		List<PreInvoiceAuditDto> autoChecksList = sessionTemplate.selectList("preInvoiceAuditSqlMap.getAutoChecksList", invoiceGroupId);
		return autoChecksList;
	}
	
	@Override
	public PreInvoiceAuditDto getInvoiceGroupDetails(Long invoiceGroupId){
		logger.info("PreInvoiceAuditDaoImpl -> getInvoiceGroupDetails" + " Invoice Group Id " + invoiceGroupId);
		PreInvoiceAuditDto invGrp = sessionTemplate.selectOne("preInvoiceAuditSqlMap.getInvoiceGroupDetails", invoiceGroupId);
		return invGrp;
	}
	
	@Override
	public Integer getInvoiceGroupFinalizeStatus(String invoiceGroupId){
		logger.info("PreInvoiceAuditDaoImpl -> getInvoiceGroupFinalizeStatus");
		Integer isFinalized = sessionTemplate.selectOne("preInvoiceAuditSqlMap.getInvoiceGroupFinalizeStatus", invoiceGroupId);
		return isFinalized;
	}

	@Override
	public Integer updateInvoiceTotalByInvoiceGroup(Long invoiceGroupId) throws Exception {
		logger.info("PreInvoiceAuditDaoImpl -> updateInvoiceTotalByInvoiceGroup "+invoiceGroupId);
		try {
			sessionTemplate.update("preInvoiceAuditSqlMap.updateInvoiceTotalByInvoiceGroupId", invoiceGroupId);
			return 1;
		}catch(Exception e){
			throw new Exception("error occurred in PreInvoiceAuditDaoImpl"+e.getMessage());
		}
	}

	@Override
	public NetCalcDetailsDto getNetCalcDetails(Long invoiceGroupId, Integer userId) {
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("invoiceGroupId", invoiceGroupId);
		parameters.put("userId", userId);		
		return sessionTemplate.selectOne("preInvoiceAuditSqlMap.getNetCalcDetails", parameters);
	}
	
	public void updateNetCalcError(Long invoiceGrpId, int flag) {
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("invoiceGrpId", invoiceGrpId);
		parameters.put("flag", flag);
		sessionTemplate.update("preInvoiceAuditSqlMap.updateNetCalcError", parameters);
	}
	
	public void updateInvoiceTotalMismatch(Long invoiceGrpId, int flag) {
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("invoiceGrpId", invoiceGrpId);
		parameters.put("flag", flag);
		sessionTemplate.update("preInvoiceAuditSqlMap.updateInvoiceTotalMismatch", parameters);
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRED)
	public void netCalcErrorValidation(Long invoiceGroupId, Integer userId) {
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("invoiceGroupId", invoiceGroupId);
		parameters.put("userId", userId);
		sessionTemplate.selectOne("preInvoiceAuditSqlMap.netCalcErrorValidation", parameters);
	}
	
	@Override
	public List<GtnInvoiceGroupTotalsDto> getInvoiceGroupTotalsByReport(Long invoiceGroupId, Integer updateUser) {
		List<GtnInvoiceGroupTotalsDto> invoiceGroupTotals = new ArrayList<GtnInvoiceGroupTotalsDto>();
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("invoiceGroupId", invoiceGroupId);
		parameters.put("updateUser", updateUser);
		invoiceGroupTotals = sessionTemplate.selectList("preInvoiceAuditSqlMap.getInvoiceGroupTotalsByReport", parameters);
		return invoiceGroupTotals;
	}
	
	@Override
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public List<InvoiceGroupTotals> saveInvoiceGroupTotals(List<InvoiceGroupTotals> invoiceGroupTotalsList)throws Exception{
		List<InvoiceGroupTotals> invoiceGroupTotal = new ArrayList<InvoiceGroupTotals>();
		for(InvoiceGroupTotals invoiceGroupTotals : invoiceGroupTotalsList) {			
			InvoiceGroupTotals invoiceGrpTotal = new InvoiceGroupTotals();
			invoiceGrpTotal = entityManager.merge(invoiceGroupTotals);	
			invoiceGroupTotal.add(invoiceGrpTotal);
		}		
		return invoiceGroupTotal;
	}

	@Override
	public Integer getInvoiceGroupFinalizeStatusByBatchId(Long batchId){
		logger.info("PreInvoiceAuditDaoImpl -> getInvoiceGroupFinalizeStatusWithBatchId");
		Integer isFinalized = sessionTemplate.selectOne("preInvoiceAuditSqlMap.getInvoiceGroupFinalizeStatusByBatchId", batchId);
		return CommonUtil.nullCheck(isFinalized);
	}

	@Override
	public List<InvoiceGroupStatusDto> checkForFinalizeAndApprovalStatus(String invoiceGroups) {
		logger.info("PreInvoiceAuditDaoImpl -> checkForFinalizeAndApprovalStatus" + " Invoice Group Ids " + invoiceGroups);
		commonDao.saveAPILog("PreInvoiceAuditDaoImpl -> checkForFinalizeAndApprovalStatus", "checkForFinalizeAndApprovalStatus", "check For Finalize And ApprovalStatus", null);
		List<InvoiceGroupStatusDto> invoiceGroupStatusList = new ArrayList<InvoiceGroupStatusDto>();
		invoiceGroupStatusList = sessionTemplate.selectList("preInvoiceAuditSqlMap.checkForAutoModeAndApprovalStatus", invoiceGroups);
		return invoiceGroupStatusList;
	}

	@Override
	public Long checkForErroredInvoiceGroup(Long invoiceGroupId) {
		logger.info("PreInvoiceAuditDaoImpl -> checkForErroredInvoiceGroup");
		Long invoiceGroupIds = sessionTemplate.selectOne("preInvoiceAuditSqlMap.checkForErroredInvoiceGroup", invoiceGroupId);
		return invoiceGroupIds;
	}

	@Override
	public void updateYearEndDate(Long invoiceGrpId) throws Exception {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGrpId);
		params.put("returnCode", null);
		params.put("errorMessage", EMPTY_STRING);

		sessionTemplate.selectOne("preInvoiceAuditSqlMap.updateYearEndDate", params);

		Integer returnCode =Integer.parseInt(params.get("returnCode").toString());
		if(returnCode < 0) {
			throw new Exception("Error occurred while updating Year End Date :"+params.get("errorMessage").toString());
		}
	}
	
		@Override
	public void updateTimecardHeaderTotals(Long timecardHeaderId) {
		//Get Latest Total
		sessionTemplate.update("timecardSqlMap.updateTimecardHeaderTotals", timecardHeaderId);
	}

	@Override
	public void calculateChicagoSickTime(long invoiceGroupId, String rerunStartDate, String rerunEndDate, String Nssn) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("rerunStartDate", null);
		params.put("rerunEndDate", null);
		params.put("nSsn", null);

		sessionTemplate.update("preInvoiceAuditSqlMap.calculateChicagoSickTime", params);
	}

	@Override
	public void calculateWestHollywoodSickTime(long invoiceGroupId, String rerunStartDate, String rerunEndDate, String Nssn) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("rerunStartDate", null);
		params.put("rerunEndDate", null);
		params.put("nSsn", null);

		sessionTemplate.update("preInvoiceAuditSqlMap.calculateWestHollywoodSickTime", params);
	}

	@Override
	public void calculateRegularSickTime(long invoiceGroupId, String rerunStartDate, String rerunEndDate, String Nssn) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("rerunStartDate", null);
		params.put("rerunEndDate", null);
		params.put("nSsn", null);

		sessionTemplate.update("preInvoiceAuditSqlMap.calculateRegularSickTime", params);
	}

	@Override
	public void calculateGeneralRegularSickTime(long invoiceGroupId, Date startDate, Date endDate, int eorEmployeeId) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("startDate", startDate);
		params.put("endDate", endDate);
		params.put("eorEmployeeId", 0);

		sessionTemplate.update("preInvoiceAuditSqlMap.calculateGeneralRegularSickTime", params);
	}

	@Override
	public void calculateGeneralPoolSickTime(long invoiceGroupId, Date startDate, Date endDate, int eorEmployeeId) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("startDate", startDate);
		params.put("endDate", endDate);
		params.put("eorEmployeeId", 0);

		sessionTemplate.update("preInvoiceAuditSqlMap.calculateGeneralPoolSickTime", params);
	}
}
