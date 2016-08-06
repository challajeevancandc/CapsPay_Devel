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
			billingDto.setUpdateCount(billingDto.getUpdateCount() + 1);
			// Billing Taxes
			if (billingDto.getLineType().equalsIgnoreCase("T")) {
				BillingTax billingTax = getEntityById(BillingTax.class, billingDto.getTimecardBillingId());
				billingTax.setAmount(billingDto.getAmount());
				billingTax.setCalculateBy(billingDto.getCalculateBy());
				billingTax.setTaxRate(billingDto.getTaxRate());
				billingTax.setClientProductionJobNumberId(billingDto.getClientProductionJobNumberId());
				billingTax.setWorkDate(billingDto.getWorkDate());
				billingTax.setUpdateDatetime(new Date());
				billingTax.setUpdateUser(billingDto.getUpdateUser());
				billingTax.setUpdateCount(billingDto.getUpdateCount());
				
				billingTax.setClientProductionJobNumberId(billingTax.getClientProductionJobNumberId() == null || billingTax.getClientProductionJobNumberId() == 0 ? null : billingTax.getClientProductionJobNumberId());
				billingTax.setContractUnionScheduleOccupationId(billingTax.getContractUnionScheduleOccupationId() == null || billingTax.getContractUnionScheduleOccupationId() == 0 ? null : billingTax.getContractUnionScheduleOccupationId());
				billingTax.setTimecardHeaderId(billingTax.getTimecardHeaderId() == null || billingTax.getTimecardHeaderId() == 0 ? null : billingTax.getTimecardHeaderId());
				billingTax.setTaxTypeId(billingTax.getTaxTypeId() == null || billingTax.getTaxTypeId() == 0 ? null : billingTax.getTaxTypeId());
				
				billingTax = this.adjustBillingDao.saveOrUpdateBillingTax(billingTax);
				BeanUtils.copyProperties(billingTax, billingDto);
			} else  if (billingDto.getLineType().equalsIgnoreCase("F") || billingDto.getLineType().equalsIgnoreCase("R")) {
				// Billing Fees
				BillingFee billingFee = getEntityById(BillingFee.class, billingDto.getTimecardBillingId());
				billingFee.setAmount(billingDto.getAmount());
				billingFee.setCalculateBy(billingDto.getCalculateBy());
				billingFee.setTaxRate(billingDto.getTaxRate());
				billingFee.setClientProductionJobNumberId(billingDto.getClientProductionJobNumberId());
				billingFee.setWorkDate(billingDto.getWorkDate());
				billingFee.setUpdateDatetime(new Date());
				billingFee.setUpdateUser(billingDto.getUpdateUser());
				billingFee.setUpdateCount(billingDto.getUpdateCount());
				
				billingFee.setClientProductionJobNumberId(billingFee.getClientProductionJobNumberId() == null || billingFee.getClientProductionJobNumberId() == 0 ? null : billingFee.getClientProductionJobNumberId());
				billingFee.setContractUnionScheduleOccupationId(billingFee.getContractUnionScheduleOccupationId() == null || billingFee.getContractUnionScheduleOccupationId() == 0 ? null : billingFee.getContractUnionScheduleOccupationId());
				billingFee.setFeeTypeId(billingFee.getFeeTypeId() == null || billingFee.getFeeTypeId() == 0 ? null : billingFee.getFeeTypeId());
				billingFee.setFringeLineId(billingFee.getFringeLineId() == null || billingFee.getFringeLineId() == 0 ? null : billingFee.getFringeLineId());
				billingFee.setWcCodeId(billingFee.getWcCodeId() == null || billingFee.getWcCodeId() == 0 ? null : billingFee.getWcCodeId());
				billingFee.setWcStateId(billingFee.getWcStateId() == null || billingFee.getWcStateId() == 0 ? null : billingFee.getWcStateId());
				billingFee.setTimecardHeaderId(billingFee.getTimecardHeaderId() == null || billingFee.getTimecardHeaderId() == 0 ? null : billingFee.getTimecardHeaderId());
				
				billingFee = this.adjustBillingDao.saveOrUpdateBillingFee(billingFee);
				BeanUtils.copyProperties(billingFee, billingDto);
			} /*else if (billingDto.getLineType().equalsIgnoreCase("R")) {
				// Billing Fringes
				BillingFringe billingFringe = getEntityById(BillingFringe.class, billingDto.getTimecardBillingId());
				billingFringe.setAmount(billingDto.getAmount());
				billingFringe.setCalculateBy(billingDto.getCalculateBy());
				billingFringe.setTaxRate(billingDto.getTaxRate());
				billingFringe.setClientProductionJobNumberId(billingDto.getClientProductionJobNumberId());
				billingFringe.setWorkDate(billingDto.getWorkDate());
				billingFringe.setUpdateDatetime(new Date());
				billingFringe.setUpdateUser(billingDto.getUpdateUser());
				billingFringe.setUpdateCount(billingDto.getUpdateCount());
				billingFringe = this.adjustBillingDao.saveOrUpdateBillingFringe(billingFringe);
				BeanUtils.copyProperties(billingFringe, billingDto);
			}*/ else if (billingDto.getLineType().equalsIgnoreCase("D")) {
				// Billing Deductions
				BillingDeduction billingDeduction = getEntityById(BillingDeduction.class, billingDto.getTimecardBillingId());
				billingDeduction.setAmount(billingDto.getAmount());
				billingDeduction.setCalculateBy(billingDto.getCalculateBy());
				billingDeduction.setTaxRate(billingDto.getTaxRate());
				billingDeduction.setClientProductionJobNumberId(billingDto.getClientProductionJobNumberId());
				billingDeduction.setWorkDate(billingDto.getWorkDate());
				billingDeduction.setUpdateDatetime(new Date());
				billingDeduction.setUpdateUser(billingDto.getUpdateUser());
				billingDeduction.setUpdateCount(billingDto.getUpdateCount());
				
				billingDeduction.setClientProductionJobNumberId(billingDeduction.getClientProductionJobNumberId() == null || billingDeduction.getClientProductionJobNumberId() == 0 ? null :  billingDeduction.getClientProductionJobNumberId());
				billingDeduction.setDeductionTypeId(billingDeduction.getDeductionTypeId() == null || billingDeduction.getDeductionTypeId() == 0 ? null :  billingDeduction.getDeductionTypeId());
				billingDeduction.setContractUnionScheduleOccupationId(billingDeduction.getContractUnionScheduleOccupationId() == null || billingDeduction.getContractUnionScheduleOccupationId() == 0 ? null :  billingDeduction.getContractUnionScheduleOccupationId());
				billingDeduction.setTimecardHeaderId(billingDeduction.getTimecardHeaderId() == null || billingDeduction.getTimecardHeaderId() == 0 ? null :  billingDeduction.getTimecardHeaderId());
				
				billingDeduction = this.adjustBillingDao.saveOrUpdateBillingDeduction(billingDeduction);
				BeanUtils.copyProperties(billingDeduction, billingDto);
			} else if (billingDto.getLineType().equalsIgnoreCase("W")) {
				// Billing Workers Comp
				BillingWorkersComp billingWorkersComp = getEntityById(BillingWorkersComp.class, billingDto.getTimecardBillingId());
				billingWorkersComp.setAmount(billingDto.getAmount());
				billingWorkersComp.setCalculateBy(billingDto.getCalculateBy());
				billingWorkersComp.setTaxRate(billingDto.getTaxRate());
				billingWorkersComp.setClientProductionJobNumberId(billingDto.getClientProductionJobNumberId());
				billingWorkersComp.setWorkDate(billingDto.getWorkDate());
				billingWorkersComp.setUpdateDatetime(new Date());
				billingWorkersComp.setUpdateUser(billingDto.getUpdateUser());
				billingWorkersComp.setUpdateCount(billingDto.getUpdateCount());
				
				billingWorkersComp.setClientProductionJobNumberId(billingWorkersComp.getClientProductionJobNumberId() == null || billingWorkersComp.getClientProductionJobNumberId() == 0 ? null : billingWorkersComp.getClientProductionJobNumberId());
				billingWorkersComp.setContractUnionScheduleOccupationId(billingWorkersComp.getContractUnionScheduleOccupationId() == null || billingWorkersComp.getContractUnionScheduleOccupationId() == 0 ? null : billingWorkersComp.getContractUnionScheduleOccupationId());
				billingWorkersComp.setWcCodeId(billingWorkersComp.getWcCodeId() == null || billingWorkersComp.getWcCodeId() == 0 ? null : billingWorkersComp.getWcCodeId());
				billingWorkersComp.setWcStateId(billingWorkersComp.getWcStateId() == null || billingWorkersComp.getWcStateId() == 0 ? null : billingWorkersComp.getWcStateId());
				billingWorkersComp.setTimecardHeaderId(billingWorkersComp.getTimecardHeaderId() == null || billingWorkersComp.getTimecardHeaderId() == 0 ? null : billingWorkersComp.getTimecardHeaderId());
				
				billingWorkersComp = this.adjustBillingDao.saveOrUpdateBillingWorkersComp(billingWorkersComp);
				BeanUtils.copyProperties(billingWorkersComp, billingDto);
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
