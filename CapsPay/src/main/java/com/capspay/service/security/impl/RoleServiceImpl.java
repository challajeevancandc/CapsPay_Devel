package com.capspay.service.security.impl;

import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.security.RoleDao;
import com.capspay.dto.security.RoleDto;
import com.capspay.dto.security.RoleSecurablesMappingDto;
import com.capspay.dto.security.SecurableDto;
import com.capspay.dto.security.SecurityRoleDto;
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
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public SecurityRoleDto saveOrUpdateRoleSecurables(SecurityRoleDto securityRoleDto) throws Exception {
		logger.info("RoleServiceImpl -> saveOrUpdateRoleSecurables");
		try {
			Role role = new Role();
			if (securityRoleDto.getSecurityRoleId() != null && securityRoleDto.getSecurityRoleId() > 0) {
				role = getEntityById(Role.class, securityRoleDto.getSecurityRoleId());
				checkConcurrencyControl(role.getUpdateCount(), securityRoleDto.getUpdateCount());
			}
			BeanUtils.copyProperties(securityRoleDto, role);
			if (role.getSecurityRoleId() == null || role.getSecurityRoleId() <= 0) {
				role.setSecurityRoleId(null);
				role.setUpdateCount(0);
			} else {
				role.setUpdateCount(securityRoleDto.getUpdateCount() + 1);
			}
			role.setUpdateDatetime(new Date());
			role = roleDao.saveOrUpdateRole(role);
			if (role.getDeleted() == 1) {
				roleDao.deleteSecurables(role.getSecurityRoleId());
			} else if (securityRoleDto.getRoleSecurablesMappingDtoList() != null && !securityRoleDto.getRoleSecurablesMappingDtoList().isEmpty()) {
				for (RoleSecurablesMappingDto roleSecurablesMappingDto : securityRoleDto.getRoleSecurablesMappingDtoList()) {
					RoleSecurablesMapping roleSecurablesMapping = new RoleSecurablesMapping();
					BeanUtils.copyProperties(roleSecurablesMappingDto, roleSecurablesMapping);
					roleSecurablesMapping.setSecurityRoleId(role.getSecurityRoleId());
					roleSecurablesMapping.setDeleted(roleSecurablesMappingDto.getDeleted());
					roleSecurablesMapping.setUpdateDatetime(role.getUpdateDatetime());
					
					if (roleSecurablesMappingDto.getSecurableRoleId() == null || roleSecurablesMappingDto.getSecurableRoleId() < 1) {
						roleSecurablesMapping.setSecurableRoleId(null);
					}
					roleSecurablesMapping = roleDao.saveOrUpdateRoleSecurables(roleSecurablesMapping);
				}
			}
			BeanUtils.copyProperties(role, securityRoleDto);
			return securityRoleDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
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
	public List<SecurableDto> getSecurableList(Integer securityRoleId) throws Exception {
		logger.info("RoleServiceImpl -> getSecurableList");
		try {
			if (securityRoleId == null || securityRoleId <= 0) {
				securityRoleId = 0;
			}
			return roleDao.getSecurableList(securityRoleId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	
	

}
