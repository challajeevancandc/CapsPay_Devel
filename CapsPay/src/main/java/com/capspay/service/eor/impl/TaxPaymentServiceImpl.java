package com.capspay.service.eor.impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.eor.TaxPaymentDao;
import com.capspay.dto.eor.TaxPaymentDto;
import com.capspay.model.eor.TaxPayment;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.eor.TaxPaymentService;

@Service(value = "taxPaymentService")
public class TaxPaymentServiceImpl extends ConcurrencyControllServiceUtility implements TaxPaymentService {

	private static final Logger logger = LoggerFactory.getLogger(TaxPaymentServiceImpl.class);

	@Autowired
	TaxPaymentDao taxPaymentDao;

	@Override
	public List<TaxPaymentDto> getTaxPaymentList(Integer eorId, String state, Integer taxYear, Integer taxQuarter) throws Exception {
		logger.info("TaxPaymentServiceImpl -> getTaxPaymentList");
		// Reading Tax payment List
		if (state.equals("FED")) {
			state = null;
		}
		return taxPaymentDao.getTaxPaymentList(eorId, state, taxYear,taxQuarter);
	}

	@Override
	public TaxPaymentDto saveOrUpdateTaxPayment(TaxPaymentDto taxPaymentDto) throws Exception {
		logger.info("TaxPaymentServiceImpl -> saveOrUpdateTaxPayment");
		
		TaxPayment taxPayment = new TaxPayment();
		//Concurrency Control
		if (taxPaymentDto.getTaxPaymentId() != null && taxPaymentDto.getTaxPaymentId() > 0) {
			taxPayment = getEntityById(TaxPayment.class, taxPaymentDto.getTaxPaymentId());
			checkConcurrencyControl(taxPayment.getUpdateCount(), taxPaymentDto.getUpdateCount());
		}
		BeanUtils.copyProperties(taxPaymentDto, taxPayment);
		
		//Save/Update/Delete
		taxPayment.setTaxPaymentId(null);
		taxPayment.setUpdateCount(0);
		
		taxPayment.setTaxYearMonth(Integer.parseInt(taxPaymentDto.getToPayYearMonth()));
		taxPayment.setPaymentYearMonth(Integer.parseInt(taxPaymentDto.getFromPayYearMonth()));
		if (taxPayment.getBankId() == null || taxPayment.getBankId() == 0) {
			taxPayment.setBankId(null);
		}
		if (taxPayment.getEorId() == null || taxPayment.getEorId() == 0) {
			taxPayment.setEorId(null);
		}
		if (taxPayment.getTaxTypeId() == null || taxPayment.getTaxTypeId() == 0) {
			taxPayment.setTaxTypeId(null);
		}
		taxPayment.setUpdateDatetime(new Date());
		taxPayment = taxPaymentDao.saveOrUpdateTaxPayment(taxPayment);
		BeanUtils.copyProperties(taxPayment, taxPaymentDto);
		return taxPaymentDto;
	}

	public void setTaxPaymentDao(TaxPaymentDao taxPaymentDao) {
		this.taxPaymentDao = taxPaymentDao;
	}

}
