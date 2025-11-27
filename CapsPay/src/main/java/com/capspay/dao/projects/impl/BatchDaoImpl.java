package com.capspay.dao.projects.impl;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import com.capspay.dao.common.CommonDao;
import com.capspay.dto.combo.ArrivalMethodDto;
import com.capspay.dto.projects.*;
import com.capspay.dto.timecard.TimecardDiffTotalDto;
import com.capspay.model.projects.BatchGrossDefaults;
import com.capspay.model.rules.OtRule;
import com.capspay.model.timecard.TimecardGross;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.projects.BatchDao;
import com.capspay.dto.combo.BatchComboDto;
import com.capspay.dto.combo.BatchHeaderComboDto;
import com.capspay.dto.combo.PayrollSourceDto;
import com.capspay.dto.eor.PayrollInputDataDto;
import com.capspay.dto.timecard.BatchFileUploadDto;
import com.capspay.dto.timecard.FileInputDto;
import com.capspay.dto.timecard.TimecardPaidGrossHeaderDto;
import com.capspay.model.batch.BatchFee;
import com.capspay.model.batch.FileInput;
import com.capspay.model.batch.FileReviewLog;
import com.capspay.model.projects.Batch;
import com.capspay.model.projects.BatchDefault;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.DateUtil;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;
import java.util.*;


@Repository
public class BatchDaoImpl implements BatchDao {

	private static final Logger logger = LoggerFactory.getLogger(BatchDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Autowired
	private SqlSessionTemplate sessionTemplateExtRead;

	@Autowired
	private SqlSessionTemplate externalRSessionTemplate;

	@Autowired
	CommonDao commonDao;

	@Override
	public Batch findById(Long id) {
		return sessionTemplate.selectOne("batchSqlMap.getById", id);
	}

	@Override
	public List<BatchHeaderComboDto> getBatchHeaderComboList(final Integer projectId, final String batchStatus, final String batchType, final Integer isClientUser, final Integer userId) {
		logger.info("BatchDaoImpl -> getBatchHeaderComboList");
		List<BatchHeaderComboDto> batchHeaderComboDtoList = new ArrayList<BatchHeaderComboDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectId", projectId);
		params.put("batchStatus", batchStatus);
		params.put("batchType", batchType);
		params.put("isClientUser", isClientUser);
		params.put("userId", userId);
		try {
			if (batchStatus.isEmpty() && batchType.isEmpty()) {
				if (isClientUser == null || isClientUser == 0) {
					batchHeaderComboDtoList = sessionTemplate.selectList("batchHeaderComboSqlMap.getBatchHeaderComboExternalList", params);
				} else {
					batchHeaderComboDtoList = sessionTemplate.selectList("batchHeaderComboSqlMap.getBatchHeaderComboList", projectId);
				}
			} else {
				logger.info("BatchDaoImpl -> getOpenBatchHeaderComboList");
				batchHeaderComboDtoList = sessionTemplate.selectList("batchHeaderComboSqlMap.getOpenBatchHeaderComboList", params);
			}

		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return batchHeaderComboDtoList;
	}

	@Override
	public List<BatchHeaderComboDto> getBatchHeaderComboByBatchNumber(final Long batchId, final Integer eorId, final Integer clientId) {
		logger.info("BatchDaoImpl -> getBatchHeaderComboByBatchNumber");
		List<BatchHeaderComboDto> batchHeaderComboDtoList = new ArrayList<BatchHeaderComboDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("eorId", eorId);
		params.put("clientId", clientId);
		
		if (clientId != null && clientId > 0) {
			params.put("isClientAdmin", 1);
		} else {
			params.put("isClientAdmin", 0);
		}
		
		try {
			batchHeaderComboDtoList = sessionTemplate.selectList("batchHeaderComboSqlMap.getBatchHeaderComboByBatchNumber", params);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return batchHeaderComboDtoList;
	}
	
	@Override
	public List<BatchHeaderComboDto> getCurrentBatchDetailByBatchId(final Integer batchId) {
		logger.info("BatchDaoImpl -> getCurrentBatchDetailByBatchId");
		return sessionTemplate.selectList("batchHeaderComboSqlMap.getCurrentBatchDetailByBatchId", batchId);
	}

	@Override
	public List<BatchDto> getBatchList(Integer clientId, Integer projectId, String batchStatus, Integer clientUser) {
		logger.info("BatchDaoImpl -> getBatchList");
		List<BatchDto> batchDtoList = new ArrayList<BatchDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("projectId", projectId);
		params.put("batchStatus", batchStatus);
		params.put("clientUser", clientUser);
		try {
			batchDtoList = sessionTemplate.selectList("batchSqlMap.getBatchList", params);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return batchDtoList;
	}
	
	@Override
	public List<BatchDefaultDto> getBatchDefaultList(Long batchId) {
		logger.info("BatchDaoImpl -> getBatchDefaultList");
		List<BatchDefaultDto> batchDefaultDtoList = new ArrayList<BatchDefaultDto>();
		try {
			batchDefaultDtoList = sessionTemplate.selectList("batchSqlMap.getBatchDefaultList", batchId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return batchDefaultDtoList;
	}
	
	@Override
	@Transactional
	public Batch saveOrUpdateBatch(Batch batch) {
		logger.info("BatchDaoImpl -> saveOrUpdateBatch");
		batch =  entityManager.merge(batch);
		entityManager.flush();
		return batch;
	}

	@Override
	public BatchDefault saveOrUpdateBatchDefault(BatchDefault batchDefault) {
		logger.info("BatchDaoImpl -> saveOrUpdateBatchDefault");
		return entityManager.merge(batchDefault);
	}
	
	@Override
	public String getBatchStatus(Long batchId) {
		logger.info("BatchDaoImpl -> getBatchStatus");
		return sessionTemplate.selectOne("batchSqlMap.getBatchStatus", batchId);
	}
	
	@Override
	public void copyBatch(Long batchId, Long batchIdTo, Integer updateUser) {
		logger.info("BatchDaoImpl -> copyBatch");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("batchIdTo", batchIdTo);
		params.put("updateUser", updateUser);
		sessionTemplate.insert("batchSqlMap.copyBatch", params);
	}

	@Override
	public String checkRowInUse(Long batchId) {
		logger.info("BatchDaoImpl -> checkRowInUse");
		return sessionTemplate.selectOne("batchSqlMap.checkRowInUse", batchId);
	}
	
	@Override
	public void deleteOldPaBatchDefaults(Long batchId, Integer updateCount,Integer updateUser) {
		logger.info("BatchDaoImpl -> deleteOldPaBatchDefaults");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("updateCount", updateCount);
		params.put("updateUser", updateUser);
		sessionTemplate.update("batchSqlMap.deleteOldPaBatchDefaults", params);
	}
	
	@Override
	public void newBatchProc(Long batchId, Integer updateUser) {
		logger.info("BatchDaoImpl -> newBatchProc");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("updateUser", updateUser);
		sessionTemplate.insert("batchSqlMap.newBatchProc", params);
	}
	
	@Override
	public List<BatchComboDto> getBatchComboList(Long batchId, Boolean isOpenDiffProject) {
		logger.info("BatchDaoImpl -> getBatchComboList");
		List<BatchComboDto> batchComboDtoList = new ArrayList<BatchComboDto>();
		try {
			if (isOpenDiffProject) {
				batchComboDtoList = sessionTemplate.selectList("batchComboSqlMap.getBatchComboListOpenDiffProject", batchId);
			}
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return batchComboDtoList;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	@Override
	public void updateBatchStatus(Long batchId, String batchStatus, Integer updateUserId) {
		logger.info("BatchDaoImpl -> updateBatchStatus" + batchId);
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("batchStatus", batchStatus);
		params.put("updateUserId", updateUserId);
		sessionTemplate.update("batchSqlMap.updateBatchStatus", params);
	}
	
	@Override
	public List<PayrollSourceDto> getPayrollSourceComboList() {
		logger.info("BatchDaoImpl -> getPayrollSourceComboList");
		List<PayrollSourceDto> payrollSourceDtoList = new ArrayList<PayrollSourceDto>();
		payrollSourceDtoList = sessionTemplate.selectList("batchSqlMap.getPayrollSourceComboList");
		return payrollSourceDtoList;
	}
	
	@Override
	public void updateBatchArrivalDate(Long batchId, String arrivalDate, String arrivalTime) {
		logger.info("BatchDaoImpl -> updateBatchArrivalDate");
		logger.info("BatchDaoImpl -> updateBatchArrivalDate: ArrivalDate: "+arrivalDate+" Arrival Time: "+arrivalTime+" And BatchID: "+batchId);
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("arrivalDate", arrivalDate);
		params.put("arrivalTime", arrivalTime);
		sessionTemplate.update("batchSqlMap.updateBatchArrivalDate", params);
	}
	
	@Override
	public List<BatchHeaderComboDto> getWorkListBatchComboList(final Integer projectId) {
		logger.info("BatchDaoImpl -> getWorkListBatchComboList");
		List<BatchHeaderComboDto> batchHeaderComboDtoList = new ArrayList<BatchHeaderComboDto>();
		try {
			batchHeaderComboDtoList = sessionTemplate.selectList("batchHeaderComboSqlMap.getWorkListBatchComboList", projectId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return batchHeaderComboDtoList;
	}
	
	@Override
	public List<BatchLastUpdatedByDto> getBatchesLastUpdatedByComboList(String updatedBy) {
		logger.info("BatchDaoImpl -> getBatchesLastUpdatedByComboList");
		List<BatchLastUpdatedByDto> userDtoList = new ArrayList<BatchLastUpdatedByDto>();
		try {
			userDtoList = sessionTemplate.selectList("batchSqlMap.getBatchesLastUpdatedByComboList", updatedBy);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return userDtoList;
	}

	@Override
	public BatchDto getAutomateBatchDetails(Long payrollId, Integer userId) {
		logger.info("BatchDaoImpl -> getAutomateBatchDetails");
		BatchDto batchDto;
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("payrollId", payrollId);
		params.put("userId", userId);
		try {
			batchDto = sessionTemplate.selectOne("batchSqlMap.getAutomateBatchDetails", params);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return batchDto;
	}

	/*@Override
	public Long getOpenBatchForProjectId(Integer projectId) {
		Long batchId = sessionTemplate.selectOne("batchSqlMap.getOpenBatchForProjectId", projectId);
		return batchId;
	}*/
	
	public BatchDto getProjectLocationForBatch(Integer projectId) {
		logger.info("BatchDaoImpl -> getProjectLocationForBatch");
		BatchDto batchDto;
		try {
			batchDto = sessionTemplate.selectOne("batchSqlMap.getProjectLocationForBatch", projectId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return batchDto;
	}
	
	@Override
	public Integer getClientActiveStatus(Integer projectId, Integer clientId) {
		logger.info("BatchDaoImpl -> getClientStatus");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectId", projectId);
		params.put("clientId", clientId);
		return sessionTemplate.selectOne("batchSqlMap.getClientActiveStatus", params);
	}

	@Override
	public Integer validateBatch(Long batchId)
	{
		logger.info("BatchDaoImpl -> validateBatch" + batchId);
		return sessionTemplate.selectOne("batchSqlMap.getBatchCount", batchId);
	}
	
	@Override
	public List<String> getFilesForBatch(Long batchId){
		logger.info("BatchDaoImpl -> getFilesForBatch" + batchId);
		return sessionTemplate.selectList("batchSqlMap.getFilesForBatch", batchId);
	}
	
	@Override
	public void updateFileRefId(String fileName, String fileRefId, Long batchId) {
		logger.info("BatchDaoImpl -> updateFileRefId" + batchId);
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("fileName", fileName);
		params.put("fileRefId", fileRefId);
		params.put("batchId", batchId);
		sessionTemplate.update("batchSqlMap.updateFileRefId", params);	
	}
	
	@Override
	public List<BatchFileUploadDto> getFileUploadBatchDetails(){
		logger.info("BatchDaoImpl -> getFileUploadBatchDetails");
		return sessionTemplate.selectList("batchSqlMap.getFileUploadBatchDetails");
	}
	
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	@Override
	public void saveFileReviewLog(Integer fileInputId, String processType, String sourceId, String source, Integer updateUser) {
		logger.info("BatchDaoImpl->saveFileReviewLog"+"| Status - "+processType+"| Source - "+source+"| sourceId -"+sourceId);
		FileReviewLog fileReviewLog = new FileReviewLog();
		fileReviewLog.setFileInputId(fileInputId);
		fileReviewLog.setProcessType(processType);
		fileReviewLog.setSourceType(source);
		fileReviewLog.setSourceId(sourceId);
		fileReviewLog.setProcessStartTime(DateUtil.getFullDate());
		fileReviewLog.setUpdateUser(updateUser);
		entityManager.persist(fileReviewLog);
		entityManager.flush();
	}
	
//	@Override
//	public void updateReviewBatchDetails(Long batchId, Long payrollInputId, String batchStatus, Integer updateUserId) {
//		logger.info("BatchDaoImpl -> updateReviewBatchDetails" + batchId);
//		Map<String, Object> params = new HashMap<String, Object>();
//		params.put("batchId", batchId);
//		params.put("batchStatus", batchStatus);
//		params.put("updateUserId", updateUserId);
//		params.put("payrollInputId", payrollInputId);
//		sessionTemplate.update("batchSqlMap.updateReviewBatchDetails", params);
//	}
	
	@Override
	public void updatedReviewLogByFileName(String fileName, String status, Long batchId, Integer updatedBy) {
		logger.info("BatchDaoImpl -> updatedReviewLogByFileName" + batchId);
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("fileName", fileName);
		params.put("updatedBy", updatedBy);
		params.put("status", status);
		List<FileInputDto> fileInputList = sessionTemplate.selectList("batchSqlMap.fetchReviewLogByFileName", params);
		for (FileInputDto fileinputdto : fileInputList) {
			FileReviewLog fileReviewLog = new FileReviewLog();
			fileReviewLog.setFileInputId(fileinputdto.getFileInputId());
			fileReviewLog.setProcessType(status);
			fileReviewLog.setSourceType("Batch");
			fileReviewLog.setSourceId(String.valueOf(batchId));
			fileReviewLog.setProcessStartTime(DateUtil.getFullDate());
			fileReviewLog.setUpdateUser(updatedBy);
			entityManager.merge(fileReviewLog);
		}

	}

	@Override
	public String getBatchTypeByBatchId(Long batchId) throws Exception { 
		logger.info("BatchDaoImpl -> getBatchType");
		return sessionTemplate.selectOne("batchSqlMap.getBatchTypeByBatchId", batchId);
	}
	
	@Override
	public String getBatchTypeByInvoiceGroupId(Long invoiceGroupId) throws Exception { //getBatchTypeByInvoiceGroupId
		logger.info("BatchDaoImpl -> getBatchType");
		return sessionTemplate.selectOne("batchSqlMap.getBatchTypeByInvoiceGroupId", invoiceGroupId);
	}

	@Override
	public List<Long> getBatchIdsByInvoiceGroupId(Long invoiceGroupId) throws Exception {
		return sessionTemplate.selectList("batchSqlMap.getBatchIdsByInvoiceGroupId", invoiceGroupId);
	}

	@Override
	public void updateFileRefIdByFileInputId(Integer fileInputId, String fileRefId,Integer updateUser) {
		logger.info("BatchDaoImpl -> updateFileRefId" + fileRefId);
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("fileInputId", fileInputId);
		params.put("fileRefId", fileRefId);
		params.put("updateUser", updateUser);
		sessionTemplate.update("batchSqlMap.updateFileRefIdByFileInputId", params);	
	}
	
	@Override
	public void updatingIsReviewedAndIsProcessedFlags(Long batchId,Integer userId) {
		logger.info("BatchDaoImpl -> updatingIsReviewedAndIsProcessedFlags");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("userId", userId);
		sessionTemplate.update("batchSqlMap.updatingIsReviewedAndIsProcessedFlags", params);
	}

	@Override
	public void updatingIsMasterFiledAndIsCheckKeyedFlags(Long batchId, Integer userId) {
		logger.info("BatchDaoImpl -> updatingIsMasterFiledAndIsCheckKeyedFlags");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("userId", userId);
		sessionTemplate.update("batchSqlMap.updatingIsMasterFiledAndIsCheckKeyedFlags", params);
	}
	
	@Override
	public Integer getBatchUpdateCount(Long batchId) {
		return sessionTemplate.selectOne("batchSqlMap.getBatchUpdateCount", batchId);
	}

	@Override
	public List<String> validateContractType(Integer projectId){
		return sessionTemplate.selectList("batchSqlMap.validateContractType", projectId);
	}
	
	@Override
	public List<Integer> getFileInputIds(Long batchId) {
		return sessionTemplate.selectList("batchSqlMap.getFileInputIds", batchId);
	}

	@Override
	public List<Integer> getStudioFileInputIds(Long batchId) {
		return sessionTemplate.selectList("batchSqlMap.getStudioFileInputIds", batchId);
	}

	@Override
	public Integer getFileInputIdByFileReferenceId (String fileReferenceId, String fileType) {
		Integer fileInputId = 0;
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("fileReferenceId", fileReferenceId);
		params.put("fileType", fileType);
		fileInputId =  sessionTemplate.selectOne("batchSqlMap.getFileInputIdByFileReferenceId", params);
		return fileInputId;
	}
	
	@Override
	public Long isUnclaimedBatchExist(Integer projectId, String projectName) {
		String batchDesc = "Unclaimed batch for "+projectName;
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchDesc", batchDesc);
		params.put("projectId", projectId);
		Long result = sessionTemplate.selectOne("batchSqlMap.isUnclaimedBatchExist", params);
		return CommonUtil.nullCheck(result);
	}

	@Override
	public List<Map<String, Object>> getBatchDetailsByBatchId(Long batchId, int outputId) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("outputId",	outputId);
		return externalRSessionTemplate.selectList("batchSqlMap.getBatchDetailsByBatchId", params);
	
	}

	@Override
	public List<Map<String, Object>>  updateBatchValidation(Long batchId) {
		List<Map<String, Object>> details = new ArrayList<>();
		details = sessionTemplate.selectList("batchSqlMap.updateBatchValidation", batchId);
		return details;
	}

	@Override
	public Map<String, Object> deleteBatchValidation(Long batchId) throws Exception {
		return sessionTemplateExtRead.selectOne("batchSqlMap.deleteBatchValidation", batchId);
	}

	@Override
	public List<FileInput> getFileInputData(Long batchId) {
		return sessionTemplate.selectList("batchSqlMap.getFileInputData", batchId);
	}

	@Override
	public void deleteBatchFee(Long batchId, Integer updatedBy) {
		List<Integer> batchFeeId = sessionTemplate.selectList("batchSqlMap.getBatchFeeDetails", batchId);
		for (Integer feeId : batchFeeId) {
			BatchFee batchFee = entityManager.find(BatchFee.class, feeId);
			if (batchFee != null) {
				batchFee.setDeleted(1);
				batchFee.setUpdateUser(updatedBy);
				batchFee.setUpdateDatetime(new Date());
				entityManager.merge(batchFee);
			}
		}
	}

	@Override
	public List<BatchGrossDefaultHeaderDto> getBatchGrossDefaultList(Long batchId) {
		List<BatchGrossDefaultHeaderDto> batchGrossDefaultHeaderDto = sessionTemplate.selectList("batchSqlMap.getBatchGrossDefaultList", batchId);
		return batchGrossDefaultHeaderDto;
	}

	@Override
	public void saveOrUpdateBatchGrossDefaults(BatchGrossDefaults batchGrossDefaults) {
		batchGrossDefaults =  entityManager.merge(batchGrossDefaults);
		entityManager.flush();
	}

	@Override
	public Integer isbatchHasDefaults(Long batchId) {
		return sessionTemplate.selectOne("batchSqlMap.updateTimecardHeaderBatchDefaults", batchId);
	}

	@Override
	public void deleteBatchGrossDefaults(Integer identifier,Long batchId, Integer isDeleteAll, Integer updatedBy) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("identifier", identifier);
		params.put("batchId", batchId);
		params.put("isDeleteAll", isDeleteAll);
		params.put("updatedBy", updatedBy);
		sessionTemplate.delete("batchSqlMap.deleteBatchDefaults", params);
	}

	@Override
	public String getWorkStartDateByBatchId(Integer batchId) {
		Long batchIdLong = Long.parseLong(batchId+"");
		String workStartDate = "";
		Batch batch= entityManager.find(Batch.class, batchIdLong);
		if(batch!=null) {
			workStartDate= batch.getWorkStartDate()+"";
		}
		return workStartDate;
	}

	@Override
	public List<TimecardPaidGrossHeaderDto> checkForExistingTimecards(Long batchId) {
		List<TimecardPaidGrossHeaderDto> timecardPaidGrossHeaderDtos =  sessionTemplate.selectList("batchSqlMap.isBatchHasTimecards", batchId);
		return timecardPaidGrossHeaderDtos;
	}


	@Override
	public Integer isProjectWhiteListed(Integer projectId) {
		logger.info("BatchDaoImpl -> isWhiteListed projectId: "+projectId);
		return sessionTemplate.selectOne("batchSqlMap.isProjectWhiteListed", projectId);
	}

	@Override
	public List<TimecardDiffTotalDto> getRoudingGrossDetails(Long batchId, Integer userId) {
	String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			Map<String, Object> params = new HashMap<String, Object>();
			params.put("batchId", batchId);
			commonDao.saveAPILog(methodName, "getRoudinggrossdetails", "params : "+params.toString(), userId + "");
			List<TimecardDiffTotalDto> timecardDiffTotalDto = sessionTemplate.selectList("batchSqlMap.getPaidGrossCalculationDiff", params);
			return timecardDiffTotalDto;
		} catch (Exception e) {
			String exception = "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method :" + e.getStackTrace()[1].getMethodName() + ":" + ExceptionUtils.getStackTrace(e);
			commonDao.saveAPILog(methodName, "getRoudinggrossdetails", exception, null);
			throw e;
		}
	}
	@Override
	public Integer getIsTimecardsAvailable(Long batchId) {
		return sessionTemplate.selectOne("batchSqlMap.getIsTimecardsAvailable", batchId);
	}

	@Override
	public List<Map<String, Object>> getFilesUploadedToFMS(Long batchId) {
		List<Map<String, Object>> result = new ArrayList<>();
		try {
			result = sessionTemplate.selectList("batchSqlMap.getFilesUploadedToFMS", batchId);
		} catch (Exception e) {
			throw e;
		}
		return result;
	}

	@Override
	public List<ArrivalMethodDto> getArrivalMethodComboList() {
		logger.info("BatchDaoImpl -> getArrivalMethodComboList");
		List<ArrivalMethodDto> arrivalMethodDtoList = new ArrayList<ArrivalMethodDto>();
		arrivalMethodDtoList = sessionTemplate.selectList("batchSqlMap.getArrivalMethodComboList");
		return arrivalMethodDtoList;
	}

	@Override
	public List<BatchDto> getBatchDefaultSetting(Integer projectId) throws Exception {
		logger.info("BatchDaoImpl -> getBatchDefaultSetting");
		List<BatchDto> batchDtoList = new ArrayList<BatchDto>();
		batchDtoList = sessionTemplate.selectList("batchSqlMap.getBatchDefaultSetting", projectId);
		return batchDtoList;
	}

	@Override
	public List<Map<String, Object>> getOfficeId(Integer clientId, String email) throws Exception {
		logger.info("BatchDaoImpl -> getOfficeId");
		List<Map<String, Object>> officeIdList = new ArrayList<Map<String, Object>>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("email", "".equals(CommonUtil.nullCheck(email)) ? null : email);
		officeIdList = sessionTemplate.selectList("batchSqlMap.getOfficeId", params);
		return officeIdList;
	}

	@Override
	public List<Long> checkForConsolidatedBatches(Long batchId) {
		logger.info("BatchDaoImpl -> checkForConsolidatedBatches");
		List<Long> batchIds = new ArrayList<>();
		try {
			batchIds = sessionTemplate.selectList("batchSqlMap.checkForConsolidatedBatches", batchId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return batchIds;
	}

	@Override
	public Integer getMainCoordinatorOfficeId(Integer clientId) throws Exception{
		Integer officeId = null;
		try {
			officeId = sessionTemplate.selectOne("batchSqlMap.getMainCoordinatorOfficeId", clientId);
		} catch (Exception e) {
			return null;
		}
		return officeId;
	}

	@Override
	public Long getInvoiceGroupIdByBatchId(Long batchId) {
		Long invoiceGroupId = sessionTemplate.selectOne("batchSqlMap.getInvoiceGroupIdByBatchId", batchId);
		return invoiceGroupId;
	}

	@Override
	public List<Long> getBatchIdsByInvoice(Long invoiceGroupId, Long invoiceNumber) throws Exception {
		List<Map<String, Object>> officeIdList = new ArrayList<Map<String, Object>>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", CommonUtil.nullCheck(invoiceGroupId) == 0 ? null : invoiceGroupId);
		params.put("invoiceNumber", CommonUtil.nullCheck(invoiceNumber) == 0 ? null : invoiceNumber);
		return sessionTemplate.selectList("batchSqlMap.getBatchIdsByInvoice", params);
	}

	@Override
	public Integer getIsStandardTimeData(Integer projectId) {
		return sessionTemplate.selectOne("batchSqlMap.getIsStandardTimeData", projectId);
	}

	@Override
	public Integer getIsStandardTimeDataFromBatch(Long batchId) {
		return sessionTemplate.selectOne("batchSqlMap.getIsStandardTimeDataFromBatch", batchId);
	}

	@Override
	public MporOtApprovalStatusDto isLineProducerAndMpApproved(Integer projectId) {
		return sessionTemplate.selectOne("batchSqlMap.isLineProducerAndMpApproved", projectId);
	}
}
