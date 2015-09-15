package com.capspay.dao.security;

import java.util.List;

import com.capspay.model.security.Role;

public interface RoleDao {

	List<Role> getRolesList();

	Role saveOrUpdateRole(Role role);

}
