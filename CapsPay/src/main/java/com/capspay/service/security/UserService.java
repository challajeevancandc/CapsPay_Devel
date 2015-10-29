package com.capspay.service.security;

import java.util.List;

import com.capspay.dto.security.SecurityUserDto;
import com.capspay.dto.security.UserDto;
import com.capspay.dto.security.UserRoleMappingDto;

public interface UserService {
	
	 List<UserDto> getUserList(Integer isShowClientUser) throws Exception;
	 
	 List<UserRoleMappingDto> getUserRoleList(Long securityUserId) throws Exception;

	 SecurityUserDto saveOrUpdateUserRoles(SecurityUserDto securityUserDto) throws Exception;

}
