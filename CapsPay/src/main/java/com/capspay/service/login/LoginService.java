package com.capspay.service.login;

import java.util.List;

import com.capspay.dto.login.ResetPasswordDto;
import com.capspay.dto.login.SystemSecurityQuestionDto;
import com.capspay.dto.security.UserDto;

public interface LoginService {

	UserDto verifyUserCredentials(String userName, String password) throws Exception;
	ResetPasswordDto resetPassword(ResetPasswordDto resetPasswordDetails) throws Exception;
	List<SystemSecurityQuestionDto> getSystemSecurityQuestionList() throws Exception;
}
