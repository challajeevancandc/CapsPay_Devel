package com.capspay.dao.login;

import java.util.List;

import com.capspay.dto.login.SystemMessageDto;
import com.capspay.dto.login.SystemSecurityQuestionDto;
import com.capspay.dto.security.UserDto;
import com.capspay.dto.security.UserSecurablesDto;

public interface LoginDao {
	UserDto getUserByUserName(String userName);
	void updateFailedAttempt(String userName, Integer numberOfFailedAttempt, Integer isLocked);
	SystemMessageDto getSystemMessage();
	List<String> getRolesByUserName(String userName);
	List<UserSecurablesDto> getSecurablesByUserName(String userName);
	List<SystemSecurityQuestionDto> getSystemSecurityQuestionList();
	List<SystemSecurityQuestionDto> getSecurityQuestionsForUser(String userId);
	UserDto forgotPassword(String userName);
	Integer forgetPassword(UserDto userdto);
	List<String> getCapsPayUserId(String oktaLoginId);
	UserDto getUserDataByUserName(String userName);
	
}
