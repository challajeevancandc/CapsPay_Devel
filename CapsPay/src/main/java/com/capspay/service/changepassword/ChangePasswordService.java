package com.capspay.service.changepassword;

import java.util.List;

import com.capspay.dto.common.SystemSecurityQuestionDto;

public interface ChangePasswordService {

	List<SystemSecurityQuestionDto> getSystemSecurityQuestionList() throws Exception;

}
