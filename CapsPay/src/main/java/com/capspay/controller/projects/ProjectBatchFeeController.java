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
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.projects.ProjectBatchFeeDto;
import com.capspay.service.projects.ProjectBatchFeeService;

@RestController
public class ProjectBatchFeeController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(ProjectBatchFeeController.class);

	@Autowired
	private ProjectBatchFeeService projectBatchFeeService;

	@RequestMapping(value = "/projectBatchFeeController/getProjectBatchFeeList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ProjectBatchFeeDto> getProjectBatchFeeList(@RequestParam final Integer projectId) throws Exception {
		logger.info("ProjectBatchFeeController -> getProjectBatchFeeList");
		return this.projectBatchFeeService.getProjectBatchFeeList(projectId);
	}

	@RequestMapping(value = "/projectBatchFeeController/saveOrUpdateProjectBatchFee", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ProjectBatchFeeDto saveOrUpdateProjectBatchFee(@RequestBody ProjectBatchFeeDto projectBatchFeeDto) throws Exception {
		logger.info("ProjectBatchFeeController -> saveOrUpdateProjectBatchFee");
		projectBatchFeeDto = encodeClass(ProjectBatchFeeDto.class, projectBatchFeeDto);
		return this.projectBatchFeeService.saveOrUpdateProjectBatchFee(projectBatchFeeDto);

	}

	public void setProjectBatchFeeService(ProjectBatchFeeService projectBatchFeeService) {
		this.projectBatchFeeService = projectBatchFeeService;
	}
	
	@RequestMapping(value = "/projectBatchFeeController/getclientDetails", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody
	ProjectBatchFeeDto getProjBatchDetails(final Integer feeTypeId, String effectiveDate) throws Exception {
		logger.info("ProjectBatchFeeController -> getProjBatchDetails");
		try {
			effectiveDate = escapeHtml(effectiveDate);
			return projectBatchFeeService.getProjBatchDetails(feeTypeId, effectiveDate);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	} 
	
	@RequestMapping(value = "/projectBatchFeeController/getProjectBatchEffectiveDateList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<RulesEffectiveDateComboDto> getProjectBatchEffectiveDateList(Integer feeTypeId) throws Exception {
		logger.info("ProjectBatchFeeController -> getProjectBatchEffectiveDateList");
		try {
			return projectBatchFeeService.getProjectBatchEffectiveDateList(feeTypeId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
			}
	}

}
