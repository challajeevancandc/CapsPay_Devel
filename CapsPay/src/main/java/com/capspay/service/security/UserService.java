package com.capspay.service.security;

import java.util.List;

import com.capspay.dto.security.SecurityUserDto;
import com.capspay.dto.security.UserDto;
import com.capspay.dto.eor.SaveSecurableaAPIDTO;
import com.capspay.dto.security.CryptoAESDetailsVO;
import com.capspay.dto.security.RoleMappingDto;
import java.util.Map;

public interface UserService {

	List<UserDto> getUserList(Integer isShowClientUser, Integer startIndex, Integer pageSize, String sortColumn, String sortOrder, String filter) throws Exception;

	List<RoleMappingDto> getUserRoleList(Integer securityUserId) throws Exception;

	SecurityUserDto saveOrUpdateUserRoles(SecurityUserDto securityUserDto) throws Exception;

	void sendResetPassword(String toAddresses, String ccAddresses, String userId, String oneTimePassword, Integer clientId, Integer isOktaExternal);

	void deleteProjectUser(Integer projectId, Integer updateUser);

	boolean getUserSecurityAccess(Integer securityUserId);

	boolean authorizeUser(List<Integer> securables, String URL, Integer userId)throws Exception;

	String updateRedisDataForURLConst(String url) throws Exception;

	Boolean checkAccessToAPI(String key) throws Exception;

	void updateRedisDataBySecurable(UserDto userDto) throws Exception;

	void loadRedisDataForURLConst(String url) throws Exception;

	void updateRedisDataBySecurableWhenRolesUpdate(SecurityUserDto userDto) throws Exception;

	void deleteAllKeys() throws Exception;

	boolean checkAuthorizationForGtnRpt(String userId, String shortURL) throws Exception;

	boolean checkAuthorizationFromDB(String userId, String shortURL) throws Exception;

	void sendMailForForgotPassword(UserDto userDto, String email, String url, String userId) throws Exception;

	UserDto getUserByUserName(String userId, String email);

	CryptoAESDetailsVO getPwdDetils(String keyValue);

	UserDto getUserDetailsById(Integer userId) throws Exception;

	Integer isExternalUser(Integer securityUserId, Integer clientId, Integer projectId) throws Exception;

	String getUserNameByUserId(Integer securityUserId) throws Exception;

	List<Map<String, Object>> getUserDetails(Integer clientId, String email) throws Exception;
}
