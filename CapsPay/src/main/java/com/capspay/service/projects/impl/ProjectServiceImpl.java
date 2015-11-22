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
	public List<ProjectHeaderComboDto> getProjectHeaderComboList(Long clientId, Long projectId) throws Exception {
		logger.info("ProjectServiceImpl -> getProjectHeaderComboList");
		try {
			if (projectId == null) {
				projectId = 0L;
			}
			List<ProjectHeaderComboDto> projectHeaderComboDto = projectDao.getProjectHeaderComboList(clientId, projectId);
			return projectHeaderComboDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public List<ProjectHeaderComboDto> getRecentProjectHeaderComboListByClientId(Long clientId) throws Exception {
		logger.info("ProjectServiceImpl -> getRecentProjectHeaderComboListByClientId");
		try {
			List<ProjectHeaderComboDto> projectHeaderComboDto = projectDao.getRecentProjectHeaderComboListByClientId(clientId);
			return projectHeaderComboDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public List<Object[]> getCurrentProjectDetailByProjectId(final Long projectId) throws Exception {
		logger.info("ProjectServiceImpl -> getCurrentProjectDetailByProjectId");
		try {
			return projectDao.getCurrentProjectDetailByProjectId(projectId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	public void setProjectDao(final ProjectDao projectDao) {
		this.projectDao = projectDao;
	}

}
