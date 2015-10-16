package com.capspay.service.login;

import com.capspay.dto.security.UserDto;

public interface LoginService {

	UserDto getUserDetailsByName(String userName, String password) throws Exception;
}
