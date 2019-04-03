package com.capspay.dao.projects.impl;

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

import com.capspay.dao.projects.ProjectBenefitGroupDao;
import com.capspay.dto.combo.XMLContractTypeComboDto;
import com.capspay.dto.projects.ProjectBenefitGroupDto;
import com.capspay.model.projects.ProjectBenefitGroup;
import com.capspay.model.setup.ContractUnionBenefit;

@Repository
public class ProjectBenefitGroupDaoImpl implements ProjectBenefitGroupDao {

	private static final Logger logger = LoggerFactory.getLogger(ProjectBenefitGroupDaoImpl.class);

	@PersistenceContext
	EntityManager entityManager;

	@Autowired
	SqlSessionTemplate sessionTemplate;

	@Override
	public List<ProjectBenefitGroupDto> getProjectBenefitGroupList(Integer projectId) {
		logger.info("ProjectBenefitGroupDaoImpl -> getProjectBenefitGroupList");
		return sessionTemplate.selectList("projectBenefitGroupSqlMap.getProjectBenefitGroupList", projectId);
	}
	
	@Override
	public List<ProjectBenefitGroupDto> getProjectBenefitGroupListOnlySAGAFRA(Integer projectId) {
		logger.info("ProjectBenefitGroupDaoImpl -> getProjectBenefitGroupListOnlySAGAFRA");
		return sessionTemplate.selectList("projectBenefitGroupSqlMap.getProjectBenefitGroupListOnlySAGAFRA", projectId);
	}

	@Override
	public ProjectBenefitGroup saveOrUpdateProjectBenefitGroup(ProjectBenefitGroup projectBenefitGroup) {
		logger.info("ProjectBenefitGroupDaoImpl -> saveOrUpdateProjectBenefitGroup");
		return entityManager.merge(projectBenefitGroup);
	}

	@Override
	public List<XMLContractTypeComboDto> getXMLContractTypeList() {
		logger.info("ProjectBenefitGroupDaoImpl -> getXMLContractTypeList");
		return sessionTemplate.selectList("projectBenefitGroupSqlMap.getXMLContractTypeList");
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	
	@Override
	public List<ContractUnionBenefit> getProjectbenefitGroupDataFromContractBenefitGroup(Integer projectId) {
		logger.info("Entry into getProjectbenefitGroupDataFromContractBenefitGroup method  projectId " + projectId);
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("projectId", projectId);
		return sessionTemplate.selectList("projectBenefitGroupSqlMap.getProjectbenefitGroupDataFromContractBenefitGroup", parameterMap);
	}
	
	
}
