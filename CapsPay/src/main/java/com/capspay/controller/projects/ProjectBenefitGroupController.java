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
import com.capspay.dto.combo.XMLContractTypeComboDto;
import com.capspay.dto.projects.ProjectBenefitGroupDto;
import com.capspay.service.projects.ProjectBenefitGroupService;

@RestController
public class ProjectBenefitGroupController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(ProjectBenefitGroupController.class);

	@Autowired
	private ProjectBenefitGroupService projectBenefitGroupService;
	
	@RequestMapping(value = "/projectBenefitGroupController/getProjectBenefitGroupList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ProjectBenefitGroupDto> getProjectBenefitGroupList(@RequestParam Integer projectId) throws Exception {
		logger.info("ProjectBenefitGroupController -> getProjectBenefitGroupList");
		return this.projectBenefitGroupService.getProjectBenefitGroupList(projectId);
	}
	
	@RequestMapping(value = "/projectBenefitGroupController/saveOrUpdateProjectBenefitGroup", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ProjectBenefitGroupDto saveOrUpdateProjectBenefitGroup(@RequestBody ProjectBenefitGroupDto projectBenefitGroupDto) throws Exception {
		logger.info("ProjectBenefitGroupController -> saveOrUpdateProjectBenefitGroup");
		projectBenefitGroupDto = encodeClass(ProjectBenefitGroupDto.class, projectBenefitGroupDto);
		return projectBenefitGroupService.saveOrUpdateProjectBenefitGroup(projectBenefitGroupDto);
	}
	
	@RequestMapping(value = "/projectBenefitGroupController/getXMLContractTypeList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<XMLContractTypeComboDto> getXMLContractTypeList(@RequestParam(value="projectId", defaultValue = "", required=false) Integer projectId) throws Exception {
		logger.info("ProjectBenefitGroupController -> getXMLContractTypeList");
		return this.projectBenefitGroupService.getXMLContractTypeList(projectId);
	}
	
	@RequestMapping(value = "/projectBenefitGroupController/getXMLContractTypeSAGANDAFTRAList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<XMLContractTypeComboDto> getXMLContractTypeSAGANDAFTRAList(@RequestParam(value="projectId", defaultValue = "", required=false) Integer projectId) throws Exception {
		logger.info("ProjectBenefitGroupController -> getXMLContractTypeList");
		return this.projectBenefitGroupService.getXMLContractTypeListFORSAGAFTRA(projectId);
	}
	
}