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
import com.capspay.service.common.ConcurrencyControllServiceUtility;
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
public class PaymentTypeServiceImpl extends ConcurrencyControllServiceUtility implements PaymentTypeService {
	private static final Logger logger = LoggerFactory.getLogger(PaymentTypeServiceImpl.class);

	@Autowired
	PaymentTypeDao paymentTypeDao;

	/**
	 * get all PaymentType values from database and assign it to list of
	 * PaymentType dtos.
	 */
	@Override
	public List<PaymentTypeDto> getPaymentTypeList(Integer page,Integer startIndex, Integer pageSize, String sortColumn,String sortDirection, String filter) throws Exception {
		logger.info("PaymentTypeServiceImpl -> getPaymentTypeList");
		try {
			List<PaymentType> paymentTypeList = paymentTypeDao.getPaymentTypeList(page, startIndex, pageSize, sortColumn, sortDirection, filter);
			List<PaymentTypeDto> result = new ArrayList<PaymentTypeDto>();
			for (PaymentType paymentType : paymentTypeList) {
				PaymentTypeDto paymentTypeDto = new PaymentTypeDto();
				BeanUtils.copyProperties(paymentType, paymentTypeDto);
				result.add(paymentTypeDto);
			}
			return result;
		} catch (Exception e) {
			throw e;
		}
	}

	/**
	 * method to get total count
	 */
	@Override
	public Long getTotalPaymentType(String filter) throws Exception {
		logger.info("PaymentTypeServiceImpl -> getTotalPaymentType");
		try {
			return paymentTypeDao.getTotalPaymentType(filter);
		} catch (Exception e) {
			throw e;
		}
	}

	/**
	 * adding/updating setup PaymentType values to database.
	 */

	@Override
	public PaymentTypeDto saveOrUpdatePaymentType(PaymentTypeDto paymentTypeDto) throws Exception {
		logger.info("paymentTypeServiceImpl -> saveOrUpdatePaymentType");
		try {
			PaymentType paymentType = new PaymentType();
			if (paymentTypeDto.getPaymentTypeId() != null && paymentTypeDto.getPaymentTypeId() > 0) {
				paymentType = getEntityById(PaymentType.class,paymentTypeDto.getPaymentTypeId());
				checkConcurrencyControl(paymentType.getUpdateCount(),paymentTypeDto.getUpdateCount());
			}
			BeanUtils.copyProperties(paymentTypeDto, paymentType);
			if (paymentType.getPaymentTypeId() <= 0) {
				paymentType.setPaymentTypeId(null);
			}
			paymentType = this.paymentTypeDao.saveOrUpdatePaymentType(paymentType);
			BeanUtils.copyProperties(paymentType, paymentTypeDto);
			return paymentTypeDto;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setPaymentTypeDao(PaymentTypeDao paymentTypeDao) {
		this.paymentTypeDao = paymentTypeDao;
	}

}
