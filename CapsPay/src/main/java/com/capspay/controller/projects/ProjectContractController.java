package com.capspay.controller.projects;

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
import com.capspay.dto.projects.ProjectContractDto;
import com.capspay.service.projects.ProjectContractService;

@RestController
public class ProjectContractController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(ProjectContractController.class);
	
	@Autowired
	private ProjectContractService projectContractService;
	
	@RequestMapping(value = "/projectContractController/getProjectContractList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ProjectContractDto> getProjectContractList(@RequestParam Integer projectId) throws Exception {
		logger.info("ProjectContractController -> getProjectContractList");
		return projectContractService.getProjectContractList(projectId);
	}
	
	@RequestMapping(value = "/projectContractController/saveOrUpdateProjectContract", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ProjectContractDto saveOrUpdateProjectContract(@RequestBody ProjectContractDto projectContractDto) throws Exception {
		logger.info("ProjectContractController -> saveOrUpdateProjectContract");
		projectContractDto = encodeClass(ProjectContractDto.class, projectContractDto);
		return projectContractService.saveOrUpdateProjectContract(projectContractDto);
		
	}

	public void setProjectContractService(ProjectContractService projectContractService) {
		this.projectContractService = projectContractService;
	}

}
