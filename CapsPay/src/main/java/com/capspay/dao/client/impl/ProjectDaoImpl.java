package com.capspay.dao.client.impl;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.client.ProjectDao;
import com.capspay.dto.client.ProjectDto;
import com.capspay.dto.combo.ProjectHeaderComboDto;
import com.capspay.model.client.Project;

/**
 * DB layer for cl_project(Projects) table
 * 
 * @author svangara
 * 
 */

@Repository
@SuppressWarnings("unchecked")
public class ProjectDaoImpl implements ProjectDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ProjectDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Override
	public List<ProjectHeaderComboDto> getProjectHeaderComboList(final Long clientId, final Long projectId) {
		logger.info("ProjectDaoImpl -> getProjectHeaderComboList");
		List<ProjectHeaderComboDto> projectHeaderComboDto = new ArrayList<ProjectHeaderComboDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("projectId", projectId);
		try {
			projectHeaderComboDto = sessionTemplate.selectList("projectHeaderComboSqlMap.getProjectHeaderComboList", params);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return projectHeaderComboDto;
	}

	@Override
	public List<ProjectHeaderComboDto> getRecentProjectHeaderComboListByClientId(final Long clientId) {
		logger.info("ProjectDaoImpl -> getRecentProjectListByClientId");
		List<ProjectHeaderComboDto> projectHeaderComboDto = new ArrayList<ProjectHeaderComboDto>();
		try {
			projectHeaderComboDto = sessionTemplate.selectList("projectHeaderComboSqlMap.getRecentProjectHeaderComboListByClientId", clientId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return projectHeaderComboDto;
	}

	@Override
	public List<ProjectHeaderComboDto> getCurrentProjectDetailByProjectId(final Long projectId) {
		logger.info("ProjectDaoImpl -> getCurrentProjectDetailByProjectId");
		return sessionTemplate.selectList("projectHeaderComboSqlMap.getCurrentProjectDetailByProjectId", projectId);
	}
	
	@Override
	public List<ProjectDto> getProjectList(Long clientId) {
		logger.info("ProjectDaoImpl -> getProjectList");
		return sessionTemplate.selectList("projectSqlMap.getProjectList", clientId);
	}
	
	@Override
	public Project saveOrUpdateProject(Project project) {
		logger.info("ProjectDaoIpml -> saveOrUpdateProject");
		project = entityManager.merge(project);
		return project;
	}
	
	@Override
	public String checkForDuplicateProjectName(Long clientId, String projectName, Long projectId) {
		logger.info("ProjectDaoIpml -> checkForDuplicateProjectName");
		String idCheck = "";
		if (projectId == null) {
			projectId = 0L;
		}
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("clientId", clientId);
		parameterMap.put("projectName", projectName);
		parameterMap.put("projectId", projectId);
		idCheck = sessionTemplate.selectOne("projectSqlMap.checkForDuplicateProjectName", parameterMap);
		if (idCheck != null)
			idCheck = idCheck.toString();
		return idCheck;
	}
	
	@Override
	public String checkForDuplicateJobNumber(Long clientId, String jobNumber, Long projectId) {
		logger.info("ProjectDaoIpml -> checkForDuplicateJobNumber");
		String idCheck = "";
		if (projectId == null) {
			projectId = 0L;
		}
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("clientId", clientId);
		parameterMap.put("jobNumber", jobNumber);
		parameterMap.put("projectId", projectId);
		idCheck = sessionTemplate.selectOne("projectSqlMap.checkForDuplicateJobNumber", parameterMap);
		if (idCheck != null)
			idCheck = idCheck.toString();
		return idCheck;
	}
	
	@Override
	public void insertProjectDefaults(Long projectId, Long updateUser) {
		logger.info("ProjectDaoIpml -> insertProjectDefaults");
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("updateUser", updateUser);
		parameterMap.put("projectId", projectId);
		sessionTemplate.insert("projectSqlMap.insertProjectDefaults", parameterMap);
	}
	
	@Override
	public String checkProjectInUse(Long projectId) {
		logger.info("ProjectDaoIpml -> checkProjectInUse");
		String inUse = "";
		inUse = sessionTemplate.selectOne("projectSqlMap.checkProjectInUse", projectId);
		if (inUse != null)
			inUse = inUse.toString();
		return inUse;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
