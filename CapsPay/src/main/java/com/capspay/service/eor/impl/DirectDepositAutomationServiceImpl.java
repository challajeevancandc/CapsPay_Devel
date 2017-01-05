package com.capspay.service.eor.impl;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.DirectDepositAutomationDao;
import com.capspay.dto.eor.DirectDepositAutomationDto;
import com.capspay.service.eor.DirectDepositAutomationService;

@Transactional
@Service(value = "directDepositAutomationService")
public class DirectDepositAutomationServiceImpl implements DirectDepositAutomationService {
private static final Logger logger = LoggerFactory.getLogger(DirectDepositAutomationServiceImpl.class);
	
	@Autowired
	DirectDepositAutomationDao directDepositAutomationDao; 
	
	@Override
	public List<DirectDepositAutomationDto> getDirectDepositAutomationList(Integer bankId, Integer pageOffset, String sortColumn, String sortOrder, Integer pageLimit) throws Exception {
		logger.info("DirectDepositAutomationServiceImpl -> getDirectDepositAutomationList");
		try {
			List<DirectDepositAutomationDto> directDepositAutomationList = directDepositAutomationDao.getDirectDepositAutomationList(bankId, pageOffset, sortColumn, sortOrder, pageLimit);
			return directDepositAutomationList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
}
