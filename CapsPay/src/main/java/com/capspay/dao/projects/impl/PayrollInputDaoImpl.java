package com.capspay.dao.projects.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import com.capspay.dao.common.CommonDao;
import com.capspay.service.common.PayrollModificationsNotifier;
import com.fasterxml.jackson.core.JsonProcessingException;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.projects.PayrollInputDao;
import com.capspay.dto.timecard.FileInputDto;
import com.capspay.model.projects.PayrollInput;

@Repository
@Transactional
public class PayrollInputDaoImpl implements PayrollInputDao {

	private static final Logger logger = LoggerFactory.getLogger(PayrollInputDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	Environment environment;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Autowired
	PayrollModificationsNotifier payrollModificationsNotifier;
	@Autowired
	CommonDao commonDao;
	
	@Override
	public PayrollInput saveOrUpdatePayrollInput(PayrollInput payrollInput, Integer userId) {
		logger.info("PayrollInputDaoImpl -> saveOrUpdatePayrollInput");
		
		if(payrollInput.getPayrollInputId()!=null && payrollInput.getPayrollInputId()>0) {
			payrollInput.setUpdatedBy(userId);
			payrollInput.setUpdatedOn(new Date());
		}else {
			payrollInput.setCreatedUser(userId);
			payrollInput.setCreateDatetime(new Date());
		}
		payrollInput.setDeleted(0);
		payrollInput =  entityManager.merge(payrollInput);
		entityManager.flush();
		return payrollInput;
	}

	@Override
	public PayrollInput getDetailsByTrackingId(String packageTrackingId) {
		logger.debug("PayrollInputDaoImpl -> getDetailsByTrackingId");
		Long inputId=sessionTemplate.selectOne("batchSqlMap.getInputIdForTrackingId", packageTrackingId);
		logger.info("Package Tracking Id - "+packageTrackingId+"| Input Id - "+inputId);
		if(inputId==null) {
			return null;
		}
		PayrollInput payrollInput=entityManager.find(PayrollInput.class, inputId);
		return payrollInput;
	}

	@Override
	public String getJsonforBatchTimecarsds(Long batchId) {
		logger.debug("PayrollInputDaoImpl -> getJsonforBatchTimecarsds" + batchId);
		//String str=sessionTemplate.selectOne("batchSqlMap.getJsonforBatchTimecarsds", batchId);
		return sessionTemplate.selectOne("batchSqlMap.getJsonforBatchTimecarsds", batchId);
	}

	@Override
	public List<Integer> getFileInputIdsForBatch(Long batchId) {
		logger.debug("PayrollInputDaoImpl -> getFileInputIdsForBatch" + batchId);
		return sessionTemplate.selectList("batchSqlMap.getFileInputIdsForBatch", batchId);
	}
	
	@Override
	public List<FileInputDto> getFileInputIdsForRefIds(List<String> fileIds) {
		logger.debug("PayrollInputDaoImpl -> getFileInputIdsForRefIds");
		List<FileInputDto> fileinputList=new ArrayList<FileInputDto>();
		FileInputDto inputDto=null;
		/*
		String fileRefIds="";
		for(String str : fileIds) {
			fileRefIds+="'"+str+"',";
		}
		return sessionTemplate.selectList("batchSqlMap.getFileInputIdsForRefIds", fileRefIds.replaceAll(",$", ""));
		*/
		for(String fileRefId : fileIds) {
			inputDto=sessionTemplate.selectOne("batchSqlMap.getFileInputIdsForRefIds", fileRefId);
			fileinputList.add(inputDto);
			inputDto=null;
		}
		return fileinputList;
	}

	@Override
	public Integer processReviewTimecards(Long payrollInputId, Integer userId) {
		logger.debug("PayrollInputDaoImpl -> processReviewTimecards");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("payrollInputId", payrollInputId);
		params.put("userId", userId);
		return sessionTemplate.selectOne("batchSqlMap.processReviewTimecards", params);
	}
	
	@Override
	public void updateIsEmptyInput(Long batchId, String fileRefId, Integer isEmpty) {
		logger.debug("PayrollInputDaoImpl -> updateIsEmptyInput");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("fileRefId", fileRefId);
		params.put("isEmpty", isEmpty);
		sessionTemplate.update("batchSqlMap.updateIsEmptyInput", params);	
	}
	
	@Override
	public Integer getReviewLogIdForFile(Long batchId, String fileName) {
		logger.debug("PayrollInputDaoImpl -> getReviewLogIdForFile" + batchId);
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("fileName", fileName);
		return sessionTemplate.selectOne("batchSqlMap.getReviewLogIdForFile", params);
	}
	
	@Override
	public Integer updateStatusForFile(Integer fileInputId, Integer updateUser) {
		logger.debug("PayrollInputDaoImpl -> updateStatusForFile" + fileInputId);
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("fileInputId", fileInputId);
		params.put("updateUser", updateUser);
		return sessionTemplate.update("batchSqlMap.updateStatusForFile", params);
	}

	public Map<String, Object> getEntityUpdates(Long batchId, String entity) {
		return sessionTemplate.selectOne("timecardSqlMap.get" + entity + "Updates", batchId);
	}

	@Override
	public void payrollModificationsNotifier(Map<String, Object> payrolModifyDetails) throws JsonProcessingException {
		/*try {
			if (environment.getProperty("PMN_API_URL") != null && !environment.getProperty("PMN_API_URL").isEmpty()) {
				Long entityId = null;
				Map<String, Object> payrolModifySouceDetails = new HashMap<String, Object>();

				if (payrolModifyDetails.containsKey("batchId") && !"".equals(payrolModifyDetails.get("batchId") + "")) {
					entityId = (Long) payrolModifyDetails.get("batchId");
					payrolModifySouceDetails = this.getEntityUpdates(entityId, "Batch");
					if (payrolModifySouceDetails != null && payrolModifySouceDetails.size() > 0) {
						payrolModifySouceDetails.put("entity", "Batch");
					}
					commonDao.saveAPILog("payrollModificationsNotifier ", "PayrollNotifications Batch", "Batch SouceDetails = " + payrolModifySouceDetails, "");
				} else if (payrolModifyDetails.containsKey("Project_location_id") && !"".equals(payrolModifyDetails.get("Project_location_id") + "")) {
					entityId = Long.valueOf((Integer) payrolModifyDetails.get("Project_location_id"));
					payrolModifySouceDetails = this.getEntityUpdates(entityId, "ProjectLocation");
					if (payrolModifySouceDetails != null && payrolModifySouceDetails.size() > 0) {
						payrolModifySouceDetails.put("entity", "ProjectLocation");
						payrolModifySouceDetails.put("payrollUserId", payrolModifyDetails.get("userId"));
					}
					commonDao.saveAPILog("payrollModificationsNotifier ", "PayrollNotifications ProjectLocation", "ProjectLocation SouceDetails = " + payrolModifySouceDetails, "");
				} else if (payrolModifyDetails.containsKey("project_id") && !"".equals(payrolModifyDetails.get("project_id") + "")) {
					entityId = Long.valueOf((Integer) payrolModifyDetails.get("project_id"));
					//payrolModifySouceDetails = this.getEntityUpdates(entityId, "Project");
					payrolModifySouceDetails.put("entity", "Project");
					payrolModifySouceDetails.put("payrollId", entityId);
					payrolModifySouceDetails.put("payrollUserId", payrolModifyDetails.get("userId"));
					payrolModifySouceDetails.put("externalReferenceId", payrolModifyDetails.get("externalReferenceId"));
					commonDao.saveAPILog("payrollModificationsNotifier ", "PayrollNotifications Project", "ProjectLocation SouceDetails = " + payrolModifySouceDetails, "");
				} else if (payrolModifyDetails.containsKey("client_id") && !"".equals(payrolModifyDetails.get("client_id") + "")) {
					entityId = Long.valueOf((Integer) payrolModifyDetails.get("client_id"));
					//payrolModifySouceDetails = this.getEntityUpdates(entityId, "Client");
					payrolModifySouceDetails.put("entity", "Client");
					payrolModifySouceDetails.put("payrollId", entityId);
					payrolModifySouceDetails.put("payrollUserId", payrolModifyDetails.get("userId"));
					commonDao.saveAPILog("payrollModificationsNotifier ", "PayrollNotifications Client", "ProjectLocation SouceDetails = " + payrolModifySouceDetails, "");
				} else if (payrolModifyDetails.containsKey("timecardHeaderId") && !"".equals(payrolModifyDetails.get("timecardHeaderId") + "")) {
					entityId = (Long) payrolModifyDetails.get("timecardHeaderId");
					payrolModifySouceDetails = this.getEntityUpdates(entityId, "Timecard");
					if (payrolModifySouceDetails != null && payrolModifySouceDetails.size() > 0) {
						payrolModifySouceDetails.put("entity", "Timecard");
					}
					commonDao.saveAPILog("payrollModificationsNotifier ", "PayrollNotifications Timecard", "Time Card SouceDetails = " + payrolModifySouceDetails, "");
				} else if (payrolModifyDetails.containsKey("employee_id") && !"".equals(payrolModifyDetails.get("employee_id") + "")) {
					if (payrolModifyDetails.containsKey("batchId_emp") && !"".equals(payrolModifyDetails.get("batchId_emp") + "")) {
						entityId = (Long) payrolModifyDetails.get("batchId_emp");
						payrolModifySouceDetails = this.getEntityUpdates(entityId, "Employee");
					}
					payrolModifySouceDetails.put("entity", "Employee");
					payrolModifySouceDetails.put("payrollId", payrolModifyDetails.get("employee_id"));
					payrolModifySouceDetails.put("payrollUserId", payrolModifyDetails.get("userId"));
					commonDao.saveAPILog("payrollModificationsNotifier ", "PayrollNotifications Employee", "Employee SouceDetails = " + payrolModifySouceDetails, "");
				} else if (payrolModifyDetails.containsKey("proj_employee_id") && !"".equals(payrolModifyDetails.get("proj_employee_id") + "")) {
					entityId = (Long) payrolModifyDetails.get("proj_employee_id");
					payrolModifySouceDetails = this.getEntityUpdates(entityId, "ProjectEmployee");
					if (payrolModifySouceDetails != null && payrolModifySouceDetails.size() > 0) {
						payrolModifySouceDetails.put("entity", "Employee");
						payrolModifySouceDetails.put("payrollUserId", payrolModifyDetails.get("userId"));
					}
					commonDao.saveAPILog("payrollModificationsNotifier ", "PayrollNotifications ProjectEmployee", "ProjectEmployee SouceDetails = " + payrolModifySouceDetails, "");
				} else if (payrolModifyDetails.containsKey("client_employee_id") && !"".equals(payrolModifyDetails.get("client_employee_id") + "")) {
					entityId = (Long) payrolModifyDetails.get("client_employee_id");
					payrolModifySouceDetails = this.getEntityUpdates(entityId, "ClientEmployee");
					if (payrolModifySouceDetails != null && payrolModifySouceDetails.size() > 0) {
						payrolModifySouceDetails.put("entity", "Employee");
						payrolModifySouceDetails.put("payrollUserId", payrolModifyDetails.get("userId"));
					}
					commonDao.saveAPILog("payrollModificationsNotifier ", "PayrollNotifications ClientEmployee", "ClientEmployee SouceDetails = " + payrolModifySouceDetails, "");
				}
				commonDao.saveAPILog("payrollModificationsNotifier ", "PayrollNotifications", " Size = " + payrolModifySouceDetails.size(), "");

				//integrate capspayOne notification method here
				if (payrolModifySouceDetails != null && payrolModifySouceDetails.size() > 0) {
					payrolModifySouceDetails.put("action", payrolModifyDetails.get("action"));
					payrollModificationsNotifier.sendtoNotifierApi(payrolModifySouceDetails);
					commonDao.saveAPILog("payrollModificationsNotifier ", "PayrollNotifications Sent to API", " After notifier Call ", "");
				}
			}
		} catch (Exception e) {
			logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
			commonDao.saveAPILog(e.getStackTrace()[1].getMethodName(), "PayrollNotifications Exception", "Exception Message : " + e.getStackTrace()[1].getClassName() + ":" + e.getMessage(), "");
		}*/

	}

}
