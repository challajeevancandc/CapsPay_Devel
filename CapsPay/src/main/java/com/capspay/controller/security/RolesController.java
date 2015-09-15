package com.capspay.controller.security;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.security.RoleDto;
import com.capspay.service.security.RoleService;

@RestController
public class RolesController {
	
	private static final Logger logger = LoggerFactory.getLogger(RolesController.class);
	
	@Autowired
	private RoleService roleService;
	
	@RequestMapping(value = "/rolesController/getRolesList", method = RequestMethod.GET)
	@ResponseBody
	public List<RoleDto> getRolesList() {
		logger.info("RolesController -> getRolesList");
		List<RoleDto> roleDtoList = new ArrayList<RoleDto>();
		try {
			roleDtoList = roleService.getRolesList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return roleDtoList;
	}

}
