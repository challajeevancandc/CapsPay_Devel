package com.capspay.service.timecard.impl;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.timecard.PayTypeDao;
import com.capspay.dto.timecard.PayTypeDto;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.timecard.PayTypeService;

@Service(value = "payTypeService")
@Transactional
public class PayTypeServiceImpl extends ConcurrencyControllServiceUtility implements PayTypeService {

	private static final Logger logger = LoggerFactory.getLogger(PayTypeServiceImpl.class);

	@Autowired
	PayTypeDao payTypeDao;
	
	@Override
	public List<PayTypeDto> getPayTypeSearchList(String searchByColumn, String searchByValue, Integer isFringeable) throws Exception {
		// TODO Auto-generated method stub
		logger.info("PayTypeServiceImpl -> getPayTypeSearchList");
		List<PayTypeDto> payTypeDtoList = new ArrayList<PayTypeDto>();
		payTypeDtoList = payTypeDao.getPayTypeSearchList(searchByColumn, searchByValue, isFringeable);
		return payTypeDtoList;
	}

	@Override
	public List<PayTypeDto> getPayTypeDetailByPayType(String payType) throws Exception {
		logger.info("PayTypeServiceImpl -> getPayTypeDetailByPayType");
		List<PayTypeDto> payTypeDtoList = new ArrayList<PayTypeDto>();
		payTypeDtoList = payTypeDao.getPayTypeDetailByPayType(payType);
		return payTypeDtoList;
	}

	@Override
	public List<PayTypeDto> getPayTypeDetailByPayTypeId(Integer payTypeId) throws Exception {
		logger.info("PayTypeServiceImpl -> getPayTypeDetailByPayTypeId");
		List<PayTypeDto> payTypeDtoList = new ArrayList<PayTypeDto>();
		payTypeDtoList = payTypeDao.getPayTypeDetailByPayTypeId(payTypeId);
		return payTypeDtoList;
	}

}
