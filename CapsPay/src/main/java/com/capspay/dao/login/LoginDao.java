package com.capspay.dao.login;

import com.capspay.model.security.User;

public interface LoginDao {
	User getUserByUserName(String userName);
}
