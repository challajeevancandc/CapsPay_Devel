package com.capspay.controller.projects;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.CompletableFuture;

import com.capspay.dao.common.PayrollModificationsNotifierDao;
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
import com.capspay.dto.combo.ExpenseOccupationComboDto;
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

	@Autowired
	PayrollModificationsNotifierDao payrollModificationsNotifierDao;

    @RequestMapping(value = "/projectEmployeeController/getProjectEmployeeList", method = RequestMethod.GET,headers = "Accept=application/json")
    public @ResponseBody
    ResponseList<List<ProjectEmployeeDto>> getProjectEmployeeList(@RequestParam Integer projectId, @RequestParam Integer page, @RequestParam Integer startIndex, @RequestParam Integer pageSize, @RequestParam String sortColumn, @RequestParam String sortDirection, String filter, Integer isShowAllEmployees) throws Exception {
		logger.info("projectEmployeeController -> getProjectEmployeeList");
		sortDirection = escapeHtml(sortDirection);
		sortColumn = escapeHtml(sortColumn);
		filter = escapeHtml(filter);
		filter = unescapeHtml(filter);
		Integer totalRecords = 0;
		try {
			List<ProjectEmployeeDto> projectEmployeeList = new ArrayList<ProjectEmployeeDto>();
			ProjectEmployeeDto projectEmployeeDto = new ProjectEmployeeDto();
			projectEmployeeList = projectEmployeeService.getProjectEmployeeList(projectId, page, startIndex, pageSize, sortColumn, sortDirection, filter, isShowAllEmployees);
			projectEmployeeDto = projectEmployeeList.get(projectEmployeeList.size() - 1);
			projectEmployeeList.remove(projectEmployeeList.size() - 1);
			totalRecords = projectEmployeeDto.getTotalCount();
			ResponseList<List<ProjectEmployeeDto>> responseProjectEmployeeList = new ResponseList<List<ProjectEmployeeDto>>(projectEmployeeList, totalRecords, true);
			return responseProjectEmployeeList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			return new ResponseList<List<ProjectEmployeeDto>>(null, 0, false);
		}
    }

    @RequestMapping(value = "/projectEmployeeController/getProjectEmployeeSearchByLookUp", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody
	List<ProjectEmployeeDto> getProjectEmployeeSearchByLookUp(Integer projectId, Integer clientEmployeeId) throws Exception {
		logger.info("projectEmployeeController -> getProjectEmployeeSearchByLookUp");
		try {
			List<ProjectEmployeeDto> projectEmployeeSearchByLookUp = projectEmployeeService.getProjectEmployeeSearchByLookUp(projectId, clientEmployeeId);
			return projectEmployeeSearchByLookUp;
		} catch (Exception e) {
			throw e;
		}
	}
    
	@RequestMapping(value = "/projectEmployeeController/getProjectEmployeeExpenseList", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody
	List<ProjectEmployeeExpenseDto> getProjectEmployeeExpenseList(Integer projectEmployeeId, Integer contractUnionScheduleOccupationId) throws Exception {
		logger.info("projectEmployeeController -> getProjectEmployeeExpenseList");
		try {
			List<ProjectEmployeeExpenseDto> projectEmployeeExpenseList = projectEmployeeService.getProjectEmployeeExpenseList(projectEmployeeId, contractUnionScheduleOccupationId);
			return projectEmployeeExpenseList;
		} catch (Exception e) {
			throw e;
		}
	}

    @RequestMapping(value = "/projectEmployeeController/saveOrUpdateProjectEmployeeExpense", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    ProjectEmployeeExpenseDto saveOrUpdateProjectEmployeeExpense(@RequestBody ProjectEmployeeExpenseDto projectEmployeeExpenseDto) throws Exception {
		logger.info("ProjectEmployeeController -> saveOrUpdateProjectEmployeeExpense");
		projectEmployeeExpenseDto = encodeClass(ProjectEmployeeExpenseDto.class, projectEmployeeExpenseDto);
		return projectEmployeeService.saveOrUpdateProjectEmployeeExpense(projectEmployeeExpenseDto);
    }

    @RequestMapping(value = "/projectEmployeeController/getProjectEmployeeOccupationList", method = RequestMethod.GET, headers = "Accept=application/json")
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
    List<ProjectEmployeeDto> saveOrUpdateProjectEmployee(@RequestBody List<ProjectEmployeeDto> projectEmployeeDtoList) throws Exception {
		logger.info("ProjectEmployeeController -> saveOrUpdateProjectEmployee");
		List<ProjectEmployeeDto> projList = new ArrayList<>();
		try {
			if (projectEmployeeDtoList != null && projectEmployeeDtoList.size() > 1) {
				for (ProjectEmployeeDto projectEmployeeDto : projectEmployeeDtoList) {
					projectEmployeeService.createOrUpdateTimeCardFromProjEmployee(projectEmployeeDto);
					projList.add(projectEmployeeDto);
				}

			} else if (projectEmployeeDtoList!=null && projectEmployeeDtoList.size() == 1) {

				ProjectEmployeeDto projectEmployeeDto = projectEmployeeDtoList.get(0);
				projectEmployeeDto = encodeClass(ProjectEmployeeDto.class, projectEmployeeDto);
				String action = "Add";
				if (projectEmployeeDto.getProjectEmployeeId() != null && projectEmployeeDto.getProjectEmployeeId() > 0) {
					action = projectEmployeeDto.getDeleted() ==1 ?  "Delete" : "Update";
				}
				projectEmployeeDto = projectEmployeeService.saveOrUpdateProjectEmployee(projectEmployeeDtoList.get(0), 0);
				if ((projectEmployeeDto.getUpdateCount() > 0 || "Add".equals(action)) && projectEmployeeDto.getProjectEmployeeId() != null) {
					Map<String, Object> input = new HashMap<String, Object>();
					input.put("proj_employee_id", projectEmployeeDto.getProjectEmployeeId().longValue());
					input.put("userId", projectEmployeeDto.getUpdateUser());
					input.put("action", action);
					CompletableFuture.runAsync(() -> {
						try {
							payrollModificationsNotifierDao.payrollModificationsNotifier(input);
						} catch (Exception e) {
							logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
						}
					});
				}
				projList.add(projectEmployeeDto);
				return projList;
			}
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return projList;
    }
    
    @RequestMapping(value = "/projectEmployeeController/getExpenseOccupationComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ExpenseOccupationComboDto> getExpenseOccupationComboList(Integer projectEmployeeId) throws Exception {
		logger.info("projectEmployeeController -> getExpenseOccupationComboList");
		try {
			List<ExpenseOccupationComboDto> expenseOccupationComboDto = projectEmployeeService.getExpenseOccupationComboList(projectEmployeeId);
			return expenseOccupationComboDto;
		} catch (Exception e) {
			throw e;
		}
	}
    
    public void setProjectEmployeeService(ProjectEmployeeService projectEmployeeService) {
    	this.projectEmployeeService = projectEmployeeService;
    }
}
