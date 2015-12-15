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

import com.capspay.dao.projects.ProjectContractDao;
import com.capspay.dto.projects.ProjectContractDto;
import com.capspay.model.projects.ProjectContract;

@Repository
public class ProjectContractDaoImpl implements ProjectContractDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ProjectContractDaoImpl.class);
	
	@PersistenceContext
	EntityManager entityManager;
	
	@Autowired
	SqlSessionTemplate sessionTemplate;

	@Override
	public List<ProjectContractDto> getProjectContractList(Integer projectId) {
		logger.info("ProjectContractServiceImpl -> getProjectContractList");
		return sessionTemplate.selectList("projectContractSqlMap.getProjectContractList", projectId);
	}

	@Override
	public ProjectContract saveOrUpdateProjectContract(ProjectContract projectContract) {
		logger.info("ProjectContractServiceImpl -> saveOrUpdateProjectContract");
		return entityManager.merge(projectContract);
	}
	
	@Override
	public Integer checkTargetProjectHasContracts(Integer copyToProjectId) {
		logger.info("ProjectContractServiceImpl -> checkTargetProjectHasContracts");
		return sessionTemplate.selectOne("projectContractSqlMap.checkTargetProjectHasContracts", copyToProjectId);
	}
	
	@Override
	public ProjectContractDto deleteTargetContracts(Integer copyToProjectId) {
		logger.info("ProjectContractServiceImpl -> deleteTargetContracts");
		sessionTemplate.update("projectContractSqlMap.deleteTargetContracts", copyToProjectId);
		return null;
	}
	
	@Override
	public void copyContracts(Integer copyToProjectId, Integer updateUser, Integer projectId) {
		logger.info("ProjectContractServiceImpl -> copyContracts");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("copyToProjectId", copyToProjectId);
		params.put("updateUser", updateUser);
		params.put("projectId", projectId);
		sessionTemplate.insert("projectContractSqlMap.copyContracts", params);
	}
	
	@Override
	public Integer checkDuplicateProjectContracts(Integer projectId, Integer contractId) {
		logger.info("ProjectContractServiceImpl -> checkDuplicateProjectContracts");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectId", projectId);
		params.put("contractId", contractId);
		return sessionTemplate.selectOne("projectContractSqlMap.checkDuplicateProjectContracts", params);
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
