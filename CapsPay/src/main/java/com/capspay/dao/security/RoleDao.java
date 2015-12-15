package com.capspay.dao.security;

import java.util.List;

import com.capspay.dto.security.RoleDto;
import com.capspay.dto.security.SecurableDto;
import com.capspay.model.security.Role;
import com.capspay.model.security.RoleSecurablesMapping;

/**
 * @author apuppala
 *
 */
public interface RoleDao {

	List<RoleDto> getRolesList();

	Role saveOrUpdateRole(Role role);
	
	List<SecurableDto> getSecurableList(Integer securityRoleId);
	
	RoleSecurablesMapping saveOrUpdateRoleSecurables(RoleSecurablesMapping roleSecurablesMapping);
	
	void deleteSecurables(Integer securityRoleId);

}
