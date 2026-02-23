package com.capspay.service.setup.impl;

import com.capspay.utils.CommonUtil;
import java.util.Date;
import java.util.List;

import java.util.Map;

import com.capspay.utils.IntString;
import org.springframework.transaction.annotation.Transactional;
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
import com.capspay.utils.Filter;
import com.capspay.utils.JsonUtil;

/**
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

	@Override
	public List<PaymentTypeDto> getPaymentTypeList(Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection, String filter) throws Exception {
		logger.info("PaymentTypeServiceImpl -> getPaymentTypeList");
		try {
			if ((sortColumn == null) || (sortColumn.length() < 1)) {
				sortColumn = "description";
			}
			if ((sortDirection == null) || (sortDirection.length() < 1)) {
				sortDirection = "ASC";
			}
			
			StringBuilder sortParams = new StringBuilder();
			if ("description".equalsIgnoreCase(sortColumn)) { 
				sortParams.append("t1.description " + sortDirection + ", t1.pay_type+'0', t1.pay_type");
			} else if ("paymentType".equalsIgnoreCase(sortColumn)) {
				sortParams.append("t1.pay_type "+sortDirection+", t1.description");
			} else if ("scale".equalsIgnoreCase(sortColumn)) {
				sortParams.append("t1.scale "+sortDirection+", t1.description");
			} else if ("sortOrder".equalsIgnoreCase(sortColumn)) {
				sortParams.append("t1.sort_order "+sortDirection+", t1.description");
			} else if ("expenseMask".equalsIgnoreCase(sortColumn)) {
				sortParams.append("t1.exp_mask "+sortDirection+", t1.description");
			} else if ("expenseMaskCorp".equalsIgnoreCase(sortColumn)) {
				sortParams.append("t1.exp_mask_corp "+sortDirection+", t1.description");
			} else if ("revenueMask".equalsIgnoreCase(sortColumn)) {
				sortParams.append("t1.rev_mask "+sortDirection+", t1.description");
			} else if ("revenueMaskCorp".equalsIgnoreCase(sortColumn)) {
				sortParams.append("t1.rev_mask_corp "+sortDirection+", t1.description");
			} else {
				sortParams.append("t1.description "+ sortDirection + ", t1.pay_type+'0', t1.pay_type");
			}
			
			StringBuilder filterParams = getFilterParams(filter);
			return paymentTypeDao.getPaymentTypeList(page, startIndex, pageSize, sortParams.toString(), filterParams.toString());
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public Integer getTotalPaymentType(String filterParam) throws Exception {
		logger.info("PaymentTypeServiceImpl -> getTotalPaymentType");
		try {
			StringBuilder filterParams = getFilterParams(filterParam);
			return paymentTypeDao.getTotalPaymentType(filterParams.toString());
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public PaymentTypeDto saveOrUpdatePaymentType(PaymentTypeDto paymentTypeDto) throws Exception {
		logger.info("PaymentTypeServiceImpl -> saveOrUpdatePaymentType");
		try {
			PaymentType paymentType = new PaymentType();
			
			//concurrency Control
			if (paymentTypeDto.getPaymentTypeId() != null && paymentTypeDto.getPaymentTypeId() > 0) {
				paymentType = getEntityById(PaymentType.class, paymentTypeDto.getPaymentTypeId());
				checkConcurrencyControl(paymentType.getUpdateCount(), paymentTypeDto.getUpdateCount());
			}
			if(paymentType.getPaymentTypeId()!=null && paymentTypeDto.getDeleted()!=null && paymentTypeDto.getDeleted().compareTo(1)==0){
				Integer payTypeId=paymentTypeDao.isPaymentTypeInUse(paymentType.getPaymentTypeId());
				if(payTypeId!=null && payTypeId.compareTo(1)==0){
					throw new Exception("Payment Type is in use, cannot be deleted.");
				}
			}
			// save/Update/Delete PaymentType
			BeanUtils.copyProperties(paymentTypeDto, paymentType);
			if (paymentType.getPaymentTypeId() == null || paymentType.getPaymentTypeId() <= 0) {
				paymentType.setPaymentTypeId(null);
				paymentType.setUpdateCount(0);
			} else {
				paymentType.setUpdateCount(paymentTypeDto.getUpdateCount() + 1);
			}
			paymentType.setUpdateDatetime(new Date());
			paymentType.setIsDailyPay(CommonUtil.nullCheck(paymentType.getIsDailyPay()));
			paymentType.setIsExcludeFromVacationAccruals(CommonUtil.nullCheck(paymentType.getIsExcludeFromVacationAccruals()));
			paymentType.setIsAutoDeductionDefault(CommonUtil.nullCheck(paymentType.getIsAutoDeductionDefault()));
			paymentType.setIsApplyAutoDeduction(CommonUtil.nullCheck(paymentType.getIsApplyAutoDeduction()));
			paymentType.setDeductionTypeId(CommonUtil.nullCheck(paymentType.getDeductionTypeId()));
			paymentType.setIsVacationAccrualTaken(CommonUtil.nullCheck(paymentType.getIsVacationAccrualTaken()));
			paymentType = this.paymentTypeDao.saveOrUpdatePaymentType(paymentType);
			BeanUtils.copyProperties(paymentType, paymentTypeDto);
			return paymentTypeDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	private StringBuilder getFilterParams(String filterParam) {
		StringBuilder filterParams = new StringBuilder();
		
		if (filterParam != null && !filterParam.isEmpty()) {
			// AND t1.client_name LIKE 'TEST%'
			
			List<Filter> filterList  = JsonUtil.getJsonFilterObject(filterParam);
			
			for (Filter filter : filterList) {
				if ("description".equals(filter.getProperty())) {
					filterParams.append(" AND (t1.description LIKE '" + filter.getValue() + "%' OR t1.description LIKE '%" + filter.getValue() + "%')");	
				} else if ("paymentType".equals(filter.getProperty())) {
					filterParams.append(" AND t1.pay_type LIKE '" + filter.getValue() + "%'");	
				}
			}
		} else {
			filterParams.append(" AND 1 = 1 ");	
		}
		
		return filterParams;
	}

	public List<Map<String, Object>> getPaymentTypes(String paymentType,String description) throws Exception {
		logger.info("PaymentTypeServiceImpl -> getPaymentTypes paymentType: " + paymentType);
		return paymentTypeDao.getPaymentTypes(paymentType,description);
	}

	public List<Map<String, Object>> getPaymentTypesList(String searchstring) throws Exception {
		logger.info("PaymentTypeServiceImpl -> getPaymentTypesList searchstring: " + searchstring);
		return paymentTypeDao.getPaymentTypesList(searchstring);
	}
	
	public void setPaymentTypeDao(PaymentTypeDao paymentTypeDao) {
		this.paymentTypeDao = paymentTypeDao;
	}

	public List<IntString> getDeductionTypeList() throws Exception {
		logger.info("PaymentTypeServiceImpl -> getDeductionTypeList " );
		return paymentTypeDao.getDeductionTypeList();
	}

}
