package com.capspay.service.eor.impl;

import java.math.BigDecimal;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import com.capspay.dao.eor.InvoiceBalanceDao;
import com.capspay.dto.eor.InvoiceBalanceDto;
import com.capspay.model.gtn.Invoice;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.eor.InvoiceBalanceService;

@Service(value = "invoiceBalanceService")
public class InvoiceBalanceServiceImpl extends ConcurrencyControllServiceUtility implements InvoiceBalanceService {

	private static final Logger logger = LoggerFactory.getLogger(InvoiceBalanceServiceImpl.class);

	@Autowired
	InvoiceBalanceDao invoiceBalanceDao;

	@Override
	public List<InvoiceBalanceDto> getInvoiceBalance(Integer invoiceNumber) throws Exception {
		logger.info("InvoiceBalanceServiceImpl -> getInvoiceBalance");		
		return invoiceBalanceDao.getInvoiceBalance(invoiceNumber);
	}

	@Override
	public InvoiceBalanceDto updateInvoiceBalance(InvoiceBalanceDto invoiceBalanceDto) throws Exception {
		logger.info("ClientSalespersonServiceImpl -> saveOrUpdateClientSalesperson");
		try {
			Invoice invoice = new Invoice();
			//Concurrency Control
			if (invoiceBalanceDto.getInvoiceId() != null && invoiceBalanceDto.getInvoiceId() > 0) {
				invoice = getEntityById(Invoice.class, invoiceBalanceDto.getInvoiceId());
				checkConcurrencyControl(invoiceBalanceDto.getUpdateCount(), invoiceBalanceDto.getUpdateCount());
			}
			
			//update Invoice Balance
			BeanUtils.copyProperties(invoiceBalanceDto, invoice);
			invoice.setUpdateCount(invoiceBalanceDto.getUpdateCount() + 1);
			invoice.setUpdatedOn(new Date());
			invoice = invoiceBalanceDao.updateInvoice(invoice);
			BeanUtils.copyProperties(invoice, invoiceBalanceDto);
			if (invoiceBalanceDto.getPaymentRecordAmount().compareTo(BigDecimal.ZERO) > 0 && !StringUtils.isEmpty(invoiceBalanceDto.getPaymentRecordNotes()))
			{
				invoiceBalanceDao.addPaymentRecord(invoiceBalanceDto.getInvoiceId(), invoiceBalanceDto.getPaymentRecordAmount(), invoiceBalanceDto.getPaymentRecordNotes(), invoiceBalanceDto.getUpdatedBy());
			}			
			return invoiceBalanceDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setInvoiceBalanceDao(InvoiceBalanceDao invoiceBalanceDao) {
		this.invoiceBalanceDao = invoiceBalanceDao;
	}
}
