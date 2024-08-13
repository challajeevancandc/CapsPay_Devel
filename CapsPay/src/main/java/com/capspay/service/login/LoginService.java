package com.capspay.service.login;

import java.util.List;

import com.capspay.dto.login.ForgotPasswordDto;
import com.capspay.dto.login.ResetPasswordDto;
import com.capspay.dto.login.SystemSecurityQuestionDto;
import com.capspay.dto.security.UserDto;

public interface LoginService {

	UserDto verifyUserCredentials(String userName, String password) throws Exception;
	UserDto changePassword(ResetPasswordDto resetPasswordDetails) throws Exception;
	List<SystemSecurityQuestionDto> getSystemSecurityQuestionList() throws Exception;
	SystemSecurityQuestionDto getSecurityQuestionsForUser(String userId) throws Exception;
	boolean forgotPassword(ForgotPasswordDto forgotPasswordDto) throws Exception;
	List<UserDto> verifyUserOktaCredentials(String acessToken) throws Exception;
	UserDto getUserByUserName(String userId, String email);
	List<Integer> getUserSecurables(String userId);
	void updateLastLoginTime(Integer securityUserId);
}
