package com.capspay.service.security;

import java.util.List;

import com.capspay.dto.security.RoleDto;
import com.capspay.dto.security.RoleSecurablesMappingDto;
import com.capspay.dto.security.SecurableDto;

public interface RoleService {
	
	List<RoleDto> getRolesList() throws Exception;
	
	RoleSecurablesMappingDto saveOrUpdateRoleSecurables(RoleSecurablesMappingDto roleSecurablesMappingDto) throws Exception;
	
	public List<SecurableDto> getSecurableList(Long securityRoleId) throws Exception;

}
