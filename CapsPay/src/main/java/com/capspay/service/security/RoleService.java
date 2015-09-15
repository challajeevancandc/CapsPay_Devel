package com.capspay.service.security;

import java.util.List;

import com.capspay.dto.security.RoleDto;

public interface RoleService {
	
	List<RoleDto> getRolesList();
	
	RoleDto saveOrUpdateRole(RoleDto roleDto);

}
