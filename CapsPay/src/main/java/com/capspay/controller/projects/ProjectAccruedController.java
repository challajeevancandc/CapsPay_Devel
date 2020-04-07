package com.capspay.controller.projects;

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
import com.capspay.dto.projects.ProjectAccruedDto;
import com.capspay.service.projects.ProjectAccruedService;
import com.capspay.utils.ResponseList;

@RestController
public class ProjectAccruedController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(ProjectAccruedController.class);

	@Autowired
	ProjectAccruedService projectAccruedService;

	@RequestMapping(value = "/projectAccruedController/getProjectAccruedList", method = RequestMethod.GET)
	public @ResponseBody
	ResponseList<ProjectAccruedDto> getProjectProjectAccruedList(Integer projectId, String startOfWeekFrom, String startOfWeekTo, Integer fringeTypeId, String showPendingBatches, String filter, String sortColumn, String sortDirection, Integer startIndex, Integer pageSize) throws Exception {
		logger.info("ProjectAccruedController -> getProjectProjectAccruedList");
		List<ProjectAccruedDto> ProjectAccruedDtoList = new ArrayList<ProjectAccruedDto>();
		ProjectAccruedDtoList = projectAccruedService.getProjectProjectAccruedList(projectId, startOfWeekFrom, startOfWeekTo, fringeTypeId, showPendingBatches, filter, sortColumn, sortDirection, startIndex, pageSize);
		ProjectAccruedDto ProjectAccruedDto = new ProjectAccruedDto();
		ProjectAccruedDto = ProjectAccruedDtoList.get(ProjectAccruedDtoList.size() - 1);
		ProjectAccruedDtoList.remove(ProjectAccruedDtoList.size() - 1);
		ResponseList<ProjectAccruedDto> response = new ResponseList<ProjectAccruedDto>(ProjectAccruedDtoList, ProjectAccruedDto.getTotal(), ProjectAccruedDto, true);
		return response;
	}
 
	@RequestMapping(value = "/projectAccruedController/payoutBatch", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Integer payOutBatch(Integer batchId, Integer userId, Integer projectId, String fromDate, String toDate, Integer fringeTypeId) throws Exception {
		logger.info("ProjectAccruedController -> payOutBatch");
		return projectAccruedService.payOutBatch(batchId, userId, projectId, fromDate, toDate, fringeTypeId);
	}
	
	public void setProjectAccruedService(ProjectAccruedService projectAccruedService) {
		this.projectAccruedService = projectAccruedService;
	}


}
