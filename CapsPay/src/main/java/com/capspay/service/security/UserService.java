package com.capspay.service.security;

import java.util.List;

import com.capspay.dto.security.SecurityUserDto;
import com.capspay.dto.security.UserDto;
import com.capspay.dto.security.RoleMappingDto;

public interface UserService {

	List<UserDto> getUserList(Integer isShowClientUser, Integer startIndex, Integer pageSize, String sortColumn, String sortOrder, String filter) throws Exception;

	List<RoleMappingDto> getUserRoleList(Integer securityUserId) throws Exception;

	SecurityUserDto saveOrUpdateUserRoles(SecurityUserDto securityUserDto) throws Exception;

	void sendResetPassword(String toAddresses, String ccAddresses, String userId, String oneTimePassword, Integer clientId, Integer isOktaExternal);

	void deleteProjectUser(Integer projectId);

	boolean getUserSecurityAccess(Integer securityUserId);
	
	void sendMailForForgotPassword(UserDto userDto, String email, String url, String userId) throws Exception;
	
	UserDto getUserByUserName(String userId);
}
