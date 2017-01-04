package com.capspay.service.eor.impl;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.DirectDepositDao;
import com.capspay.dto.eor.DirectDepositDto;
import com.capspay.service.eor.DirectDepositService;


@Transactional
@Service(value = "directDepositService")
public class DirectDepositServiceImpl implements DirectDepositService {
private static final Logger logger = LoggerFactory.getLogger(DirectDepositServiceImpl.class);
	
	@Autowired
	DirectDepositDao directDepositDao; 
	
	@Override
	public List<DirectDepositDto> getDirectDepositList(Integer bankId, Integer pageOffset, String sortColumn, String sortOrder, Integer pageLimit) throws Exception {
		logger.info("DirectDepositServiceImpl -> getDirectDepositList");
		try {
			List<DirectDepositDto> directDepositList = directDepositDao.getDirectDepositList(bankId, pageOffset, sortColumn, sortOrder, pageLimit);
			return directDepositList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
}
