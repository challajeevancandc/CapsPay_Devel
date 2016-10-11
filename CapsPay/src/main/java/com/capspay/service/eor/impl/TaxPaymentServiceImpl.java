package com.capspay.service.eor.impl;

import java.util.ArrayList;
import java.util.Calendar;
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
	public List<TaxPaymentDto> saveOrUpdateTaxPayment(List<TaxPaymentDto> taxPaymentList) throws Exception {
		logger.info("TaxPaymentServiceImpl -> saveOrUpdateTaxPayment");
		
		List<TaxPaymentDto> savedTaxPaymentList = new ArrayList<TaxPaymentDto>(); 
		TaxPayment taxPayment = new TaxPayment();
		
		for (TaxPaymentDto taxPaymentDto : taxPaymentList) {
			taxPayment = new TaxPayment();
			
			//Concurrency Control
			if (taxPaymentDto.getTaxPaymentId() != null && taxPaymentDto.getTaxPaymentId() > 0) {
				taxPayment = getEntityById(TaxPayment.class, taxPaymentDto.getTaxPaymentId());
				checkConcurrencyControl(taxPayment.getUpdateCount(), taxPaymentDto.getUpdateCount());
			}
			
			if (taxPaymentDto.getCheckType().equalsIgnoreCase("E") && taxPaymentDto.getDeleted() != 1) {
				// Generate auto check number 
				Calendar cal = Calendar.getInstance();
				cal.setTime(new Date());
				Integer minutes = (cal.get(Calendar.HOUR) * 60 + cal.get(Calendar.MINUTE)) * 60 + cal.get(Calendar.SECOND);
				String autoCheckNumber = cal.get(Calendar.YEAR) % 100 + "0" + (cal.get(Calendar.MONTH) + 1) + minutes;
				System.out.println(autoCheckNumber);
				taxPaymentDto.setCheckNumber(autoCheckNumber);
			}
			
			BeanUtils.copyProperties(taxPaymentDto, taxPayment);
			
			//Save/Update/Delete
			taxPayment.setTaxPaymentId(null);
			taxPayment.setUpdateCount(0);
			taxPayment.setSentToGl(0);
			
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
			savedTaxPaymentList.add(taxPaymentDto);
		}
		return savedTaxPaymentList;
	}

	public void setTaxPaymentDao(TaxPaymentDao taxPaymentDao) {
		this.taxPaymentDao = taxPaymentDao;
	}

}
