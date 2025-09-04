package com.capspay.dao.eor.impl;

import java.util.ArrayList;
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

import com.capspay.dao.eor.WorkListDao;
import com.capspay.dto.combo.ProjectHeaderComboDto;
import com.capspay.dto.eor.BatchCoverSheetDto;
import com.capspay.dto.eor.WorkListDto;

@Repository
public class WorkListDaoImpl implements WorkListDao {

    private static final Logger logger = LoggerFactory.getLogger(WorkListDaoImpl.class);

    @PersistenceContext
    private EntityManager entityManager;

    @Autowired
    private SqlSessionTemplate sessionTemplate;
    
    @Override
	public List<WorkListDto> getWorkListDetails(Integer eorId, Integer clientId, Integer projectId, Long batchId, Integer clientTypeId, Integer projectTypeId, Integer officeId, Integer coordinatorUserId, String batchStatus, String fromDueDate, String toDueDate, Integer updatedBy, Integer clientParentId, String checkPrintDate,Integer isToIncludeAdditional) {
		logger.info("WorkListDaoImpl -> getWorkList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("clientId", clientId);
		params.put("projectId", projectId);
		params.put("batchId", batchId);
		params.put("clientTypeId", clientTypeId);
		params.put("projectTypeId", projectTypeId);
		params.put("officeId", officeId);		
		params.put("coordinatorUserId", coordinatorUserId);
		params.put("batchStatus", batchStatus);
		params.put("fromDueDate", fromDueDate);
		params.put("toDueDate", toDueDate);
		params.put("updatedBy", updatedBy);
		params.put("clientParentId", clientParentId);
		params.put("checkPrintDate", (checkPrintDate == null || checkPrintDate.trim().isEmpty()) ? null : checkPrintDate);
		params.put("isToIncludeAdditional", (isToIncludeAdditional != null ? isToIncludeAdditional : 0));
		return sessionTemplate.selectList("workListSqlMap.getWorkListDetails", params);
	}
    
    @Override
    public void updateWorkListDetailsInBatch(WorkListDto workListDto) {
    	logger.info("WorkListDaoImpl -> updateWorkListDetailsInBatch");
    	sessionTemplate.update("workListSqlMap.updateWorkListDetailsInBatch", workListDto);
    }
    
    @Override
    public List<ProjectHeaderComboDto> getProjectComboListByClientId(final Integer clientId) {
		logger.info("BatchInquiryDaoImpl -> getProjectComboListByClientId");
		List<ProjectHeaderComboDto> projectHeaderComboDto = new ArrayList<ProjectHeaderComboDto>();
		try {
			projectHeaderComboDto = sessionTemplate.selectList("workListSqlMap.getProjectComboByClientId", clientId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return projectHeaderComboDto;
	}

	@Override
	public List<BatchCoverSheetDto> getBatchCoverSheetDataByBatchId(Integer batchId, Integer updatedBy) throws Exception {
		logger.info("WorkListDaoImpl -> getBatchCoverSheetDataByBatchId");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("updatedBy", updatedBy);
		return sessionTemplate.selectList("workListSqlMap.getBatchCoverSheetDataByBatchId", params);
	}
	
	@Override
	public void updateBatchCoverSheet(BatchCoverSheetDto coverSheetDto) {
    	logger.info("WorkListDaoImpl -> updateBatchCoverSheet");
    	sessionTemplate.update("workListSqlMap.updateBatchCoverSheet", coverSheetDto);
    }

	@Override
	public String isPayrollCoordinator(Integer securityUserId) {
		logger.info("WorkListDaoImpl -> isPayrollCoordinator securityUserId: " + securityUserId );
		return sessionTemplate.selectOne("workListSqlMap.isPayrollCoordinator", securityUserId);
	}
}