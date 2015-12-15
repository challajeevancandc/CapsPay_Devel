package com.capspay.controller.client;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.client.ProjectDto;
import com.capspay.dto.combo.ProjectHeaderComboDto;
import com.capspay.service.client.ProjectService;

/**
 * Projects - projects Controller
 * 
 * @author svangara
 * 
 */

@RestController
public class ProjectController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(ProjectController.class);

	@Autowired
	private ProjectService projectService;
	
	
	@RequestMapping(value = "/projectController/getProjectHeaderComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<ProjectHeaderComboDto> getProjectHeaderComboList(final Integer clientId, final Integer projectId) throws Exception {
		logger.info("ProjectController -> getProjectHeaderComboList");
		List<ProjectHeaderComboDto> projectHeaderComboDtoList = new ArrayList<ProjectHeaderComboDto>();
		try {
			projectHeaderComboDtoList = this.projectService.getProjectHeaderComboList(clientId, projectId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return projectHeaderComboDtoList;
	}
	
	@RequestMapping(value = "/projectController/getRecentProjectHeaderComboListByClientId", method = RequestMethod.GET)
	public @ResponseBody
	List<ProjectHeaderComboDto> getRecentProjectHeaderComboListByClientId(Integer clientId) throws Exception {
		logger.info("ProjectController -> getRecentProjectHeaderComboListByClientId");
		List<ProjectHeaderComboDto> projectHeaderComboDtoList = new ArrayList<ProjectHeaderComboDto>();
		try {
			projectHeaderComboDtoList = this.projectService.getRecentProjectHeaderComboListByClientId(clientId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return projectHeaderComboDtoList;
	}

	@RequestMapping(value = "/projectController/getCurrentProjectDetailByProjectId", method = RequestMethod.GET)
	public @ResponseBody
	List<ProjectHeaderComboDto> getCurrentProjectDetailByProjectId(final Integer projectId) throws Exception {
		logger.info("projectController -> getCurrentProjectDetailByProjectId");
		List<ProjectHeaderComboDto> currentProjectDetailByProjectId = new ArrayList<ProjectHeaderComboDto>();
		try {
			currentProjectDetailByProjectId = this.projectService.getCurrentProjectDetailByProjectId(projectId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return currentProjectDetailByProjectId;
	}
	
	@RequestMapping(value = "/projectController/getProjectList", method = RequestMethod.GET)
	public @ResponseBody
	List<ProjectDto> getProjectList(@RequestParam Integer clientId) throws Exception {
		logger.info("projectController -> getProjectList");
		List<ProjectDto> projectDtoList = new ArrayList<ProjectDto>();
		try {
			projectDtoList = this.projectService.getProjectList(clientId);
			return projectDtoList;
		} catch (Exception e) {
			throw e;
		}
	}
	
	/**
	 * For adding/Updating/Deleting Client Fees
	 */
	@RequestMapping(value = "/projectController/saveOrUpdateProject", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ProjectDto saveOrUpdateProject(@RequestBody ProjectDto projectDto) throws Exception {
		logger.info("projectController -> saveOrUpdateProject");
		try {
			projectDto = projectService.saveOrUpdateProject(projectDto);
			if (projectDto.getUpdateCount() == -1) {
				projectDto.setMessage("Cannot create project - project name has been used on another row.");
			} else if (projectDto.getUpdateCount() == -2) {
				projectDto.setMessage("Job number cannot be duplicated.");
			} else if (projectDto.getUpdateCount() == -3) {
				projectDto.setMessage("Cannot delete project - it is in use in batch ");
			} else if (projectDto.getUpdateCount() == -4) {
				projectDto.setMessage("Cannot save project - project name has been used on another row.  Change it and try again.");
			}
			return projectDto;
		} catch (Exception e) {
			throw e;
		}
	}
	public void setProjectService(ProjectService projectService) {
		this.projectService = projectService;
	}

}
