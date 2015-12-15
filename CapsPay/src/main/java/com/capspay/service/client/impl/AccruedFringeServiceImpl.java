package com.capspay.service.client.impl;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.client.AccruedFringeDao;
import com.capspay.dto.client.AccruedFringeDto;
import com.capspay.service.client.AccruedFringeService;

@Service("accruedFringeService")
@Transactional
public class AccruedFringeServiceImpl implements AccruedFringeService {

	private static final Logger logger = LoggerFactory.getLogger(AccruedFringeServiceImpl.class);

	@Autowired
	AccruedFringeDao accruedFringeDao;

	@Override
	public List<AccruedFringeDto> getAccruedFringeList(Integer eorId, Integer clientId, Integer fringeTypeId, Integer isPending) throws Exception {
		logger.info("AccruedFringeServiceImpl -> getAccruedFringeList");
		List<AccruedFringeDto> accruedFringeDtoList = new ArrayList<AccruedFringeDto>();
		try {
			if (isPending == 1) {
				accruedFringeDtoList = accruedFringeDao.getPendingAccruedFringeList(eorId, clientId, fringeTypeId);
			} else {
				accruedFringeDtoList = accruedFringeDao.getAccruedFringeList(eorId, clientId, fringeTypeId);
			}
			return accruedFringeDtoList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	public void setAccruedFringeDao(AccruedFringeDao accruedFringeDao) {
		this.accruedFringeDao = accruedFringeDao;
	}

}
