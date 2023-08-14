package com.capspay.dao.projects.impl;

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

import com.capspay.dao.projects.ProjectBatchFeeDao;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.projects.ProjectBatchFeeDto;
import com.capspay.model.projects.ProjectBatchFee;

@Repository
public class ProjectBatchFeeDaoImpl implements ProjectBatchFeeDao {

	private static final Logger logger = LoggerFactory.getLogger(ProjectBatchFeeDaoImpl.class);

	@PersistenceContext
	EntityManager entityManager;

	@Autowired
	SqlSessionTemplate sessionTemplate;

	@Override
	public List<ProjectBatchFeeDto> getProjectBatchFeeList(final Integer projectId) throws Exception {
		logger.info("ProjectBatchFeeDaoImpl -> getProjectBatchFeeList");
		return sessionTemplate.selectList("projectBatchFeeSqlMap.getProjectBatchFeeList", projectId);
	}

	@Override
	public ProjectBatchFee saveOrUpdateProjectBatchFee(ProjectBatchFee projectBatchFee) throws Exception {
		logger.info("ProjectBatchFeeDaoImpl -> saveOrUpdateProjectBatchFee");
		return entityManager.merge(projectBatchFee);
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	

	@Override
	public List<RulesEffectiveDateComboDto> getProjBatchEffectiveDateList(Integer feeTypeId) {
		return sessionTemplate.selectList("projectBatchFeeSqlMap.getProjBatchEffectiveDateList", feeTypeId);
	}
	
	@Override
	public ProjectBatchFeeDto getProjBatchDetails(Integer feeTypeId, Date effectiveDate)throws Exception {
		logger.info("ProjectBatchFeeDaoImpl -> getclientDetails");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("feeTypeId", feeTypeId);
		params.put("effectiveDate", effectiveDate);
		ProjectBatchFeeDto obj = sessionTemplate.selectOne("projectBatchFeeSqlMap.getProjectBatchFeeListeffectivedate", params);
		return obj;
	} 

	@Override
	public ProjectBatchFeeDto getProjBatchExistingEffectiveDate(Integer feeTypeId, String effectiveDate) {
		logger.info("ProjectBatchFeeDaoImpl -> getProjBatchExistingEffectiveDate");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("feeTypeId", feeTypeId);
		params.put("effectiveDate", effectiveDate);
		ProjectBatchFeeDto obj = sessionTemplate.selectOne("projectBatchFeeSqlMap.getProjBatchExistingEffectiveDate", params);
		return obj;
	}
	
	@Override
	public void updateExistingExpDate(Integer feeTypeId, String effectiveDate, String expiryDate) {
		logger.info("ProjectBatchFeeDaoImpl -> updateExistingExpDate");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("feeTypeId", feeTypeId);
		params.put("effectiveDate", effectiveDate);
		params.put("expiryDate", expiryDate);
		sessionTemplate.update("projectBatchFeeSqlMap.updateExistingExpDate", params);
		
	}
	
}
