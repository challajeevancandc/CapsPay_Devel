package com.capspay.service.security;

import java.util.List;

import com.capspay.dto.security.RoleDto;
import com.capspay.dto.security.SecurableDto;
import com.capspay.dto.security.SecurityRoleDto;

public interface RoleService {
	
	List<RoleDto> getRolesList() throws Exception;
	
	SecurityRoleDto saveOrUpdateRoleSecurables(SecurityRoleDto securityRoleDto) throws Exception;
	
	public List<SecurableDto> getSecurableList(Long securityRoleId) throws Exception;

}
