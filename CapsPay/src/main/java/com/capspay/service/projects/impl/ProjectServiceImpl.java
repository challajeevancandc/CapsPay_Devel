package com.capspay.service.projects.impl;

import java.util.List;

import org.springframework.transaction.annotation.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.projects.ProjectDao;
import com.capspay.dto.combo.ProjectHeaderComboDto;
import com.capspay.service.projects.ProjectService;

@Service(value = "projectService")
@Transactional
public class ProjectServiceImpl implements ProjectService {
	
	private static final Logger logger = LoggerFactory.getLogger(ProjectServiceImpl.class);

	@Autowired
	ProjectDao projectDao;
	
	@Override
	public List<ProjectHeaderComboDto> getProjectHeaderComboList(Long clientId, Long projectId) {
		logger.info("ProjectServiceImpl -> getProjectHeaderComboList");
		if (projectId == null) {
			projectId = 0L;
		}
		List<ProjectHeaderComboDto> projectHeaderComboDto = projectDao.getProjectHeaderComboList(clientId, projectId);
		return projectHeaderComboDto;
	}

	@Override
	public List<ProjectHeaderComboDto> getRecentProjectHeaderComboListByClientId(Long clientId) {
		logger.info("ProjectServiceImpl -> getRecentProjectHeaderComboListByClientId");
		List<ProjectHeaderComboDto> projectHeaderComboDto = projectDao.getRecentProjectHeaderComboListByClientId(clientId);
		return projectHeaderComboDto;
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
