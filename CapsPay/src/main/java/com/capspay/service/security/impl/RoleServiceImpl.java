package com.capspay.service.security.impl;

import java.util.Date;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.security.RoleDao;
import com.capspay.dto.security.RoleDto;
import com.capspay.dto.security.RoleSecurablesMappingDto;
import com.capspay.dto.security.SecurableDto;
import com.capspay.model.security.Role;
import com.capspay.model.security.RoleSecurablesMapping;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.security.RoleService;

/**
 * @author apuppala
 *
 */
@Service(value = "roleService")
@Transactional
public class RoleServiceImpl extends ConcurrencyControllServiceUtility implements RoleService {
	
	private static final Logger logger = LoggerFactory.getLogger(RoleServiceImpl.class);
	
	@Autowired
	RoleDao roleDao;
	
	
	/**
	 * To get Role List
	 * @return List of RoleDto
	 * @throws Exception
	 */
	@Override
	public List<RoleDto> getRolesList() throws Exception {
		logger.info("RoleServiceImpl -> getRolesList");
		try {
			return roleDao.getRolesList();
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public RoleSecurablesMappingDto saveOrUpdateRoleSecurables(RoleSecurablesMappingDto roleSecurablesMappingDto) throws Exception {
		
		logger.info("RoleServiceImpl -> saveOrUpdateRoleSecurables");
		
		try {
			RoleSecurablesMapping roleSecurablesMapping = new RoleSecurablesMapping();
			Role role = new Role();
			
			if(roleSecurablesMappingDto.getRoleDtoList().getSecurityRoleId() != null && roleSecurablesMappingDto.getRoleDtoList().getSecurityRoleId() > 0) {
				role = getEntityById(Role.class, roleSecurablesMappingDto.getRoleDtoList().getSecurityRoleId());
				checkConcurrencyControl(role.getUpdateCount(), roleSecurablesMappingDto.getRoleDtoList().getUpdateCount());
			}
			
			BeanUtils.copyProperties(roleSecurablesMappingDto.getRoleDtoList(), role);
			
			if(role.getSecurityRoleId() == null || role.getSecurityRoleId() <= 0) {
				role.setSecurityRoleId(null);
				role.setUpdateCount(0);
			} else {
				role.setUpdateCount(roleSecurablesMappingDto.getRoleDtoList().getUpdateCount() + 1);
			}
			role.setUpdateDatetime(new Date());
			role = roleDao.saveOrUpdateRole(role);
			
			BeanUtils.copyProperties(roleSecurablesMappingDto, roleSecurablesMapping);
			
			if (roleSecurablesMappingDto.getSecurableDtoList() != null && roleSecurablesMappingDto.getRoleDtoList() != null) {
				
				if (roleSecurablesMapping.getSecurableRoleId() == null || roleSecurablesMapping.getSecurableRoleId() <= 0) {
					roleSecurablesMapping.setSecurableRoleId(null);
				}
				
				roleSecurablesMapping.setSecurableId(roleSecurablesMappingDto.getSecurableDtoList().getSecurableId());
				roleSecurablesMapping.setSecurableRoleId(role.getSecurityRoleId());
				roleSecurablesMapping.setUpdateCount(role.getUpdateCount() + 1);
				roleSecurablesMapping.setDeleted(role.getDeleted());
				roleSecurablesMapping.setUpdateDatetime(role.getUpdateDatetime());
				roleSecurablesMapping.setUpdateUser(role.getUpdateUser());
				roleSecurablesMapping = roleDao.saveOrUpdateRoleSecurables(roleSecurablesMapping);	
				BeanUtils.copyProperties(roleSecurablesMapping, roleSecurablesMappingDto);
			}
			
			return roleSecurablesMappingDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		} 
	}

	
	/**
	 * To get Securable List
	 * @param securityRoleId
	 * @return List of SecurableDto
	 * @throws Exception
	 */
	@Override
	public List<SecurableDto> getSecurableList(Long securityRoleId) throws Exception {
		logger.info("RoleServiceImpl -> getSecurableList");
		try {
			if (securityRoleId == null || securityRoleId <= 0) {
				securityRoleId = 0L;
			}
			return roleDao.getSecurableList(securityRoleId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	
	

}
