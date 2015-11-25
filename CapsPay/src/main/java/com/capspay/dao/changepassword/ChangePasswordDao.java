package com.capspay.dao.changepassword;

import java.util.List;

import com.capspay.dto.common.SystemSecurityQuestionDto;

public interface ChangePasswordDao {
	
	List<SystemSecurityQuestionDto> getSystemSecurityQuestionList();
}
