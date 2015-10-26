package com.capspay.dao.security;

import java.util.List;

import com.capspay.dto.security.RoleDto;
import com.capspay.dto.security.UserDto;
import com.capspay.model.security.User;
import com.capspay.model.security.UserRolesMapping;

/**
 * @author apuppala
 *
 */
public interface UserDao {
	
	List<UserDto> getUserList();
	
	List<RoleDto> getUserRoleList(Long securityUserId);
	
	User saveOrUpdateUser(User user);
	
	UserRolesMapping saveOrUpdateUserRolesMapping(UserRolesMapping userRolesMapping);
	
	Integer checkUniqueUser(String userId);

}
