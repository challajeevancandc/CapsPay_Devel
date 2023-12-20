package com.capspay.dao.security.Impl;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.security.UserDao;
import com.capspay.dto.login.PasswordHistoryDto;
import com.capspay.dto.projects.BatchDto;
import com.capspay.dto.security.ClientUserEmailDto;
import com.capspay.dto.security.CryptoAESDetailsVO;
import com.capspay.dto.security.RoleMappingDto;
import com.capspay.dto.security.SecurityUserDto;
import com.capspay.dto.security.UserDto;
import com.capspay.dto.security.UserRolesMappingDto;
import com.capspay.model.security.SecurityUserHistory;
import com.capspay.model.security.User;
import com.capspay.model.security.UserRolesMapping;
import com.capspay.service.security.impl.UserServiceImpl;
import com.capspay.utils.ApplicationConstants;

/**
 * @author apuppala
 *
 */
@Repository
public class UserDaoImpl implements UserDao {
	
	private static final Logger logger = LoggerFactory.getLogger(UserServiceImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Autowired
	private SqlSessionTemplate externalRSessionTemplate;

	
	/**
	 * To get User List
	 */
	@Override
	public List<UserDto> getUserList(Integer isShowClientUser, Integer startIndex, Integer pageSize, String orderParams, String filter) {
		logger.info("UserDaoImpl -> getUserList");
		Map<String, Object> params = new HashMap<String, Object>();
		
		params.put("isShowClientUser", isShowClientUser == null ? 0 : isShowClientUser);
		params.put("startIndex", startIndex);
		params.put("pageSize", pageSize);
		params.put("orderParams", orderParams);
		params.put("filter", filter == null ? ApplicationConstants.EMPTY_STRING : filter);
		
		return sessionTemplate.selectList("userSqlMap.getUserList", params);
	}

	/**
	 * To get Role List for Users
	 */
	@Override
	public List<RoleMappingDto> getUserRoleList(Integer securityUserId) {
		logger.info("UserDaoImpl -> getUserRoleList");
		return sessionTemplate.selectList("userSqlMap.getUserRoleList", securityUserId);
	}

	/**
	 * To save/update User 
	 */
	@Override
	public User saveOrUpdateUser(User user) {
		logger.info("UserDaoImpl -> saveOrUpdateUser");
		return entityManager.merge(user);
	}

	/**
	 * To save/update UserRole Mapping Details
	 */
	@Override
	public UserRolesMapping saveOrUpdateUserRolesMapping(UserRolesMapping userRolesMapping) {
		logger.info("UserDaoImpl -> saveOrUpdateUserRolesMapping");
		return entityManager.merge(userRolesMapping);
	}
	
	@Override
	public Integer checkUniqueUser(String userId) {
		logger.info("UserDaoImpl -> checkUniqueUser");
		return sessionTemplate.selectOne("userSqlMap.checkUniqueUser", userId);
	}
	
	@Override
	public void deleteUserRoles(Integer securityUserId) {
		logger.info("UserDaoImpl -> deleteUserRoles");
		sessionTemplate.update("userSqlMap.deleteUserRoles", securityUserId);
	}
	
	@Override
	public void resetPassword(User user) {
		logger.info("UserDaoImpl -> resetPassword");
		entityManager.merge(user);
	}
	
	@Override
	public User loadUserById(Integer securityUserId) {
		return entityManager.find(User.class, securityUserId);
	}

	@Override
	public void saveSecurityUserHistory(SecurityUserHistory securityUserHistory) {
		entityManager.persist(securityUserHistory);
	}
	
	@Override
	public List<PasswordHistoryDto> getLoginPasswordHistory(Integer securityUserId) {
		logger.info("UserDaoImpl -> getLoginPasswordHistory");
		return sessionTemplate.selectList("userSqlMap.getLoginPasswordHistory", securityUserId);
	}
	
	@Override
	public ClientUserEmailDto getclientUserEmail(Integer projectId) {
		logger.info("UserDaoImpl -> getclientUserEmail");
		return sessionTemplate.selectOne("userSqlMap.getclientUserEmail", projectId);
	}
	
	@Override
	public void deleteProjectUser(Integer projectId, Integer updateUser) {
		logger.info("UserDaoImpl -> deleteProjectUser");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectId", projectId);
		params.put("updateUser", updateUser);
		sessionTemplate.update("userSqlMap.deleteProjectUser", params);
	}
	
	@Override
	public List<String> getUserRoleNames(Integer securityUserId) {
		logger.info("UserDaoImpl -> getUserRoleNames");
		List<String> result = sessionTemplate.selectList("userSqlMap.getUserRoleNames", securityUserId);
		return result;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	
	@Override
	public void updateForgotPwdLinkExpired(Integer status, String user) {
		logger.info("UserDaoImpl -> updateForgotPwdLinkExpired");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("status", status);
		params.put("userName", user);
		sessionTemplate.update("userSqlMap.updateForgotPwdLinkExpired", params);
	}
	
	@Override
	public UserDto checkUserAdmin(String userId) throws Exception {
		logger.info("UserDaoImpl -> checkUserAdmin");
		return sessionTemplate.selectOne("userSqlMap.checkUserAdmin", userId);
	}
	
	@Override
	public void savePasswordDetails(CryptoAESDetailsVO cryptoAESDetailsVO) throws Exception {
		logger.info("UserDaoImpl -> savePasswordDetails");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("keyValue", cryptoAESDetailsVO.getKeyValue());
		params.put("keySalt", cryptoAESDetailsVO.getKeySalt());
		params.put("userId", cryptoAESDetailsVO.getSysSecurityuserId());
		sessionTemplate.insert("userSqlMap.savePasswordDetails", params);
	}
	
	@Override
	public CryptoAESDetailsVO getPwdDetils(String keyValue) {
		return sessionTemplate.selectOne("userSqlMap.getPwdDetils", keyValue);
	}

	@Override
	public void deleteSysUserCryptoDetils(Integer userId) {
		sessionTemplate.update("userSqlMap.deleteSysUserCryptoDetils", userId);
	}
	
	@Override
	public Integer isDuplicateProjectCoordinator(String email, Integer projectId,Integer isActive) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("email", email);
		params.put("projectId", projectId);
		params.put("isActive", isActive);
		
		Integer result = sessionTemplate.selectOne("userSqlMap.isDuplicateProjectCoordinator", params);
		return result;
	}
	
	@Override
	public List<BatchDto> getExternalUserDetails(Integer updateUser, Integer projectId) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("updateUser", updateUser);
		params.put("projectId", projectId);
		return sessionTemplate.selectList("userSqlMap.getExternalUserDetails", params);
	}
	
	@Override
	public List<User> getSysSecurityUserDetails(String firstName, String lastName,String email,Integer projectId) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("firstName", firstName);
		params.put("lastName", lastName);
		params.put("email", email);
		params.put("projectId", projectId);
		return sessionTemplate.selectList("userSqlMap.getSysSecurityUserDetails", params);
	}

	@Override
	public void reActivateUser(SecurityUserDto projectUser) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectId", projectUser.getProjectId());
		params.put("email", projectUser.getEmail());
		params.put("phone", projectUser.getPhone());
		params.put("firstName", projectUser.getFirstName());
		params.put("lastName", projectUser.getLastName());
		params.put("updateUser", projectUser.getUpdateUser());
		
		sessionTemplate.update("userSqlMap.reActivateUser",params);
	}

	@Override
	public List<UserRolesMappingDto> getUserMappedRoles(Integer securityUserId) {
		return externalRSessionTemplate.selectList("userSqlMap.getUserMappedRoles", securityUserId);
	}

	@Override
	public Integer isExternalUser(Integer securityUserId, Integer clientId, Integer projectId) {
		// Do not use this method directly , Use userService's isExternalUser() method instead.
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("securityUserId", securityUserId);
		params.put("clientId", clientId);
		params.put("projectId", projectId);
		return sessionTemplate.selectOne("userSqlMap.isExternalUser", params);
	}
}
