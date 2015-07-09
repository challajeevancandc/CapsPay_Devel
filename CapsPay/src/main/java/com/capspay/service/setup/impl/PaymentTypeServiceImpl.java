package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.PaymentTypeDao;
import com.capspay.dto.setup.PaymentTypeDto;
import com.capspay.model.setup.PaymentType;
import com.capspay.service.setup.PaymentTypeService;

/**
 * This service class performs CRUD operation for the pr_pay_type(setup
 * PaymentType) table
 * 
 * @author svangara
 * 
 */
@Service(value = "paymentTypeService")
@Transactional
public class PaymentTypeServiceImpl implements PaymentTypeService {
	private static final Logger logger = LoggerFactory
			.getLogger(PaymentTypeServiceImpl.class);

	@Autowired
	PaymentTypeDao paymentTypeDao;

	/**
	 * get all PaymentType values from database and assign it to list of
	 * PaymentType dtos.
	 */
	@Override
	public List<PaymentTypeDto> getPaymentTypeList(Integer page, Integer startIndex,
			Integer pageSize, String sortColumn, String sortDirection,
			String filter) {
		List<PaymentType> paymentTypeList = paymentTypeDao.getPaymentTypeList(page,
				startIndex, pageSize, sortColumn, sortDirection, filter);
		logger.info("PaymentTypeService -> getPaymentTypeList");
		List<PaymentTypeDto> result = new ArrayList<PaymentTypeDto>();
		for (PaymentType paymentType : paymentTypeList) {
			PaymentTypeDto paymentTypeDto = new PaymentTypeDto();
			BeanUtils.copyProperties(paymentType, paymentTypeDto);
			result.add(paymentTypeDto);
		}
		return result;
	}
	
	/**
	 * method to get total count
	 */
	@Override
	public Long getTotalPaymentType(String filter) {
		logger.info("PaymentTypeService -> getTotalPaymentType");
		return paymentTypeDao.getTotalPaymentType(filter);
	}
	
//	@Override
//	public List<PaymentTypeDto> getPaymentTypeList() {
//		List<PaymentType> paymentTypeList = paymentTypeDao.getPaymentTypeList();
//		logger.info("PaymentTypeService -> getPaymentTypeList");
//		List<PaymentTypeDto> result = new ArrayList<PaymentTypeDto>();
//		for (PaymentType paymentType : paymentTypeList) {
//			PaymentTypeDto paymentTypeDto = new PaymentTypeDto();
//			BeanUtils.copyProperties(paymentType, paymentTypeDto);
//			result.add(paymentTypeDto);
//		}
//		return result;
//	}

	/**
	 * adding/updating setup PaymentType values to database.
	 */

	@Override
	public PaymentTypeDto saveOrUpdatePaymentType(PaymentTypeDto paymentTypeDto) {
		paymentTypeDto.setUpdateUser(8264L);
		PaymentType paymentType = new PaymentType();
		BeanUtils.copyProperties(paymentTypeDto, paymentType);
		paymentType = this.paymentTypeDao.saveOrUpdatePaymentType(paymentType);
		logger.info("PaymentTypeService -> saveOrUpdatePaymentType");
		BeanUtils.copyProperties(paymentType, paymentTypeDto);
		return paymentTypeDto;
	}

	public void setPaymentTypeDao(PaymentTypeDao paymentTypeDao) {
		this.paymentTypeDao = paymentTypeDao;
	}

}
