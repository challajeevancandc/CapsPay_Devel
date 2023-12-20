package com.capspay.dao.security;

import java.util.List;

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

/**
 * @author apuppala
 *
 */
public interface UserDao {
	
	List<UserDto> getUserList(Integer isShowClientUser, Integer startIndex, Integer pageSize, String orderParams, String filter);
	
	List<RoleMappingDto> getUserRoleList(Integer securityUserId);
	
	User saveOrUpdateUser(User user);

	UserRolesMapping saveOrUpdateUserRolesMapping(UserRolesMapping userRolesMapping);
	
	Integer checkUniqueUser(String userId);
	
	void deleteUserRoles(Integer securityUserId);

	void resetPassword(User user);

	User loadUserById(Integer securityUserId);

	void saveSecurityUserHistory(SecurityUserHistory securityUserHistory);
	
	List<PasswordHistoryDto> getLoginPasswordHistory(Integer securityUserId);
	
	ClientUserEmailDto getclientUserEmail (Integer projectId);
	
	void deleteProjectUser(Integer projectId,Integer updateUser);

	List<String> getUserRoleNames(Integer securityUserId);

	void updateForgotPwdLinkExpired(Integer status, String user);

	UserDto checkUserAdmin(String userId) throws Exception;

	void savePasswordDetails(CryptoAESDetailsVO cryptoAESDetailsVO) throws Exception;

	CryptoAESDetailsVO getPwdDetils(String keyValue);

	void deleteSysUserCryptoDetils(Integer userId);


	Integer isDuplicateProjectCoordinator(String email, Integer ProjectId,Integer isActive);

	List<BatchDto> getExternalUserDetails(Integer updateUser, Integer projectId);

	List<User> getSysSecurityUserDetails(String firstName, String lastName, String email,Integer projectId);
	
	void reActivateUser(SecurityUserDto projectUser) throws Exception;
	
	List<UserRolesMappingDto> getUserMappedRoles(Integer securityUserId);

	Integer isExternalUser(Integer securityUserId, Integer clientId, Integer projectId);
}
