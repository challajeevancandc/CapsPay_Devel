package com.capspay.controller.projects;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.CompletableFuture;

import com.capspay.Kafka.service.ActionType;
import com.capspay.Kafka.service.ProjectLocationEventProducer;
import com.capspay.dao.common.PayrollModificationsNotifierDao;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.combo.LocationComboDto;
import com.capspay.dto.combo.ProjectLocationComboDto;
import com.capspay.dto.projects.ProjectLocationDto;
import com.capspay.service.projects.ProjectLocationService;

@RestController
public class ProjectLocationController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(ProjectLocationController.class);

	@Autowired
	private ProjectLocationService projectLocationService;

	@Autowired
	PayrollModificationsNotifierDao payrollModificationsNotifierDao;

	@Autowired
	ProjectLocationEventProducer projectLocationEventProducer;

	@RequestMapping(value = "/projectLocationController/getProjectLocationList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ProjectLocationDto> getProjectLocationList(Integer projectId, Integer isExternalUser, boolean isCopyLocations, Integer updateUser) throws Exception {
		logger.info("ProjectLocationController -> getProjectLocationList");
		List<ProjectLocationDto> projectLocationDtoList = new ArrayList<ProjectLocationDto>();
		projectLocationDtoList = this.projectLocationService.getProjectLocationList(projectId, isExternalUser, isCopyLocations, updateUser);
		return projectLocationDtoList;
	}

	@RequestMapping(value = "/projectLocationController/saveOrUpdateProjectLocation", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ProjectLocationDto saveOrUpdateProjectLocation(@RequestBody ProjectLocationDto projectLocationDto) throws Exception {
		logger.info("ProjectLocationController -> saveOrUpdateProjectLocation");
		projectLocationDto = encodeClass(ProjectLocationDto.class, projectLocationDto);
		Boolean update = false;
		if (projectLocationDto.getProjectLocationId() != null && projectLocationDto.getProjectLocationId() > 0){
			update = true;
		}
		projectLocationDto = this.projectLocationService.saveOrUpdateProjectLocation(projectLocationDto);
		Integer projectLocationId = projectLocationDto.getProjectLocationId();
		if (projectLocationId != null && projectLocationId > 0) {
			Map<String, Object> input = new HashMap<String, Object>();
			input.put("Project_location_id", projectLocationId);
			String action = update ? projectLocationDto.getDeleted() == 1 ? "Delete" : "Update" : "Add";
			input.put("action", action);
			input.put("userId", projectLocationDto.getUpdateUser());
			CompletableFuture.runAsync(() -> {
				try {
					payrollModificationsNotifierDao.payrollModificationsNotifier(input);
				} catch (Exception e) {
					logger.error("Notifications exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				}
			});
			projectLocationEventProducer.sendEvent(projectLocationDto, ActionType.resolve(action));
		}
		return projectLocationDto;
	}
	
	@RequestMapping(value = "/projectLocationController/UpdateProjectLocation", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	void UpdateProjectLocation(String state) throws Exception {
		logger.info("ProjectLocationController -> UpdateProjectLocation");
		List<ProjectLocationDto> projectLocationList = new ArrayList<ProjectLocationDto>();
		projectLocationList = projectLocationService.getProjectLocationData(state);
		for (ProjectLocationDto projectLocationListDto : projectLocationList ) {
			projectLocationService.saveOrUpdateProjectLocationApi(projectLocationListDto);
		}
	}

	@RequestMapping(value = "/projectLocationController/getClientWorkLocationList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<LocationComboDto> getClientWorkLocationList(Integer clientId, Integer isExternalUser) throws Exception {
		logger.info("ProjectLocationController -> getClientWorkLocationList");
		List<LocationComboDto> locationComboDtoList = new ArrayList<LocationComboDto>();
		locationComboDtoList = this.projectLocationService.getClientWorkLocationList(clientId,null, isExternalUser);
		return locationComboDtoList;
	}
	
	@RequestMapping(value = "/projectLocationController/getProjectWorkLocationComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ProjectLocationDto> getProjectWorkLocationComboList(Integer projectId, Integer isExternalUser) throws Exception {
		logger.info("ProjectLocationController -> getProjectWorkLocationComboList");
		List<ProjectLocationDto> projectLocationComboDtoList = new ArrayList<ProjectLocationDto>();
		projectLocationComboDtoList = this.projectLocationService.getProjectWorkLocationComboList(projectId, isExternalUser);
		return projectLocationComboDtoList;
	}

	@RequestMapping(value = "/projectLocationController/getProjectLocationComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ProjectLocationComboDto> getProjectLocationComboList(Integer projectId, Integer isExternalUser) throws Exception {
		logger.info("ProjectLocationController -> getProjectLocationComboList");
		List<ProjectLocationComboDto> projectLocationComboList = new ArrayList<ProjectLocationComboDto>();
		projectLocationComboList = this.projectLocationService.getProjectLocationComboList(projectId,isExternalUser);
		return projectLocationComboList;
	}
	
	public void setProjectLocationService(ProjectLocationService projectLocationService) {
		this.projectLocationService = projectLocationService;
	}
	
}
