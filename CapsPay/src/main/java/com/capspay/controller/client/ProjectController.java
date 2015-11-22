package com.capspay.controller.client;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.combo.ProjectHeaderComboDto;
import com.capspay.service.projects.ProjectService;

/**
 * Projects - projects Controller
 * 
 * @author kshahu
 * 
 */
@RestController
public class ProjectController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(ProjectController.class);

	@Autowired
	private ProjectService projectService;
	
	
	@RequestMapping(value = "/projectController/getProjectHeaderComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<ProjectHeaderComboDto> getProjectHeaderComboList(final Long clientId, final Long projectId) throws Exception {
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
	List<ProjectHeaderComboDto> getRecentProjectHeaderComboListByClientId(Long clientId) throws Exception {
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
	List<Object[]> getCurrentProjectDetailByProjectId(final Long projectId) throws Exception {
		logger.info("projectController -> getCurrentProjectDetailByProjectId");
		List<Object[]> currentProjectDetailByProjectId = new ArrayList<Object[]>();
		try {
			currentProjectDetailByProjectId = this.projectService.getCurrentProjectDetailByProjectId(projectId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return currentProjectDetailByProjectId;
	}
	
	public void setProjectService(ProjectService projectService) {
		this.projectService = projectService;
	}

}
