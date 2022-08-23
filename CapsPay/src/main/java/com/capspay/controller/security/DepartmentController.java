package com.capspay.controller.security;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.combo.SupervisorComboDto;
import com.capspay.dto.combo.TitleComboDto;
import com.capspay.dto.combo.UserNameComboDto;
import com.capspay.dto.security.DepartmentDto;
import com.capspay.service.security.DepartmentService;

@RestController
public class DepartmentController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(DepartmentController.class);
	
	@Autowired
	private DepartmentService departmentService;
	
	@RequestMapping(value = "/departmentController/getDepartmentList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<DepartmentDto> getDepartmentList() throws Exception {
		logger.info("DepartmentController -> getDepartmentList");
		return departmentService.getDepartmentList();
	}
	
	@RequestMapping(value = "/departmentController/saveOrUpdateDepartment", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	DepartmentDto saveOrUpdateDepartment(@RequestBody DepartmentDto departmentDto) throws Exception {
		logger.info("DepartmentController -> saveOrUpdateDepartment");
		departmentDto = encodeClass(DepartmentDto.class, departmentDto);
		return this.departmentService.saveOrUpdateDepartment(departmentDto);
	}
	
	@RequestMapping(value = "/departmentController/getUserNameList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<UserNameComboDto> getUserNameList() throws Exception {
		logger.info("DepartmentController -> getUserNameList");
		return departmentService.getUserNameList();
	}
	
	@RequestMapping(value = "/departmentController/getSupervisorList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<SupervisorComboDto> getSupervisorList(Integer securityUserId) throws Exception {
		logger.info("DepartmentController -> getSupervisorList");
		return departmentService.getSupervisorList(securityUserId);
	}
	
	@RequestMapping(value = "/departmentController/getTitleList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<TitleComboDto> getTitleList() throws Exception {
		logger.info("DepartmentController -> getTitleList");
		return departmentService.getTitleList();
	}

	public void setDepartmentService(DepartmentService departmentService) {
		this.departmentService = departmentService;
	}

}