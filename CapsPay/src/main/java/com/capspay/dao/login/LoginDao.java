package com.capspay.dao.login;

import com.capspay.dto.security.UserDto;

public interface LoginDao {
	UserDto getUserByUserName(String userName);
	void updateFailedAttempt(String userName, Integer numberOfFailedAttempt, Integer isLocked);
}
