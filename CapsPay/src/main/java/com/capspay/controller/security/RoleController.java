package com.capspay.controller.security;

import java.util.List;
import java.util.concurrent.CompletableFuture;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dao.security.RedisDAO;
import com.capspay.dto.security.RoleDto;
import com.capspay.dto.security.SecurableDto;
import com.capspay.dto.security.SecurityRoleDto;
import com.capspay.service.security.RoleService;

@RestController
public class RoleController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(RoleController.class);
	
	@Autowired
	private RoleService roleService;
	
	@Autowired
	private RedisDAO redisDAO;
	
	/**
	 * To get Role List
	 * @return List of RoleDto
	 * @throws Exception
	 */
	@RequestMapping(value = "/roleController/getRolesList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<RoleDto> getRolesList() throws Exception {
		logger.info("RoleController -> getRolesList");
		return roleService.getRolesList();
	}
	
	/**
	 * To get Securable List
	 * @param securityRoleId
	 * @return List of SecurableDto
	 * @throws Exception
	 */
	@RequestMapping(value = "/roleController/getSecurableList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<SecurableDto> getSecurableList(Integer securityRoleId) throws Exception {
		logger.info("RoleController -> getSecurableList");
		return roleService.getSecurableList(securityRoleId);
	}
	
	/**
	 * @param RoleDto
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value = "/roleController/saveOrUpdateRoleSecurables", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	SecurityRoleDto saveOrUpdateRoleSecurables(@RequestBody SecurityRoleDto securityRoleDto) throws Exception {
		logger.info("RoleController -> saveOrUpdateRoleSecurables");
		securityRoleDto = encodeClass(SecurityRoleDto.class, securityRoleDto);
		SecurityRoleDto dto = this.roleService.saveOrUpdateRoleSecurables(securityRoleDto);
		CompletableFuture.runAsync(() -> {
			try {
				redisDAO.deleteAllKeys();
			} catch (Exception e) {
				System.out.println("Error occurred while delete all keys");
			}
			
		});
		
		return dto;
	}

	public void setRoleService(RoleService roleService) {
		this.roleService = roleService;
	}

}
