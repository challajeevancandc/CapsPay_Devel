package com.capspay.dao.projects.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import com.capspay.dao.common.CommonDao;
import com.fasterxml.jackson.core.JsonProcessingException;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Repository;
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
		logger.info("PayrollInputDaoImpl -> getJsonforBatchTimecarsds" + batchId);
		//String str=sessionTemplate.selectOne("batchSqlMap.getJsonforBatchTimecarsds", batchId);
		return sessionTemplate.selectOne("batchSqlMap.getJsonforBatchTimecarsds", batchId);
	}

	@Override
	public List<Integer> getFileInputIdsForBatch(Long batchId) {
		logger.info("PayrollInputDaoImpl -> getFileInputIdsForBatch" + batchId);
		return sessionTemplate.selectList("batchSqlMap.getFileInputIdsForBatch", batchId);
	}
	
	@Override
	public List<FileInputDto> getFileInputIdsForRefIds(List<String> fileIds) {
		logger.info("PayrollInputDaoImpl -> getFileInputIdsForRefIds");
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
			if (inputDto != null) {
				fileinputList.add(inputDto);
			}
			inputDto=null;
		}
		return fileinputList;
	}

	@Override
	public Integer processReviewTimecards(Long payrollInputId, Integer userId, String comments) {
		logger.debug("PayrollInputDaoImpl -> processReviewTimecards");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("payrollInputId", payrollInputId);
		params.put("userId", userId);
		params.put("comments", comments);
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
		logger.info("PayrollInputDaoImpl -> getReviewLogIdForFile" + batchId);
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("fileName", fileName);
		return sessionTemplate.selectOne("batchSqlMap.getReviewLogIdForFile", params);
	}
	
	@Override
	public Integer updateStatusForFile(Integer fileInputId, Integer updateUser) {
		logger.info("PayrollInputDaoImpl -> updateStatusForFile" + fileInputId);
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("fileInputId", fileInputId);
		params.put("updateUser", updateUser);
		return sessionTemplate.update("batchSqlMap.updateStatusForFile", params);
	}

	@Override
	public Integer getIngestedTimecardCountByBatchId(Long batchId) {
		logger.info("PayrollInputDaoImpl -> getIngestedTimecardCountByBatchId: " + batchId);
		Integer count = sessionTemplate.selectOne("batchSqlMap.getIngestedTimecardCountByBatchId", batchId);
		return count != null ? count : 0;
	}

	@Override
	public Integer getDistinctIngestedTimecardCountByBatchId(Long batchId) {
		logger.info("PayrollInputDaoImpl -> getDistinctIngestedTimecardCountByBatchId: " + batchId);
		Integer count = sessionTemplate.selectOne("batchSqlMap.getDistinctIngestedTimecardCountByBatchId", batchId);
		return count != null ? count : 0;
	}
}