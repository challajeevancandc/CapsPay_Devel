package com.capspay.service.eor.impl;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.eor.TaxPaymentDao;
import com.capspay.dto.eor.TaxPaymentDto;
import com.capspay.model.eor.TaxPayment;
import com.capspay.service.eor.TaxPaymentService;

@Service (value = "taxPaymentService")
public class TaxPaymentServiceImpl implements TaxPaymentService {
	
	private static final Logger logger = LoggerFactory.getLogger(TaxPaymentServiceImpl.class);

	@Autowired
	TaxPaymentDao taxPaymentDao;
	
	@Override
	public List<TaxPaymentDto> getTaxPaymentList(Long eorId, String state, Integer taxYear, Integer taxQuarter) {
		logger.info("TaxPaymentServiceImpl -> getTaxPaymentList");
		if (state == "FED") {
			state = "";
		}
		return taxPaymentDao.getTaxPaymentList(eorId, state, taxYear, taxQuarter);
	}

	@Override
	public TaxPaymentDto saveOrUpdateTaxPayment(TaxPaymentDto taxPaymentDto) {
		logger.info("TaxPaymentServiceImpl -> saveOrUpdateTaxPayment");
		TaxPayment taxPayment = new TaxPayment(); 
		BeanUtils.copyProperties(taxPaymentDto, taxPayment);
		taxPayment = taxPaymentDao.saveOrUpdateTaxPayment(taxPayment);
		BeanUtils.copyProperties(taxPayment, taxPaymentDto);
		return taxPaymentDto;
	}

	public void setTaxPaymentDao(TaxPaymentDao taxPaymentDao) {
		this.taxPaymentDao = taxPaymentDao;
	}

}
