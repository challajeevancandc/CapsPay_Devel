package com.capspay.service.security;

import java.util.List;

import com.capspay.dto.security.RoleDto;
import com.capspay.dto.security.UserDto;
import com.capspay.dto.security.UserRolesMappingDto;

public interface UserService {
	
	 List<UserDto> getUserList() throws Exception;
	 
	 List<RoleDto> getUserRoleList(Long securityUserId) throws Exception;

	UserRolesMappingDto saveOrUpdateUserRoles(UserRolesMappingDto userRolesMappingDto) throws Exception;

}
