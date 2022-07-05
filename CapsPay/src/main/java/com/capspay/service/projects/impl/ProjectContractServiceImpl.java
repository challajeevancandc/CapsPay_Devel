package com.capspay.service.projects.impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.projects.ProjectContractDao;
import com.capspay.dto.projects.ProjectContractDto;
import com.capspay.model.projects.ProjectContract;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.projects.ProjectContractService;

@Service(value = "projectContractService")
@Transactional
public class ProjectContractServiceImpl extends ConcurrencyControllServiceUtility implements ProjectContractService {

	private static final Logger logger = LoggerFactory.getLogger(ProjectContractServiceImpl.class);

	@Autowired
	ProjectContractDao projectContractDao;

	@Override
	public List<ProjectContractDto> getProjectContractList(Integer projectId) throws Exception {
		logger.info("ProjectContractServiceImpl -> getProjectContractList");
		try {
			return projectContractDao.getProjectContractList(projectId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public ProjectContractDto saveOrUpdateProjectContract(ProjectContractDto projectContractDto) throws Exception {
		logger.info("ProjectContractServiceImpl -> saveOrUpdateProjectContract");
		Integer hasProjects = 0;
		Integer duplicateContracts = 0;
		try {
			ProjectContract projectContract = new ProjectContract();
			if (projectContractDto.getCopyToProjectId() != null && projectContractDto.getCopyToProjectId() > 0) {// Copy Contracts
				hasProjects = projectContractDao.checkTargetProjectHasContracts(projectContractDto.getCopyToProjectId());
				if (hasProjects > 0) {
					if (projectContractDto.isCopyTargetOverwrite()) {
						// Delete and copying Contracts in Target Project
						projectContractDao.deleteTargetContracts(projectContractDto.getCopyToProjectId());
						projectContractDao.copyContracts(projectContractDto.getCopyToProjectId(), projectContractDto.getUpdateUser(), projectContractDto.getProjectId());
						projectContractDto.setCopyTargetHasContracts(false);
						projectContractDto.setCopyTargetOverwrite(true);
					} else {
						projectContractDto.setCopyTargetHasContracts(true);
						projectContractDto.setCopyTargetOverwrite(false);
						projectContractDto.setUpdateCount(-2);
					}
				} else {
					// copying Contracts to Target Project
					projectContractDao.copyContracts(projectContractDto.getCopyToProjectId(), projectContractDto.getUpdateUser(), projectContractDto.getProjectId());
				}
			} else {
				// Concurrency Control
				if (projectContractDto.getProjectContractId() != null && projectContractDto.getProjectContractId() > 0) {
					projectContract = getEntityById(ProjectContract.class, projectContractDto.getProjectContractId());
					checkConcurrencyControl(projectContract.getUpdateCount(), projectContractDto.getUpdateCount());
				}
				// Save/Update/Delete Project Contracts
				BeanUtils.copyProperties(projectContractDto, projectContract);
				if (projectContractDto.getProjectContractId() == null || projectContractDto.getProjectContractId() < 1) {
					projectContract.setProjectContractId(null);
					projectContract.setUpdateCount(0);
					// Checking Duplicates
					duplicateContracts = projectContractDao.checkDuplicateProjectContracts(projectContractDto.getProjectId(), projectContractDto.getContractId());
				} else {
					projectContract.setUpdateCount(projectContractDto.getUpdateCount() + 1);
				}
				if (duplicateContracts != null && duplicateContracts > 0) {
					projectContractDto.setUpdateCount(-1);
					projectContractDto.setMessage("This contract has already been added.");
				} else {
					projectContract.setUpdateDatetime(new Date());
					projectContract = projectContractDao.saveOrUpdateProjectContract(projectContract);
					BeanUtils.copyProperties(projectContract, projectContractDto);
				}
			}
			return projectContractDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setProjectContractDao(ProjectContractDao projectContractDao) {
		this.projectContractDao = projectContractDao;
	}

}
