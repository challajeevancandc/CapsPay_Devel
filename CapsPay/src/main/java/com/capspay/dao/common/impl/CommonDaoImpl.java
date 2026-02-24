package com.capspay.dao.common.impl;

import com.capspay.dao.common.CommonDao;
import com.capspay.dto.combo.EmployeeTypeComboDto;
import com.capspay.dto.common.ImportErrorsDto;
import com.capspay.dto.common.StateDto;
import com.capspay.dto.eor.InvoiceNumberSageExportDto;
import com.capspay.dto.eor.OriginalCheckFMSDto;
import com.capspay.dto.eor.UploadBatchFMSDto;
import com.capspay.dto.gtn.GtnCalculatedTaxData;
import com.capspay.model.batch.FileInput;
import com.capspay.model.batch.FileReviewLog;
import com.capspay.model.common.*;
import com.capspay.quartz.schedule.vo.FileDataVO;
import java.text.SimpleDateFormat;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;


import com.capspay.dao.common.CommonDao;
import com.capspay.dto.combo.EmployeeTypeComboDto;
import com.capspay.dto.common.StateDto;

import com.capspay.dto.eor.OriginalCheckFMSDto;

import com.capspay.model.common.APILog;
import com.capspay.dto.eor.UploadBatchFMSDto;

import com.capspay.model.common.Country;
import com.capspay.model.common.DeductionClass;
import com.capspay.model.common.ExternalAppProperties;
import com.capspay.model.common.ScheduleJobLog;

import com.capspay.model.common.UploadReportsFileReference;
import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import java.text.SimpleDateFormat;

import java.util.*;

@Repository
@SuppressWarnings("unchecked")
public class CommonDaoImpl<K, E> implements CommonDao {
	private static final Logger logger = LoggerFactory.getLogger(CommonDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	protected Class<E> entityClass;

	@Autowired
	private SqlSessionTemplate sessionTemplate;
	/**
	 * to get the all country list
	 * 
	 * @author kshahu
	 */

	@Override
	public List<Country> getCountryList(String filterParam) {
		List<Country> countryList = new ArrayList<Country>();
		try {
			countryList =  this.entityManager.createNamedQuery(Country.GET_COUNTRY_LIST).getResultList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return countryList;
	}

	/**
	 * to get the all state list
	 * 
	 * @author kshahu
	 */

	@Override
	public List<StateDto> getStateList(Integer isEorGarnishment) {
		List<StateDto> stateList = new ArrayList<StateDto>();
		try {
			stateList = sessionTemplate.selectList("employeeTypeComboSqlMap.getStateList", isEorGarnishment);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return stateList;
	}

	/**
	 * to get the all DeductionClass combo list
	 * 
	 * @author svangara
	 */
	@Override
	public List<DeductionClass> getDeductionClassComboList(String filterParam) {
		List<DeductionClass> deductionClassComboList = new ArrayList<DeductionClass>();
		try {
			deductionClassComboList = this.entityManager.createNamedQuery(DeductionClass.GET_DEDUCTION_CLASS_COMBO_LIST).getResultList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return deductionClassComboList;
	}
	
	/**
	 * to get the all EmployeeType combo list
	 * 
	 * @author svangara
	 */
	
	@Override
	public List<EmployeeTypeComboDto> getEmployeeTypeComboList() {
		logger.info("CommonDaoImpl -> getEmployeeTypeComboList");
		List<EmployeeTypeComboDto> employeeTypeComboList = new ArrayList<EmployeeTypeComboDto>();
		employeeTypeComboList = sessionTemplate.selectList("employeeTypeComboSqlMap.getEmployeeTypeComboList");
		return employeeTypeComboList;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	@Override
	public <T> T  getEntityById(Class<T> entity, Integer id) {
		return entityManager.find(entity, id);
	}
	
	@Override
	public <T> T  getEntityById(Class<T> entity, Long id) {
		return entityManager.find(entity, id);
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	@Override
	public void saveScheduleJobLog(String param, String jobType, String message) {
		try {
			ScheduleJobLog scheduleJobLog = new ScheduleJobLog();
			scheduleJobLog.setJobType((!"".equals(jobType) && jobType != null && jobType.length() > 30 ? jobType.substring(0,30): jobType));
			scheduleJobLog.setMessage(message);
			scheduleJobLog.setParams((!"".equals(param) && param != null &&  param.length() > 20 ? param.substring(0,20): param));
			scheduleJobLog.setCreationTime(new Date());
			entityManager.persist(scheduleJobLog);
			entityManager.clear();
		} catch (Exception e) {
			// TODO: handle exception
			throw e;
		}
		
	}
	
	@Override
	public List<Country> getCountryListByName (String country) {
		List<Country> countryList = new ArrayList<Country>();
		 countryList = sessionTemplate.selectList("eorEmployeeSqlMap.getCountryListByName", country);
		 return countryList;

	}	
	
	@Override
	public List<OriginalCheckFMSDto> getInvoiceGroupList(){
	return sessionTemplate.selectList("invoiceSqlMap.getInvoiceListOfHOR");
}
	
	public void updateFileReference(Long invoiceGrpId,String referenceId) {
		Map<String,Object> params=new HashMap<String,Object>();
		params.put("invoiceGrpId", invoiceGrpId);
		params.put("referenceId", referenceId);
		sessionTemplate.update("invoiceSqlMap.updateFileReference",params);
	}
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	@Override
	public void saveAPILog(String methodName,String step, String msg, String createdBy) {
		try {
			APILog apiLog = new APILog();
			apiLog.setMethodName(methodName);
			apiLog.setStep(step);
			apiLog.setMsg(msg);
			apiLog.setCreatedBy(createdBy);
			apiLog.setCreatedOn(new Date());
			entityManager.persist(apiLog);
			entityManager.clear();
		} catch (Exception e) {
			// TODO: handle exception
			throw e;
		}
		
	}
	public UploadBatchFMSDto getBatchFileMetaData(Long batch) {
		Map<String,Object> map = new HashMap<String, Object>();
		map.put("batch", batch);
		UploadBatchFMSDto uploadBatchFSDto=	sessionTemplate.selectOne("invoiceSqlMap.uploadBatchFileReference",map);
		return uploadBatchFSDto;
		
	}
	@Override
	public List<String> getFileFormatTypeList(String category) {
		logger.info("CommonDaoImpl -> getFileFormatTypeList");
		List<String> fileTypeComboList = new ArrayList<String>();
		fileTypeComboList = sessionTemplate.selectList("batchSqlMap.getFileFormatTypeList",category);
		return fileTypeComboList;
	}	
	

	@Transactional(propagation = Propagation.REQUIRES_NEW)
	@Override
	public void uploadReportFileReference (Long invoiceGrpId,String referenceId,Integer reportId, String reportFileName,Integer userId) {
		UploadReportsFileReference upload = new UploadReportsFileReference();
		upload.setInvoiceGroupId(invoiceGrpId);
		upload.setFileReferenceId(referenceId);
		upload.setReportFileName(reportFileName);
		upload.setReportId(reportId);
		upload.setDeleted(0);
		upload.setCreatedBy(userId);
		upload.setCreatedOn(new Date());
		upload=entityManager.merge(upload);
		
	}
  	
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	@Override
	public void updateAuthToken(ExternalAppProperties tokenDetails) {		
		tokenDetails= entityManager.merge(tokenDetails);
	}

	@Override
	public ExternalAppProperties getAuthToken(String appName, Integer appId) {
		ExternalAppProperties tokenDetails=new ExternalAppProperties();
		Map<String,Object> params = new HashMap<String, Object>();
		params.put("appName", appName);
		params.put("appId", appId);
		tokenDetails = sessionTemplate.selectOne("timecardSqlMap.getTokenByAppId",params);
		return tokenDetails;
	}

	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public FileReviewLog saveFileReviewLog(FileReviewLog fileReviewLog) {
		return entityManager.merge(fileReviewLog);
	}

	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public FileInput saveFileInputData(FileInput fileInput) {
		return entityManager.merge(fileInput);
	}
	@Override
	public List<FileDataVO> getClientMissingFMSOrgDetails(){
		List<FileDataVO> fileDataVO = null;
		fileDataVO = sessionTemplate.selectList("clientSqlMap.getClientMissingFMSOrgDetails");
		return fileDataVO;
	}
	@Override
	public List<FileDataVO> getProjectMissingFMSOrgDetails(){
		List<FileDataVO> fileDataVO = null;
		fileDataVO = sessionTemplate.selectList("projectSqlMap.getProjectMissingFMSOrgDetails");
		return fileDataVO;
	}

	@Transactional(propagation = Propagation.REQUIRED)
	@Override
	public void jobStartedTime(String scheduleJob) {
		Map<String,Object> params=new HashMap<String,Object>();
		params.put("scheduleJob", scheduleJob);
		Integer jobId = sessionTemplate.selectOne("invoiceSqlMap.getJobSchedules", params);
		ScheduleJobs scheduleJobs = entityManager.find(ScheduleJobs.class, jobId);
		Date toDayDate = new Date();
		SimpleDateFormat formatter = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
		String formattedDate = formatter.format(toDayDate);
		scheduleJobs.setRecentJobLauchTime(formattedDate);
		entityManager.merge(scheduleJobs);
	}

	@Override
	public List<InvoiceNumberSageExportDto> getInvoiceNumbersForSageExport() {
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("limit", 1000);
		List<InvoiceNumberSageExportDto> invoiceNumberSageExportDtos = sessionTemplate.selectList("invoiceSqlMap.getInvoiceNumbersForSageExport", parameters);
		return invoiceNumberSageExportDtos;
	}

	public List<FileDataVO> getDeleteFMSOrgDetails(Boolean isClient){
		List<FileDataVO> fileVO=new ArrayList<>();
		if(isClient) {
			fileVO=sessionTemplate.selectList("clientSqlMap.getDeleteClientFMSOrgDetails");		
			}
		else {
			fileVO=sessionTemplate.selectList("projectSqlMap.getDeleteProjectFMSOrgDetails");
			}
		return fileVO;
	}

	@Override
	public List<ImportErrorsDto> getImportErrorsList(Long sourceId, String sourceType, String severity){
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("sourceId", sourceId);
		params.put("sourceType", sourceType);
		params.put("severity", severity);
		List<ImportErrorsDto> importErrorsList = sessionTemplate.selectList("batchSqlMap.getImportErrorsList", params);
		return importErrorsList;
	}


	@Override
	public ImportErrors saveOrUpdateImportErrors(ImportErrors importErrors) {
		logger.info("CommonDaoImpl -> saveOrUpdateImportErrors");
		importErrors = entityManager.merge(importErrors);
		return importErrors;
	}

	@Override
	public void saveTaxLog(String taxDataJson,Integer eorEmployeeId, Long invoiceGroupId,Long timecardHeaderId) {
		try{
			SymmetryTaxLog stlog = new SymmetryTaxLog();
			stlog.setLogMsg(taxDataJson);
			stlog.setInvoiceGroupId(invoiceGroupId);
			stlog.setEorEmployeeId(eorEmployeeId);
			stlog.setTimecardHeaderId(timecardHeaderId);
			stlog.setCreatedOn(new Date());
			entityManager.persist(stlog);
			entityManager.clear();

		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		}
	}

	@Override
	public Map<String, Object> getClientAndProjectFMSOrgDetails(Integer projectId){
		Map<String, Object> fmsPOrgDetails = null;
		fmsPOrgDetails =sessionTemplate.selectOne("clientSqlMap.getClientAndProjectFMSOrgDetails", projectId);
		return fmsPOrgDetails;
	}
}
