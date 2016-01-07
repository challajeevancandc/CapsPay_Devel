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
import com.capspay.dto.projects.ProjectEmployeeDto;
import com.capspay.dto.projects.ProjectEmployeeExpenseDto;
import com.capspay.dto.projects.ProjectEmployeeOccupationDto;
import com.capspay.service.projects.ProjectEmployeeService;
import com.capspay.utils.ResponseList;

@RestController
public class ProjectEmployeeController extends ErrorHandlingController {
    private static final Logger logger = LoggerFactory.getLogger(ProjectEmployeeController.class);

    @Autowired
    private ProjectEmployeeService projectEmployeeService;

    @RequestMapping(value = "/projectEmployeeController/getProjectEmployeeList", method = RequestMethod.GET)
    public @ResponseBody
    ResponseList<List<ProjectEmployeeDto>> getProjectEmployeeList(@RequestParam Integer projectId, @RequestParam Integer projectEmployeeId, @RequestParam Integer page, @RequestParam Integer startIndex, @RequestParam Integer pageSize, @RequestParam String sortColumn, @RequestParam String sortDirection, String filter) throws Exception {
		logger.info("projectEmployeeController -> getProjectEmployeeList");
		try {
		    List<ProjectEmployeeDto> projectEmployeeList = projectEmployeeService.getProjectEmployeeList(projectId, projectEmployeeId, page, startIndex, pageSize, sortColumn, sortDirection, filter);
		    Integer totalRecords = projectEmployeeService.getTotalProjectEmployee(projectId);
		    ResponseList<List<ProjectEmployeeDto>> response = new ResponseList<List<ProjectEmployeeDto>>(projectEmployeeList, totalRecords, true);
		    return response;
		} catch (Exception e) {
		    throw e;
		    // return new ResponseList<List<GLAccountDto>>(null, 0L, false);
		}
    }

	@RequestMapping(value = "/projectEmployeeController/getProjectEmployeeExpenseList", method = RequestMethod.GET)
	public @ResponseBody
	List<ProjectEmployeeExpenseDto> getProjectEmployeeExpenseList(Integer projectEmployeeId) throws Exception {
		logger.info("projectEmployeeController -> getProjectEmployeeExpenseList");
		try {
			List<ProjectEmployeeExpenseDto> projectEmployeeExpenseList = projectEmployeeService.getProjectEmployeeExpenseList(projectEmployeeId);
			return projectEmployeeExpenseList;
		} catch (Exception e) {
			throw e;
		}
	}

    @RequestMapping(value = "/projectEmployeeController/saveOrUpdateProjectEmployeeExpense", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    ProjectEmployeeExpenseDto saveOrUpdateProjectEmployeeExpense(@RequestBody ProjectEmployeeExpenseDto projectEmployeeExpenseDto) throws Exception {
		logger.info("ProjectEmployeeController -> saveOrUpdateProjectEmployeeExpense");
		return projectEmployeeService.saveOrUpdateProjectEmployeeExpense(projectEmployeeExpenseDto);
    }

    @RequestMapping(value = "/projectEmployeeController/getProjectEmployeeOccupationList", method = RequestMethod.GET)
	public @ResponseBody
	List<ProjectEmployeeOccupationDto> getProjectEmployeeOccupationList(Integer projectEmployeeId) throws Exception {
		logger.info("projectEmployeeController -> getProjectEmployeeOccupationList");
		try {
			List<ProjectEmployeeOccupationDto> projectEmployeeOccupationList = projectEmployeeService.getProjectEmployeeOccupationList(projectEmployeeId);
			return projectEmployeeOccupationList;
		} catch (Exception e) {
			throw e;
		}
	}
    
    @RequestMapping(value = "/projectEmployeeController/saveOrUpdateProjectEmployee", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    ProjectEmployeeDto saveOrUpdateProjectEmployee(@RequestBody ProjectEmployeeDto projectEmployeeDto) throws Exception {
		logger.info("ProjectEmployeeController -> saveOrUpdateProjectEmployee");
		try {
			projectEmployeeDto = projectEmployeeService.saveOrUpdateProjectEmployee(projectEmployeeDto);	
		} catch (Exception e) {
			e.printStackTrace();
		}
		return projectEmployeeDto;
    }
    
    public void setProjectEmployeeService(ProjectEmployeeService projectEmployeeService) {
    	this.projectEmployeeService = projectEmployeeService;
    }

}
