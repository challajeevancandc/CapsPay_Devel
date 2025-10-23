package com.capspay.dao.eor.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import com.capspay.dto.eor.InvoiceGroupDataDto;
import org.apache.commons.lang.StringUtils;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.InvoiceDao;
import com.capspay.dto.client.CodClientEmailDto;
import com.capspay.dto.eor.FundsReceiveDto;
import com.capspay.dto.eor.InvoiceGroupDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.gtn.AutoInvoiceReportDto;
import com.capspay.dto.gtn.PostGtnDto;
import com.capspay.dto.projects.BatchDto;
import com.capspay.dto.projects.ClientCoordinatorEmailDto;
import com.capspay.dto.setup.InvoiceDataVO;
import com.capspay.dto.setup.InvoiceReportNamesVO;
import com.capspay.model.gtn.InvoiceGroup;
import com.capspay.utils.ApplicationConstants;

@Repository
public class InvoiceDaoImpl implements InvoiceDao {
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Autowired
	private SqlSessionTemplate rptSessionTemplate;

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	CommonDao commonDao;
	

	private static final Logger logger = LoggerFactory.getLogger(InvoiceDaoImpl.class);

	@Override
	public List<PreInvoiceAuditDto> getInvoiceList(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, String batchType, String status, Integer showActive, Integer showAutoMode, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit, Integer isFMSRequest) {
		logger.info("InvoiceDaoImpl -> getInvoiceList");

		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("eorId", eorId);
		parameters.put("invoiceGroupId", invoiceGroupId);
		parameters.put("invoiceNumber", invoiceNumber);
		parameters.put("batchId", batchId);
		parameters.put("officeId", officeId);
		parameters.put("clientId", clientId);
		parameters.put("projectId", projectId);
		if (batchType == null || batchType.length() <= 0 || batchType.equals(ApplicationConstants.EMPTY_STRING)) {
			parameters.put("batchType", null);
		} else {
			parameters.put("batchType", batchType);
		}

		if (status == null || status.length() <= 0 || status.equals(ApplicationConstants.EMPTY_STRING)) {
			parameters.put("status", null);
		} else {
			parameters.put("status", status);
		}
		parameters.put("showActive", showActive);
		parameters.put("showAutoMode", showAutoMode);
		parameters.put("loginUserId", loginUserId);
		if (searchStartDate == null || searchStartDate.length() <= 0 || searchStartDate.equals(ApplicationConstants.EMPTY_STRING)) {
			parameters.put("searchStartDate", null);
		} else {
			parameters.put("searchStartDate", searchStartDate);
		}

		if (searchEndDate == null || searchEndDate.length() <= 0 || searchEndDate.equals(ApplicationConstants.EMPTY_STRING)) {
			parameters.put("searchEndDate", null);
		} else {
			parameters.put("searchEndDate", searchEndDate);
		}
		parameters.put("pageOffset", pageOffset);
		parameters.put("pageLimit", pageLimit);
		parameters.put("isFMSRequest", isFMSRequest);
		List<PreInvoiceAuditDto> invoiceList = sessionTemplate.selectList("invoiceSqlMap.getInvoiceList", parameters);
		return invoiceList;
	}

	public Integer unFinalizeInvoice(String executiveInvoiceGrp, String nonExecutiveInvoiceGrp, Integer userId) {
		int result = 0;
		
		 Map<String, Object> parameters = new HashMap<String, Object>();
		 
		 parameters.put("executiveInvoiceGrp", executiveInvoiceGrp);
		 parameters.put("nonExecutiveInvoiceGrp", nonExecutiveInvoiceGrp);
		 parameters.put("userId", userId == null || userId == 0 ? null : userId);
		 parameters.put("procedureReturnCode", null);
		 
		if (StringUtils.isNotBlank(executiveInvoiceGrp)) {
			 sessionTemplate.selectOne("invoiceSqlMap.unfinalizeExecutiveInvoiceGroup", parameters);
			 result = Integer.parseInt(parameters.get("procedureReturnCode").toString());
		} 
		if (StringUtils.isNotBlank(nonExecutiveInvoiceGrp)) {
			 sessionTemplate.selectOne("invoiceSqlMap.unfinalizeInvoiceGroup", parameters);
			 result = Integer.parseInt(parameters.get("procedureReturnCode").toString());
		}
		return result;
	}
	
	public Integer checkInvoiceGroupLocked(String checkInvoiceGrpLocked) {
		logger.info("InvoiceDaoImpl -> checkInvoiceGroupLocked");
		int result = 1;
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("checkInvoiceGrpLocked", checkInvoiceGrpLocked);
		String isLocked = rptSessionTemplate.selectOne("invoiceSqlMap.checkInvoiceGroupLocked", parameters);
		if (isLocked == null) {
			result = 0;
		}
		return result;
	}

	public Integer updateInvoiceGroupOnHold(String invoiceGroups, Integer isOnHold) {
		
		
		Integer result;
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("invoiceGroups", invoiceGroups);
		parameters.put("isOnHold", isOnHold);
		result = sessionTemplate.update("invoiceSqlMap.updateInvoiceGroupOnHold", parameters);
		return result;
	}
	
	@Override
	public Integer updateInvoiceGroupForFMS(Long invoiceGroup, String fileReferenceId, String batchEntryAuditFileId, String costCodeAuditFileId) {
		Integer result;
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("invoiceGroupId", invoiceGroup);
		parameters.put("fileRefId", fileReferenceId);
		parameters.put("batchEntryAuditFileId", batchEntryAuditFileId);
		parameters.put("costCodeAuditFileId", costCodeAuditFileId);
		parameters.put("isReadyToPushFMS", 0);
		result = sessionTemplate.update("invoiceSqlMap.updateInvoiceGroupForFMS", parameters);
		return result;
	}
	
	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	@Override
	public InvoiceGroupDto getInvoiceGroupById(Long invoiceGroupId) {
		//logger.info("InvoiceDaoImpl -> getInvoiceGroupById");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "GTN", "getInvoiceGroupById: "+invoiceGroupId,null);
		try {
			InvoiceGroupDto invoiceGroup = sessionTemplate.selectOne("invoiceSqlMap.getInvoiceGroupById", invoiceGroupId);
			return invoiceGroup;
		}catch(Exception e) {
			commonDao.saveAPILog(methodName, "Exception", "Exception Message for "+invoiceGroupId+" due to "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage(), null);
			throw e;
		}
	}

    @Override
    public InvoiceGroupDto getUnfinalizedProcessedInvoiceGroupByBatchId(Long batchId) {
        String methodName = new Throwable().getStackTrace()[0].getMethodName();
        commonDao.saveAPILog(methodName, "GTN", "getUnfinalizedProcessedInvoiceGroupByBatchId: "+batchId,null);
        try {
            return sessionTemplate.selectOne("invoiceSqlMap.getUnfinalizedProcessedInvoiceGroupByBatchId", batchId);
        }catch(Exception e) {
            commonDao.saveAPILog(methodName, "Exception", "Exception Message for "+batchId+" due to "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage(), null);
            throw e;
        }
    }

    @Override
	public List<Integer> getReportGroupByInvoiceGroupId(Long invoiceGroupId) {
		List<Integer> reportGroupId;
		reportGroupId = rptSessionTemplate.selectList("invoiceSqlMap.getReportGroupByInvoiceGroupId", invoiceGroupId);
		return reportGroupId;
	}

	@Override
	public int updateInvoiceGroup(String invoiceGroupIds, Date date, Integer userId) throws Exception {
		logger.info("InvoiceDaoImpl -> updateInvoiceGroup");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupIds", invoiceGroupIds);
		params.put("date", date);
		params.put("userId", userId);
		return sessionTemplate.update("invoiceSqlMap.updateDdEffectiveDate", params);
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
			params.put("isCheckPrinting", postGtnDto.getIsCheckPrinting());
			
			sessionTemplate.selectOne("preInvoiceAuditSqlMap.runPostGtnByInvoiceGroupId", params);
			
			postGtnDto.setProcedureReturnCode(Integer.parseInt(params.get("returnCode").toString()));
			postGtnDto.setErrorMessage(params.get("errorMessage") !=  null ? params.get("errorMessage").toString() : null);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			logger.error(e.getLocalizedMessage());
		}
		return postGtnDto;
	}
	
	@Override
	public Integer updateAchDebit(Long invoiceGroupId, int status) {
		logger.info("InvoiceDaoImpl -> updateAchDebit");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("achDebitStatus", status);
		if(status == 0) {
			return sessionTemplate.update("invoiceSqlMap.updateAchDebitRevert", params);
		} else {
			return sessionTemplate.update("invoiceSqlMap.updateAchDebit", params);
		}
	}
	
	

	@Override
	public Integer achDebitApprove(Long invoiceGroupId, Integer updateUser) {
		logger.info("InvoiceDaoImpl -> achDebitApprove");
		
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("updateUser", updateUser);
		return sessionTemplate.update("invoiceSqlMap.achDebitApprove", params);
	}

	@Override
	public void detachInvoiceGroup(InvoiceGroup invoiceGroup) {
		logger.info("InvoiceDaoImpl -> detachInvoiceGroup");
		entityManager.flush();
		entityManager.detach(invoiceGroup);
	}

	@Override
	public PostGtnDto remapFringes(Long invoiceGroupId, Integer updateUser) {
		logger.info("InvoiceDaoImpl -> remapFringes");
		
		PostGtnDto postGtnDto = new PostGtnDto();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("updateUser", updateUser);
		params.put("procedureReturnCode", null);
		params.put("errorMessage", null);
		postGtnDto = sessionTemplate.selectOne("invoiceSqlMap.remapFringes", params);
		
		return postGtnDto;
	}
	
	@Override
	public Integer checkSentToGLOrNot(Long invoiceGroupId) {
		logger.info("InvoiceDaoImpl -> checkSentToGLOrNot");
		return sessionTemplate.selectOne("invoiceSqlMap.checkSentToGLOrNot", invoiceGroupId);
	}
	
	@Override
	public String checkACHDebitToConfirmOrNot(String invoiceGroups) {
		logger.info("InvoiceDaoImpl -> checkACHDebitToConfirmOrNot");
		String result;
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroups", invoiceGroups);
		result = rptSessionTemplate.selectOne("invoiceSqlMap.checkACHDebitToConfirmOrNot", params);
		return result;
	}
	
	@Override
	public List<String> getInvoiceGroupByInvoiceNumber(String invoiceGroups) throws Exception {
		logger.info("InvoiceDaoImpl -> getInvoiceGroupByInvoiceNumber");
		List<String> result;
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroups", invoiceGroups);
		result = rptSessionTemplate.selectList("invoiceSqlMap.getInvoiceGroupData", params);
		return result;
	}

	@Override
	public String getFileRefIdByInvoiceGroupID(Integer invoiceGroupId) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		String result = sessionTemplate.selectOne("invoiceSqlMap.getFileRefIdByInvoiceGroupID", params);
		return result;
	}
	
	@Override
	public List<InvoiceDataVO> getInvoiceDataByInvoiceNumber(String invoiceGroups) throws Exception {
		List<InvoiceDataVO> result = new ArrayList<InvoiceDataVO>();
		
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroups", invoiceGroups);
		result = sessionTemplate.selectList("invoiceSqlMap.getInvoiceDataByInvoiceNumber", params);
		return result;

	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public int updateInvoiceReportName(Long invoiceGroupId, String reportName,
			String type, String batchEntryRptName, String clientBatchEntryRptName, String updatedBy) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("reportName", reportName);
		params.put("batchEntryRptName", batchEntryRptName);
		params.put("clientBatchEntryRptName", clientBatchEntryRptName);
		params.put("updatedBy", updatedBy);
		if(type == null) {
			return 0;
		}
		if(type.equals(ApplicationConstants.BATCH_ENTRY)) {
			return sessionTemplate.update("invoiceSqlMap.updateBatchEntryReportName", params);
		} else if(type.equals(ApplicationConstants.CLIENT_BATCH_ENTRY)) {
			return sessionTemplate.update("invoiceSqlMap.updateClientBatchEntryReportName", params);
		} else if(type.equals(ApplicationConstants.INVOICE)) {
			return sessionTemplate.update("invoiceSqlMap.updateInvoiceReportName", params);
		} else if(type.equals(ApplicationConstants.ALL)){
			return sessionTemplate.update("invoiceSqlMap.updateAllReportNames", params);
		}
		return 0;
	}
	
	
	@Override
	public List<ClientCoordinatorEmailDto> getClientCoOrdinatorEmailsByInvoiceGroupId(Long invoiceGroupId) {
		List<ClientCoordinatorEmailDto> result = new ArrayList<ClientCoordinatorEmailDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		result = rptSessionTemplate.selectList("invoiceSqlMap.getClientCoOrdinatorEmailsByInvoiceGroupId", params);
		return result;
	}
	
	@Override
	public Long getInvoiceGroupIdByInvoiceNum(Long invoiceNumber) {
		//logger.info("InvoiceDaoImpl -> getInvoiceGroupIdByInvoiceNum" + " Invoice Number " + invoiceNumber);

		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "GTN", " Invoice Number " + invoiceNumber,null);
		try {
			return rptSessionTemplate.selectOne("invoiceSqlMap.getInvoiceGroupIdByInvoiceNum", invoiceNumber);
		}catch(Exception e) {
			 commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace(), null);
			 throw e;
		}
	}

	@Override
	public void updateFileRefIdByInvoiceGroupID(String selectedId) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("selectedId", selectedId);
		 sessionTemplate.update("invoiceSqlMap.updateFileRefIdByInvoiceGroupID", params);
	}
	
	@Override
	public boolean getBatchLiveChecksOnlyStatus(Long invoiceGroupId) {
		Integer liveChecksOnlyStatus = sessionTemplate.selectOne("invoiceSqlMap.getBatchLiveChecksOnlyStatus", invoiceGroupId);
		
		if(liveChecksOnlyStatus != null && liveChecksOnlyStatus == 1) {
			return true;
		}
		return false;
	} 
	
	@Override
	public boolean checkBatchesWithLiveChecksEnable(String batchIds) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchIds", batchIds);
		List<String> result = sessionTemplate.selectList("invoiceSqlMap.checkBatchesWithLiveChecksEnable", params);
		if(result != null && result.size() > 1) {
			return true;
		}
		
		return false;
	} 
	
	@Override
	public String getFileRefIdByInvoiceGroupIds(String invoiceGroupIds) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupIds", invoiceGroupIds);
		String result = sessionTemplate.selectOne("invoiceSqlMap.getFileRefIdByInvoiceGroupIds", params);
		return result;
	}
	
	@Override
	public String getReportNameByInvoiceGrpId(Long invoiceGroupId, String type) {
		logger.info("InvoiceDaoImpl -> getReportNameByInvoiceGrpId");
		InvoiceReportNamesVO invoiceReportNamesVO = sessionTemplate.selectOne("invoiceSqlMap.getReportNameByInvoiceGrpId", invoiceGroupId);
		if(invoiceReportNamesVO == null) {
			return null;	
		}
		if(type.equals(ApplicationConstants.BATCH_ENTRY)) {
			return invoiceReportNamesVO.getBatchEntryReportName();
		} else if(type.equals(ApplicationConstants.CLIENT_BATCH_ENTRY)) {
			return invoiceReportNamesVO.getClientBatchEntryReportName();
		} else if(type.equals(ApplicationConstants.INVOICE)) {
			return invoiceReportNamesVO.getInvoiceReportName();
		} 
		return null;
	}

	@Override
	public Integer updatePreInvoiceUploadRefId(Long invoiceGroupId, String preInvoiceAuditFileId, String versionId) {
		Integer result;
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("invoiceGroupId", invoiceGroupId);
		parameters.put("preInvoiceAuditFileId", preInvoiceAuditFileId);
		parameters.put("versionId", versionId);
		result = sessionTemplate.update("invoiceSqlMap.updatePreInvoiceUploadRefId", parameters);
		return result;
	}

	@Override
	public Integer updateClientBEAUploadRefId(Long invoiceGroupId, String clientBatchEntryAuditFileId, String versionId) {
		Integer result;
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("invoiceGroupId", invoiceGroupId);
		parameters.put("clientBatchEntryAuditFileId", clientBatchEntryAuditFileId);
		parameters.put("versionId", versionId);
		result = sessionTemplate.update("invoiceSqlMap.updateClientBEAUploadRefId", parameters);
		return result;
	}
	

	@Override
	public Integer updateInvoiceGroupForUploadInvoice(Long invoiceGroup, String fileReferenceId, String versionId) {
		Integer result;
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("invoiceGroupId", invoiceGroup);
		parameters.put("fileRefId", fileReferenceId);
		parameters.put("isReadyToPushFMS", 0);
		parameters.put("versionId", versionId);
		result = sessionTemplate.update("invoiceSqlMap.updateInvoiceGroupForUploadInvoice", parameters);
		return result;
	}
	
	@Override
	public String getPreInvoiceFileRefIdByInvoiceGroupID(Long invoiceGroupId, String type) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("type", type);
		String result = sessionTemplate.selectOne("invoiceSqlMap.getPreInvoiceFileRefIdByInvoiceGroupID", params);
		return result;
	}
	
	@Override
	public Integer updatePreInvoiceUploadVersionId(Long invoiceGroupId, String versionId, String type) {
		Integer result;
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("invoiceGroupId", invoiceGroupId);
		parameters.put("versionId", versionId);
		parameters.put("type", type);
		result = sessionTemplate.update("invoiceSqlMap.updatePreInvoiceUploadVersionId", parameters);
		return result;
	}

	@Override
	public List<FundsReceiveDto> getInvoiceAmounts(List<Long> achInvoiceList) {
		return sessionTemplate.selectList("invoiceSqlMap.getInvoiceAmounts", achInvoiceList);
	}

	@Override
	public void updateFundsReceivedInvoices(List<Long> achMatchedInvoiceList) {
		sessionTemplate.update("invoiceSqlMap.updateFundsReceivedInvoices", achMatchedInvoiceList);
	}
	@Override
	public List<FundsReceiveDto> processFundsReceiveInvoiceList(Date date, Long schedulerUser) {
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("currentDate", date);
		parameters.put("userId", schedulerUser);
		return sessionTemplate.selectList("invoiceSqlMap.processFundsReceiveInvoiceList", parameters);
	}
	
	public int updateInvoiceGroup(String invoiceGroupIds, Date checkPrintDate, String approvalStatus, Integer userId, Boolean isAutoMode) throws Exception {
		logger.info("InvoiceDaoImpl -> updateInvoiceGroup");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupIds", invoiceGroupIds);
		params.put("checkPrintDate", checkPrintDate);
		params.put("approvalStatus",approvalStatus);
		params.put("userId", userId);
		params.put("isAutoMode", isAutoMode);
		return sessionTemplate.update("invoiceSqlMap.updateCheckPrintDate", params);
	}

	@Override
	public List<String> getInvoiceGroupsStatus(String invoiceGroupIds) {
		logger.info("InvoiceDaoImpl -> getInvoiceGroupsStatus");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupIds", invoiceGroupIds);
		return sessionTemplate.selectList("invoiceSqlMap.getInvoiceGroupsStatus", params);
	}
	
	@Override
	public String checkInvoiceGroupPreGtnErrorMessage(Long invoiceGroupId, Integer eorId) {
		logger.info("InvoiceDaoImpl -> checkInvoiceGroupPreGtnErrorMessage");
		String result;
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("eorId", eorId);
		result = sessionTemplate.selectOne("invoiceSqlMap.checkInvoiceGroupPreGtnErrorMessage", params);
		return result;
	}
	@Override
	public void updateStudioPlusInvoiceUploadRefId(Long invoiceGroupId, String invoiceFileId) {
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("invoiceGroupId", invoiceGroupId);
		parameters.put("invoiceFileId", invoiceFileId);
	    sessionTemplate.update("invoiceSqlMap.updateStudioPlusInvoiceUploadRefId", parameters);
	}
	@Override
	public void updateStudioPlusClientBEAUploadRefId(Long invoiceGroupId, String clientBEAFileId) {
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("invoiceGroupId", invoiceGroupId);
		parameters.put("clientBEAFileId", clientBEAFileId);
		sessionTemplate.update("invoiceSqlMap.updateStudioPlusClientBEAUploadRefId", parameters);
	}
	
	@Override
	public BatchDto getTcRptParams(Long invoiceGroupId) {
		logger.info("InvoiceDaoImpl -> getTcRptParams");
		return sessionTemplate.selectOne("invoiceSqlMap.getTcRptParams", invoiceGroupId);
	}
	
	@Override
	public List<AutoInvoiceReportDto> getInvoiceReportDto () {
		logger.info("InvoiceDaoImpl -> getInvoiceReportDto");
		return sessionTemplate.selectList("invoiceSqlMap.getInvoiceReportDto");
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRED)
	public Integer updateAutoInvoiceReportSent(Integer invoiceGroupId, Integer status) {
		logger.info("InvoiceDaoImpl -> updateAutoInvoiceReportSent");
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("invoiceGroupId", invoiceGroupId);
		parameters.put("status", status);
		return sessionTemplate.update("invoiceSqlMap.updateAutoInvoiceReportSent", parameters);
	}

	@Override
	public List<CodClientEmailDto> getCodClientEmailDetails() {
		logger.info("InvoiceDaoImpl -> getCodClientEmailDetails");
		return sessionTemplate.selectList("invoiceSqlMap.getCodClientEmailDetails");
	}
	
	@Override
	public void updateFrFirstFollowUp(Long invoiceGroupId) {
		sessionTemplate.update("invoiceSqlMap.updateFrFirstFollowUp", invoiceGroupId);
	}

	@Override
	public void updateFrFollowUp(Long invoiceGroupId) {
		sessionTemplate.update("invoiceSqlMap.updateFrFollowUp", invoiceGroupId);
	}

	@Override
	@Transactional(propagation = Propagation.REQUIRED)
	public void updateFmsFlagForInterruptedInvoice() {
		sessionTemplate.update("invoiceSqlMap.updateFmsFlagForInterruptedInvoice");

	}

	
	@Override
	public List<PreInvoiceAuditDto> getInvoicePacketUploadDetails(Integer limit){
		List<PreInvoiceAuditDto> prInvoiceList=new ArrayList<PreInvoiceAuditDto>();
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("limit", limit);		
		prInvoiceList=sessionTemplate.selectList("invoiceSqlMap.getInvoicePacketUploadDetails",parameters);		
		return prInvoiceList;
		
	}

	@Override                                          
	public void saveApproved(InvoiceGroup invoiceGroup) {
		entityManager.merge(invoiceGroup);
	}

	@Override
	public List<InvoiceGroupDataDto> getInvoicegroupForWiredDeductions(String invoiceGroups) {
		List<InvoiceGroupDataDto> result;
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("invoiceGroups", invoiceGroups);
		result = sessionTemplate.selectList("invoiceSqlMap.getInvoicegroupForWiredDeductions", parameters);
		return result;
	}
}