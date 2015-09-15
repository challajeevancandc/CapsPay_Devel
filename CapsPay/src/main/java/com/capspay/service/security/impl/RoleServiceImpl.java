package com.capspay.service.security.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.security.RoleDao;
import com.capspay.dto.security.RoleDto;
import com.capspay.model.security.Role;
import com.capspay.service.security.RoleService;

@Service(value = "roleService")
@Transactional
public class RoleServiceImpl implements RoleService {
	
	private static final Logger logger = LoggerFactory.getLogger(RoleServiceImpl.class);
	
	@Autowired
	RoleDao roleDao;
	
	@Override
	public List<RoleDto> getRolesList() {
		List<Role> roleList = roleDao.getRolesList();
		logger.info("RoleServiceImpl -> getRolesList");
		List<RoleDto> result = new ArrayList<RoleDto>();
		for (Role role : roleList) {
			RoleDto roleDto = new RoleDto();
			BeanUtils.copyProperties(role, roleDto);
			result.add(roleDto);
		}
		return result;
	}

	@Override
	public RoleDto saveOrUpdateRole(RoleDto roleDto) {
		// TODO Auto-generated method stub
		return null;
	}

	
	

}
