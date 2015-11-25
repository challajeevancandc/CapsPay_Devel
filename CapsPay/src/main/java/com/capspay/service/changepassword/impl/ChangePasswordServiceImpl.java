package com.capspay.service.changepassword.impl;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.changepassword.ChangePasswordDao;
import com.capspay.dto.common.SystemSecurityQuestionDto;
import com.capspay.service.changepassword.ChangePasswordService;

@Service (value = "changePasswordService")
public class ChangePasswordServiceImpl implements ChangePasswordService {

	private static final Logger logger = LoggerFactory.getLogger(ChangePasswordServiceImpl.class);
	
	@Autowired
	ChangePasswordDao changePasswordDao;
	
	@Override
	public List<SystemSecurityQuestionDto> getSystemSecurityQuestionList() throws Exception {
		logger.info("SystemSecurityQuestionServiceImpl -> getSystemSecurityQuestionList");
		try {
			return changePasswordDao.getSystemSecurityQuestionList();
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	public void setChangePasswordDao(ChangePasswordDao changePasswordDao) {
		this.changePasswordDao = changePasswordDao;
	}


}
