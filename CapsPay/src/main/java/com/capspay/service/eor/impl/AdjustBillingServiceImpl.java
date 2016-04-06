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
			BillingDto selectedBillingDto = new BillingDto();
			
			billingDto.setUpdateCount(billingDto.getUpdateCount() + 1);
			
			// Billing Taxes
			if (billingDto.getLineType().equalsIgnoreCase("T")) {
				
				selectedBillingDto = this.adjustBillingDao.getTimecardBillingTaxDetailsById(billingDto.getTimecardBillingId());
				
/*				selectedBillingDto.setAmount(billingDto.getAmount());
				selectedBillingDto.setCalculateBy(billingDto.getCalculateBy());
				selectedBillingDto.setTaxRate(billingDto.getTaxRate());
				selectedBillingDto.setClientProductionJobNumberId(billingDto.getClientProductionJobNumberId());
				selectedBillingDto.setWorkDate(billingDto.getWorkDate());
				selectedBillingDto.setUpdateDatetime(new Date());
				selectedBillingDto.setUpdateUser(billingDto.getUpdateUser());
				selectedBillingDto.setUpdateCount(billingDto.getUpdateCount());*/
				
				billingTax = getEntityById(BillingTax.class, billingDto.getTimecardBillingId());
				billingTax.setAmount(billingDto.getAmount()); 
				billingTax.setCalculateBy(billingDto.getCalculateBy());
				billingTax.setTaxRate(billingDto.getTaxRate());
				billingTax.setClientProductionJobNumberId(billingDto.getClientProductionJobNumberId());
				billingTax.setWorkDate(billingDto.getWorkDate());
				billingTax.setUpdateDatetime(new Date());
				billingTax.setUpdateUser(billingDto.getUpdateUser());
				billingTax.setUpdateCount(billingDto.getUpdateCount());
				
				//BeanUtils.copyProperties(selectedBillingDto, billingTax);
				
				billingTax = this.adjustBillingDao.saveOrUpdateBillingTax(billingTax);
				BeanUtils.copyProperties( billingTax, billingDto);
			}
			
			// Billing Fees
			if (billingDto.getLineType().equalsIgnoreCase("F")) {
				
				selectedBillingDto = this.adjustBillingDao.getTimecardFeeDetailsById(billingDto.getTimecardBillingId());
				
				selectedBillingDto.setAmount(billingDto.getAmount());
				selectedBillingDto.setCalculateBy(billingDto.getCalculateBy());
				selectedBillingDto.setTaxRate(billingDto.getTaxRate());
				selectedBillingDto.setClientProductionJobNumberId(billingDto.getClientProductionJobNumberId());
				selectedBillingDto.setWorkDate(billingDto.getWorkDate());
				selectedBillingDto.setUpdateDatetime(new Date());
				selectedBillingDto.setUpdateUser(billingDto.getUpdateUser());
				selectedBillingDto.setUpdateCount(billingDto.getUpdateCount());
				
				BeanUtils.copyProperties(selectedBillingDto, billingFee);
				
//				billingFee.setBillingFeeId(billingDto.getTimecardBillingId());
				billingFee = this.adjustBillingDao.saveOrUpdateBillingFee(billingFee);
				BeanUtils.copyProperties( billingFee, billingDto);
			}
			
			// Billing Fringes
			if (billingDto.getLineType().equalsIgnoreCase("R")) {
				
				selectedBillingDto = this.adjustBillingDao.getTimecardFringeDetailsById(billingDto.getTimecardBillingId());
				
				selectedBillingDto.setAmount(billingDto.getAmount());
				selectedBillingDto.setCalculateBy(billingDto.getCalculateBy());
				selectedBillingDto.setTaxRate(billingDto.getTaxRate());
				selectedBillingDto.setClientProductionJobNumberId(billingDto.getClientProductionJobNumberId());
				selectedBillingDto.setWorkDate(billingDto.getWorkDate());
				selectedBillingDto.setUpdateDatetime(new Date());
				selectedBillingDto.setUpdateUser(billingDto.getUpdateUser());
				selectedBillingDto.setUpdateCount(billingDto.getUpdateCount());
				
				BeanUtils.copyProperties(selectedBillingDto, billingFringe);
//				billingFringe.setBillingFringeId(billingDto.getTimecardBillingId());
				billingFringe = this.adjustBillingDao.saveOrUpdateBillingFringe(billingFringe);
				BeanUtils.copyProperties( billingFringe, billingDto);
			}
			
			// Billing Deductions
			if (billingDto.getLineType().equalsIgnoreCase("D")) {
				selectedBillingDto = this.adjustBillingDao.getTimecardDeductionDetailsById(billingDto.getTimecardBillingId());
				
				selectedBillingDto.setAmount(billingDto.getAmount());
				selectedBillingDto.setCalculateBy(billingDto.getCalculateBy());
				selectedBillingDto.setTaxRate(billingDto.getTaxRate());
				selectedBillingDto.setClientProductionJobNumberId(billingDto.getClientProductionJobNumberId());
				selectedBillingDto.setWorkDate(billingDto.getWorkDate());
				selectedBillingDto.setUpdateDatetime(new Date());
				selectedBillingDto.setUpdateUser(billingDto.getUpdateUser());
				selectedBillingDto.setUpdateCount(billingDto.getUpdateCount());
				
				BeanUtils.copyProperties(selectedBillingDto, billingDeduction);
//				billingDeduction.setBillingDeductionId(billingDto.getTimecardBillingId());
				billingDeduction = this.adjustBillingDao.saveOrUpdateBillingDeduction(billingDeduction);
				BeanUtils.copyProperties( billingDeduction, billingDto);
			}
			
			// Billing Workers Comp
			if (billingDto.getLineType().equalsIgnoreCase("W")) {
				selectedBillingDto = this.adjustBillingDao.getTimecardWCompDetailsById(billingDto.getTimecardBillingId());
				
				selectedBillingDto.setAmount(billingDto.getAmount());
				selectedBillingDto.setCalculateBy(billingDto.getCalculateBy());
				selectedBillingDto.setTaxRate(billingDto.getTaxRate());
				selectedBillingDto.setClientProductionJobNumberId(billingDto.getClientProductionJobNumberId());
				selectedBillingDto.setWorkDate(billingDto.getWorkDate());
				selectedBillingDto.setUpdateDatetime(new Date());
				selectedBillingDto.setUpdateUser(billingDto.getUpdateUser());
				selectedBillingDto.setUpdateCount(billingDto.getUpdateCount());
				
				BeanUtils.copyProperties(selectedBillingDto, billingWorkersComp);
//				billingWorkersComp.setBillingWorkersCompId(billingDto.getTimecardBillingId());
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
