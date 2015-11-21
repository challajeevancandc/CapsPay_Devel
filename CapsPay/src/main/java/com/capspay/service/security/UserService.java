package com.capspay.service.security;

import java.util.List;

import com.capspay.dto.security.SecurityUserDto;
import com.capspay.dto.security.UserDto;
import com.capspay.dto.security.RoleMappingDto;

public interface UserService {
	
	 List<UserDto> getUserList(Integer isShowClientUser) throws Exception;
	 
	 List<RoleMappingDto> getUserRoleList(Long securityUserId) throws Exception;

	 SecurityUserDto saveOrUpdateUserRoles(SecurityUserDto securityUserDto) throws Exception;

	void sendResetPassword(String toAddresses, String ccAddresses,
			String userId, String oneTimePassword);

}
