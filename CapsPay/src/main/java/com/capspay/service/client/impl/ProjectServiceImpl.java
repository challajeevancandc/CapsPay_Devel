package com.capspay.service.client.impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.client.ProjectDao;
import com.capspay.dto.client.ProjectDto;
import com.capspay.dto.combo.ProjectHeaderComboDto;
import com.capspay.model.client.Project;
import com.capspay.service.client.ProjectService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;

@Service(value = "projectService")
@Transactional
public class ProjectServiceImpl extends ConcurrencyControllServiceUtility implements ProjectService {
	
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

	@Override
	public List<ProjectDto> getProjectList(Long clientId) throws Exception {
		logger.info("ProjectServiceImpl -> getProjectList");
		try {
			return this.projectDao.getProjectList(clientId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public ProjectDto saveOrUpdateProject(ProjectDto projectDto) throws Exception {
		logger.info("ProjectServiceImpl -> saveOrUpdateProject");
		try {
			Project project = new Project();
			// check for Concurrency Control
			if (projectDto.getProjectId() != null && projectDto.getProjectId() > 0) {
				project = getEntityById(Project.class, projectDto.getProjectId());
				checkConcurrencyControl(project.getUpdateCount(), projectDto.getUpdateCount());
			}
			BeanUtils.copyProperties(projectDto, project);
			//Save/Update
			if (project.getProjectId() == null || project.getProjectId() <= 0) {
				project.setProjectId(null);
				project.setUpdateCount(0);
			} else {
				project.setUpdateCount(projectDto.getUpdateCount() + 1);
			}
			
			
			project.setUpdateDatetime(new Date());
			project = this.projectDao.saveOrUpdateProject(project);
			BeanUtils.copyProperties(project, projectDto);
			return projectDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	public void setProjectDao(final ProjectDao projectDao) {
		this.projectDao = projectDao;
	}

}
