package com.capspay.service.projects.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.projects.ProjectBenefitGroupDao;
import com.capspay.dto.combo.XMLContractTypeComboDto;
import com.capspay.dto.projects.ProjectBenefitGroupDto;
import com.capspay.model.projects.ProjectBenefitGroup;
import com.capspay.model.setup.ContractUnionBenefit;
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
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<ProjectBenefitGroupDto> getProjectBenefitGroupListOnlySAGAFRA(Integer projectId) throws Exception {
		logger.info("ProjectBenefitGroupServiceImpl -> getProjectBenefitGroupListOnlySAGAFRA");
		try {
			return this.projectBenefitGroupDao.getProjectBenefitGroupListOnlySAGAFRA(projectId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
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
				projectBenefitGroup.setCreateDatetime(new Date());
			} else {
				projectBenefitGroup.setUpdateCount(projectBenefitGroupDto.getUpdateCount() + 1);
			}
			projectBenefitGroup.setUpdateDatetime(new Date());
			if (projectBenefitGroup.getBenefitGroupId() == null || projectBenefitGroup.getBenefitGroupId() == 0) {
				projectBenefitGroup.setBenefitGroupId(null);
			}
			if (projectBenefitGroup.getBenefitProjectId() == null || projectBenefitGroup.getBenefitProjectId() == 0) {
				projectBenefitGroup.setBenefitProjectId(null);
			}
			if (projectBenefitGroup.getBenefitSubProjectId() == null || projectBenefitGroup.getBenefitSubProjectId() == 0) {
				projectBenefitGroup.setBenefitSubProjectId(null);
			}
			if (projectBenefitGroup.getXmlContractTypeId() == null || projectBenefitGroup.getXmlContractTypeId() == 0) {
				projectBenefitGroup.setXmlContractTypeId(null);
			}
			projectBenefitGroup = this.projectBenefitGroupDao.saveOrUpdateProjectBenefitGroup(projectBenefitGroup);
			BeanUtils.copyProperties(projectBenefitGroup, projectBenefitGroupDto);
			return projectBenefitGroupDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	@Override
	public List<XMLContractTypeComboDto> getXMLContractTypeList(Integer projectId) throws Exception {
		logger.info("ProjectBenefitGroupServiceImpl -> getXMLContractTypeList");
		try {
			return this.projectBenefitGroupDao.getXMLContractTypeList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	@Override
	public List<XMLContractTypeComboDto> getXMLContractTypeListFORSAGAFTRA(Integer projectId) throws Exception {
		logger.info("ProjectBenefitGroupServiceImpl -> getXMLContractTypeListFORSAGAFTRA");
		try {
			ContractUnionBenefit contractUnionBenefitDto = null;
			List<XMLContractTypeComboDto> xmlContractTypeComboDtos = new ArrayList<XMLContractTypeComboDto>();
			int count = 0;
			List<XMLContractTypeComboDto> allxmlContractTypeComboDtos  = this.projectBenefitGroupDao.getXMLContractTypeList();

			contractUnionBenefitDto = projectBenefitGroupDao.getContractBenefitGroupInfoByProj(projectId);
			

			List<ProjectBenefitGroupDto> projectBenefitGroupDtos = getProjectBenefitGroupListOnlySAGAFRA(projectId);
			if(contractUnionBenefitDto != null && projectBenefitGroupDtos.isEmpty()) {
				for (XMLContractTypeComboDto xmlContractTypeComboDto : allxmlContractTypeComboDtos) {
					if(contractUnionBenefitDto.getXmlContractTypeId() == xmlContractTypeComboDto.getXmlContractTypeId()) {
						xmlContractTypeComboDtos.add(xmlContractTypeComboDto);
						break;
					}
					count = count + 1;
				}
				return xmlContractTypeComboDtos;
			} else {
				xmlContractTypeComboDtos.add(this.prepareXmlContractTypeDTO(0, ""));
				xmlContractTypeComboDtos.addAll(allxmlContractTypeComboDtos);
				return xmlContractTypeComboDtos;
			}
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	private XMLContractTypeComboDto prepareXmlContractTypeDTO(Integer xmlContractID, String name) {
		XMLContractTypeComboDto dto = new XMLContractTypeComboDto();
		dto.setXmlContractTypeId(0);
		return dto;
	}
}