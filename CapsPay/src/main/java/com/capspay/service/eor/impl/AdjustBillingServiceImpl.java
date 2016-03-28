package com.capspay.service.eor.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.AdjustBillingDao;
import com.capspay.dto.eor.AdjustBillingEmployeeComboDto;
import com.capspay.dto.eor.BillingDto;
import com.capspay.model.eor.BillingDeduction;
import com.capspay.model.eor.BillingFee;
import com.capspay.model.eor.BillingFringe;
import com.capspay.model.eor.BillingTax;
import com.capspay.model.eor.BillingWorkersComp;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.eor.AdjustBillingService;

@Service(value = "adjustBillingService")
@Transactional
public class AdjustBillingServiceImpl extends ConcurrencyControllServiceUtility implements AdjustBillingService {
	
	private static final Logger logger = LoggerFactory.getLogger(AdjustBillingServiceImpl.class);
	
	@Autowired
	AdjustBillingDao adjustBillingDao;
	
	@Override
	public List<BillingDto> getAdjustBillingList(Long invoiceGroupId, Integer eorEmployeeId) throws Exception {
		logger.info("AdjustBillingServiceImpl -> getAdjustBillingList");
		try {
			List<BillingDto> timecardBillingTaxList = new ArrayList<BillingDto>();
			timecardBillingTaxList = this.adjustBillingDao.getAdjustBillingList(invoiceGroupId, eorEmployeeId);
			return timecardBillingTaxList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	
	@Override
	public BillingDto saveOrUpdateBilling(BillingDto billingDto) throws Exception {
		logger.info("AdjustBillingServiceImpl -> saveOrUpdateBilling");
		try {
			BillingTax billingTax = new BillingTax();
			BillingDeduction billingDeduction = new BillingDeduction();
			BillingFee billingFee = new BillingFee();
			BillingFringe billingFringe = new BillingFringe();
			BillingWorkersComp billingWorkersComp = new BillingWorkersComp();
			
			if (billingDto.getTimecardBillingId() == null || billingDto.getTimecardBillingId() < 1) {
				billingDto.setTimecardBillingId(null);
				billingDto.setUpdateCount(0);
				billingDto.setCreateDatetime(new Date());
			} else {
				billingDto.setUpdateCount(billingDto.getUpdateCount() + 1);
			}
			billingDto.setUpdateDatetime(new Date());
			
			// Billing Taxes
			if (billingDto.getLineType().equalsIgnoreCase("T")) {
				BeanUtils.copyProperties(billingDto, billingTax);
				
				if (billingDto.getTimecardBillingId() != null && billingDto.getTimecardBillingId() > 0) {
					billingTax = getEntityById(BillingTax.class, billingDto.getTimecardBillingId());
					checkConcurrencyControl(billingTax.getUpdateCount(), billingDto.getUpdateCount());
				} 
				billingTax.setBillingTaxId(billingDto.getTimecardBillingId());
				
				billingTax = this.adjustBillingDao.saveOrUpdateBillingTax(billingTax);
				BeanUtils.copyProperties( billingTax, billingDto);
			}
			
			// Billing Fees
			if (billingDto.getLineType().equalsIgnoreCase("F")) {
				BeanUtils.copyProperties(billingDto, billingFee);
				billingFee.setBillingFeeId(billingDto.getTimecardBillingId());
				billingFee = this.adjustBillingDao.saveOrUpdateBillingFee(billingFee);
				BeanUtils.copyProperties( billingFee, billingDto);
			}
			
			// Billing Fringes
			if (billingDto.getLineType().equalsIgnoreCase("R")) {
				BeanUtils.copyProperties(billingDto, billingFringe);
				billingFringe.setBillingFringeId(billingDto.getTimecardBillingId());
				billingFringe = this.adjustBillingDao.saveOrUpdateBillingFringe(billingFringe);
				BeanUtils.copyProperties( billingFringe, billingDto);
			}
			
			// Billing Deductions
			if (billingDto.getLineType().equalsIgnoreCase("D")) {
				BeanUtils.copyProperties(billingDto, billingDeduction);
				billingDeduction.setBillingDeductionId(billingDto.getTimecardBillingId());
				billingDeduction = this.adjustBillingDao.saveOrUpdateBillingDeduction(billingDeduction);
				BeanUtils.copyProperties( billingDeduction, billingDto);
			}
			
			// Billing Workers Comp
			if (billingDto.getLineType().equalsIgnoreCase("W")) {
				BeanUtils.copyProperties(billingDto, billingWorkersComp);
				billingWorkersComp.setBillingWorkersCompId(billingDto.getTimecardBillingId());
				billingWorkersComp = this.adjustBillingDao.saveOrUpdateBillingWorkersComp(billingWorkersComp);
				BeanUtils.copyProperties( billingWorkersComp, billingDto);
			}
			return billingDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public List<AdjustBillingEmployeeComboDto> getEorEmployeeListByInvoiceGroupId(Long invoiceGroupId) throws Exception {
		logger.info("AdjustBillingServiceImpl -> getEorEmployeeListByInvoiceGroupId");
		try {
			return this.adjustBillingDao.getEorEmployeeListByInvoiceGroupId(invoiceGroupId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

}
