package com.capspay.service.projects.impl;

import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.projects.ProjectDao;
import com.capspay.service.projects.ProjectService;

@Service(value = "projectService")
@Transactional
public class ProjectServiceImpl implements ProjectService {
	
	private static final Logger logger = LoggerFactory.getLogger(ProjectServiceImpl.class);

	@Autowired
	ProjectDao projectDao;
	
	@Override
	public List<Object[]> getAllProjectComboList(Long clientId, Long projectId) {
		logger.info("ProjectServiceImpl -> getAllProjectList");
		return projectDao.getAllProjectComboList(clientId, projectId);
	}

	@Override
	public List<Object[]> getRecentProjectComboListByClientId(Long clientId) {
		logger.info("ProjectServiceImpl -> getRecentProjectListByClientId");
		return projectDao.getRecentProjectComboListByClientId(clientId);
	}
	
	@Override
	public List<Object[]> getCurrentProjectDetailByProjectId(final Long projectId) {
		logger.info("ProjectServiceImpl -> getCurrentProjectDetailByProjectId");
		return projectDao.getCurrentProjectDetailByProjectId(projectId);
	}
	
	public void setProjectDao(final ProjectDao projectDao) {
		this.projectDao = projectDao;
	}




}
