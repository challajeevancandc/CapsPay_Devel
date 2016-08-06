package com.capspay.service.projects.impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.projects.ProjectBenefitGroupDao;
import com.capspay.dto.projects.ProjectBenefitGroupDto;
import com.capspay.model.projects.ProjectBenefitGroup;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.projects.ProjectBenefitGroupService;

@Service(value = "projectBenefitGroupService")
@Transactional
public class ProjectBenefitGroupServiceImpl extends ConcurrencyControllServiceUtility implements ProjectBenefitGroupService {

	private static final Logger logger = LoggerFactory.getLogger(ProjectBenefitGroupServiceImpl.class);
	
	@Autowired
	ProjectBenefitGroupDao projectBenefitGroupDao;

	@Override
	public List<ProjectBenefitGroupDto> getProjectBenefitGroupList(Integer projectId) throws Exception {
		logger.info("ProjectBenefitGroupServiceImpl -> getProjectBenefitGroupList");
		try {
			return this.projectBenefitGroupDao.getProjectBenefitGroupList(projectId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public ProjectBenefitGroupDto saveOrUpdateProjectBenefitGroup(ProjectBenefitGroupDto projectBenefitGroupDto) throws Exception {
		logger.info("ProjectBenefitGroupServiceImpl -> saveOrUpdateProjectBenefitGroup");
		try {
			ProjectBenefitGroup projectBenefitGroup = new ProjectBenefitGroup();
						//Concurrency Control
			if (projectBenefitGroupDto.getProjectBenefitGroupId() != null && projectBenefitGroupDto.getProjectBenefitGroupId() > 0) {
				projectBenefitGroup = getEntityById(ProjectBenefitGroup.class, projectBenefitGroupDto.getProjectBenefitGroupId());
				checkConcurrencyControl(projectBenefitGroup.getUpdateCount(), projectBenefitGroupDto.getUpdateCount());
			}
						//Save/Update/Delete
			BeanUtils.copyProperties(projectBenefitGroupDto, projectBenefitGroup);
			if (projectBenefitGroupDto.getProjectBenefitGroupId() == null || projectBenefitGroupDto.getProjectBenefitGroupId() < 1) {
				projectBenefitGroup.setProjectBenefitGroupId(null);
				projectBenefitGroup.setUpdateCount(0);
			} else {
				projectBenefitGroup.setUpdateCount(projectBenefitGroupDto.getUpdateCount() + 1);
			}
			projectBenefitGroup.setUpdateDatetime(new Date());
			projectBenefitGroup.setBenefitGroupId(projectBenefitGroup.getBenefitGroupId() == null || projectBenefitGroup.getBenefitGroupId() == 0 ? null : projectBenefitGroup.getProjectBenefitGroupId());
			projectBenefitGroup.setBenefitProjectId(projectBenefitGroup.getBenefitProjectId() == null || projectBenefitGroup.getBenefitProjectId() == 0 ? null : projectBenefitGroup.getBenefitProjectId());
			projectBenefitGroup.setBenefitSubProjectId(projectBenefitGroup.getBenefitSubProjectId() == null || projectBenefitGroup.getBenefitSubProjectId() == 0 ? null : projectBenefitGroup.getBenefitSubProjectId());
			projectBenefitGroup = this.projectBenefitGroupDao.saveOrUpdateProjectBenefitGroup(projectBenefitGroup);
			BeanUtils.copyProperties(projectBenefitGroup, projectBenefitGroupDto);
			return projectBenefitGroupDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

}
