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
import com.capspay.dto.eor.AdjustBillingTypeComboDto;
import com.capspay.dto.eor.BillingDto;
import com.capspay.model.eor.BillingDeduction;
import com.capspay.model.eor.BillingFee;
import com.capspay.model.eor.BillingTax;
import com.capspay.model.eor.BillingWorkersComp;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.eor.AdjustBillingService;
import com.capspay.utils.ApplicationConstants;

@Service(value = "adjustBillingService")
@Transactional
public class AdjustBillingServiceImpl extends ConcurrencyControllServiceUtility implements AdjustBillingService {
	
	private static final Logger logger = LoggerFactory.getLogger(AdjustBillingServiceImpl.class);
	
	@Autowired
	AdjustBillingDao adjustBillingDao;
	
	@Override
	public List<BillingDto> getAdjustBillingList(Long invoiceGroupId, Integer eorEmployeeId, String billingType, Integer billingTypeId) throws Exception {
		logger.info("AdjustBillingServiceImpl -> getAdjustBillingList");
		try {
			List<BillingDto> timecardBillingTaxList = new ArrayList<BillingDto>();
			if (billingType == null || billingType.equals(ApplicationConstants.EMPTY_STRING)) {
				billingType = null;
			}
			timecardBillingTaxList = this.adjustBillingDao.getAdjustBillingList(invoiceGroupId, eorEmployeeId, billingType, billingTypeId);
			return timecardBillingTaxList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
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
				billingTax.setAmountBilledOn(billingDto.getAmountBilledOn());
				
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
				billingFee.setAmountBilledOn(billingDto.getAmountBilledOn());
				
				if (billingFee.getClientProductionJobNumberId() == null || billingFee.getClientProductionJobNumberId() == 0) {
					billingFee.setClientProductionJobNumberId(null);
				}
				if (billingFee.getContractUnionScheduleOccupationId() == null || billingFee.getContractUnionScheduleOccupationId() == 0) {
					billingFee.setContractUnionScheduleOccupationId(null);
				}
				if (billingFee.getFeeTypeId() == null || billingFee.getFeeTypeId() == 0) {
					billingFee.setFeeTypeId(null);
				}
				if (billingFee.getFringeLineId() == null || billingFee.getFringeLineId() == 0) {
					billingFee.setFringeLineId(null);
				}
				if (billingFee.getWcCodeId() == null || billingFee.getWcCodeId() == 0) {
					billingFee.setWcCodeId(null);
				}
				if (billingFee.getTimecardHeaderId() == null || billingFee.getTimecardHeaderId() == 0) {
					billingFee.setTimecardHeaderId(null);
				}
				if (billingFee.getWcStateId() == null || billingFee.getWcStateId() == 0) {
					billingFee.setWcStateId(null);
				}
				
				billingFee = this.adjustBillingDao.saveOrUpdateBillingFee(billingFee);
				BeanUtils.copyProperties(billingFee, billingDto);
			}  else if (billingDto.getLineType().equalsIgnoreCase("D")) {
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
				billingDeduction.setAmountBilledOn(billingDto.getAmountBilledOn());
				
				if (billingDeduction.getClientProductionJobNumberId() == null || billingDeduction.getClientProductionJobNumberId() == 0) {
					billingDeduction.setClientProductionJobNumberId(null);
				}
				if (billingDeduction.getDeductionTypeId() == null || billingDeduction.getDeductionTypeId() == 0) {
					billingDeduction.setDeductionTypeId(null);
				}
				if (billingDeduction.getContractUnionScheduleOccupationId() == null || billingDeduction.getContractUnionScheduleOccupationId() == 0) {
					billingDeduction.setContractUnionScheduleOccupationId(null);
				}
				if (billingDeduction.getTimecardHeaderId() == null || billingDeduction.getTimecardHeaderId() == 0) {
					billingDeduction.setTimecardHeaderId(null);
				}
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
				billingWorkersComp.setAmountBilledOn(billingDto.getAmountBilledOn());
				
				if (billingWorkersComp.getClientProductionJobNumberId() == null || billingWorkersComp.getClientProductionJobNumberId() == 0) {
					billingWorkersComp.setClientProductionJobNumberId(null);
				}
				if (billingWorkersComp.getContractUnionScheduleOccupationId() == null || billingWorkersComp.getContractUnionScheduleOccupationId() == 0) {
					billingWorkersComp.setContractUnionScheduleOccupationId(null);
				}
				if (billingWorkersComp.getWcCodeId() == null || billingWorkersComp.getWcCodeId() == 0) {
					billingWorkersComp.setWcCodeId(null);
				}
				if (billingWorkersComp.getTimecardHeaderId() == null || billingWorkersComp.getTimecardHeaderId() == 0) {
					billingWorkersComp.setTimecardHeaderId(null);
				}
				if (billingWorkersComp.getWcStateId() == null || billingWorkersComp.getWcStateId() == 0) {
					billingWorkersComp.setWcStateId(null);
				}
				
				billingWorkersComp = this.adjustBillingDao.saveOrUpdateBillingWorkersComp(billingWorkersComp);
				BeanUtils.copyProperties(billingWorkersComp, billingDto);
			}
			return billingDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<AdjustBillingEmployeeComboDto> getEorEmployeeListByInvoiceGroupId(Long invoiceGroupId) throws Exception {
		logger.info("AdjustBillingServiceImpl -> getEorEmployeeListByInvoiceGroupId");
		try {
			return this.adjustBillingDao.getEorEmployeeListByInvoiceGroupId(invoiceGroupId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<AdjustBillingTypeComboDto> getBillingTypListByInvoiceGroupId(Long invoiceGroupId) throws Exception {
		logger.info("AdjustBillingServiceImpl -> getBillingTypListByInvoiceGroupId");
		try {
			return this.adjustBillingDao.getBillingTypListByInvoiceGroupId(invoiceGroupId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

}
