package com.capspay.service.login;

import com.capspay.dto.security.UserDto;

public interface LoginService {

	UserDto verifyUserCredentials(String userName, String password) throws Exception;
}
