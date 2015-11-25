package com.capspay.controller.changepassword;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.common.SystemSecurityQuestionDto;
import com.capspay.service.changepassword.ChangePasswordService;

@RestController
public class ChangePasswordController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(ChangePasswordController.class);
	
	@Autowired
	ChangePasswordService changePasswordService;
	
	@RequestMapping(value = "/changePasswordController/getSystemSecurityQuestionList", method = RequestMethod.GET)
	public @ResponseBody
	List<SystemSecurityQuestionDto> getSystemSecurityQuestionList() throws Exception {
		logger.info("ChangePasswordController -> getSystemSecurityQuestionList");
		return changePasswordService.getSystemSecurityQuestionList();
	}

	public void setChangePasswordService(ChangePasswordService changePasswordService) {
		this.changePasswordService = changePasswordService;
	}
	
}
