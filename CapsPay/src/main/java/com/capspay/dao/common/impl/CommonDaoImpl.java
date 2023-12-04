package com.capspay.dao.common.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.common.CommonDao;
import com.capspay.dto.combo.EmployeeTypeComboDto;
import com.capspay.dto.common.StateDto;
import com.capspay.dto.eor.OriginalCheckFMSDto;
import com.capspay.dto.eor.UploadBatchFMSDto;
import com.capspay.model.common.APILog;
import com.capspay.model.common.Country;
import com.capspay.model.common.DeductionClass;
import com.capspay.model.common.ExternalAppProperties;
import com.capspay.model.common.ScheduleJobLog;
import com.capspay.model.common.UploadReportsFileReference;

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
			scheduleJobLog.setJobType(jobType);
			scheduleJobLog.setMessage(message);
			scheduleJobLog.setParams(param);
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
	@Override
	public Map<String,Object> validateToken(String appName,Integer appId) {
		List<String>	tokenAndHours=null;
		Map<String,Object> params = new HashMap<String, Object>();
		params.put("appName", appName);
		params.put("appId", appId);	
		Map<String,Object> params2 = new HashMap<String, Object>();
		params2=sessionTemplate.selectOne("userSqlMap.getValidToken",params);
		return params2;
	}
	@Override
	public ExternalAppProperties validateIPCPToken(String appName, Integer appId) {
		ExternalAppProperties tokenDetails=new ExternalAppProperties();
		Map<String,Object> params = new HashMap<String, Object>();
		params.put("appName", appName);
		params.put("appId", appId);
		tokenDetails = sessionTemplate.selectOne("timecardSqlMap.getTokenByAppId",params);
		return tokenDetails;
	}
	
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	@Override
	  public void updateToken(String appName,Integer appId,String token,Long propertyId) { ExternalAppProperties tokenDetails=new
	  ExternalAppProperties(); Byte b=0; tokenDetails.setExternalAppName(appName);
	  tokenDetails.setExternalAppPropertyId(propertyId);
	  tokenDetails.setExternalAppID(appId);
	  tokenDetails.setPropertyName("Token"); tokenDetails.setPropertyValue(token);
	  tokenDetails.setIsDeleted(b);
	  tokenDetails.setRequestedBy("");
	  
	  tokenDetails= entityManager.merge(tokenDetails); }
	  
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	@Override
	public void updateIPCPToken(String appName, Integer appId, String token, Long propertyID, Date expiryDateTime, String requestedBy) {
		ExternalAppProperties tokenDetails=new ExternalAppProperties();			
		tokenDetails.setExternalAppPropertyId(propertyID);
		tokenDetails.setExternalAppName(appName);
		tokenDetails.setPropertyName("Token");
		tokenDetails.setPropertyValue(token);
		tokenDetails.setIsDeleted((byte)0);
		tokenDetails.setExternalAppID(appId);
		tokenDetails.setExpiryDateTime(expiryDateTime);
        tokenDetails.setRequestedBy(requestedBy);

		tokenDetails= entityManager.merge(tokenDetails);
	}
}
