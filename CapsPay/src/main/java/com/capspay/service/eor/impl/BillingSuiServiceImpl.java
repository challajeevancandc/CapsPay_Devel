package com.capspay.service.eor.impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.BillingSuiDao;
import com.capspay.dto.eor.BillingSuiDto;
import com.capspay.model.eor.BillingSui;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.eor.BillingSuiService;

/**
 * This service class performs CRUD operation for the cl_client_sui(eor
 * BillingSui) table
 * 
 * @author svangara
 * 
 */
@Service(value = "billingSuiService")
@Transactional
public class BillingSuiServiceImpl extends ConcurrencyControllServiceUtility implements BillingSuiService {

	private static final Logger logger = LoggerFactory.getLogger(BillingSuiServiceImpl.class);

	@Autowired
	BillingSuiDao billingSuiDao;

	@Override
	public List<BillingSuiDto> getBillingSuiList(Integer eorId, Integer year) throws Exception {
		logger.info("BillingSuiServiceImpl -> getBillingSuiList");
		try {
			// Reading Billing SUI list
			return billingSuiDao.getBillingSuiList(eorId, year);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public BillingSuiDto saveOrUpdateBillingSui(BillingSuiDto billingSuiDto) throws Exception {
		logger.info("BillingSuiServiceImpl -> saveOrUpdateBillingSui");
		try {
			BillingSui billingSui = new BillingSui();
			//Concurrency Control
			if (billingSuiDto.getBillingSuiId() != null && billingSuiDto.getBillingSuiId() > 0) {
				billingSui = getEntityById(BillingSui.class, billingSuiDto.getBillingSuiId());
				checkConcurrencyControl(billingSui.getUpdateCount(), billingSuiDto.getUpdateCount());
			}
			BeanUtils.copyProperties(billingSuiDto, billingSui);
			
			//Save/Update/Delete
			if (billingSui.getBillingSuiId() == null || billingSui.getBillingSuiId() <= 0) {
				billingSui.setBillingSuiId(null);
				billingSui.setUpdateCount(0);
				billingSui.setCreateDatetime(new Date());
			} else {
				billingSui.setUpdateCount(billingSuiDto.getUpdateCount() + 1);
			}
			billingSui.setUpdateDatetime(new Date());
			if (billingSui.getClientId() == null || billingSui.getClientId() == 0) {
				billingSui.setClientId(null);
			}
			billingSui = this.billingSuiDao.saveOrUpdateBillingSui(billingSui);
			BeanUtils.copyProperties(billingSui, billingSuiDto);
			return billingSuiDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<BillingSuiDto> getYearBillingSuiComboList(final Integer eorId, final String filterParam) throws Exception {
		logger.info("BillingSuiServiceImpl -> getYearBillingSuiComboList");
		try {
			// Reading Billing SUI list for Combo
			return billingSuiDao.getYearBillingSuiComboList(eorId, filterParam);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public void saveOrUpdateBillingSuiList(List<BillingSuiDto> billingSuiList) {
		logger.info("BillingSuiServiceImpl -> saveOrUpdateBillingSuiList");
		try {
			for (BillingSuiDto billingSuiDto : billingSuiList) {
				
				BillingSui billingSui = new BillingSui();
				
				Integer billingSuiId = billingSuiDao.getExistingBillingSuiId(billingSuiDto.getEorId(), billingSuiDto.getYear(), billingSuiDto.getState(), billingSuiDto.getEffectiveDate());
				
				if (billingSuiId != null) {
					billingSuiDto.setBillingSuiId(billingSuiId);
				}

				BeanUtils.copyProperties(billingSuiDto, billingSui);
				
				//Save/Update/Delete
				if (billingSui.getBillingSuiId() == null || billingSui.getBillingSuiId() <= 0) {
					billingSui.setBillingSuiId(null);
					billingSui.setUpdateCount(0);
					billingSui.setCreateDatetime(new Date());
				} else {
					billingSui.setUpdateCount(billingSuiDto.getUpdateCount() + 1);
				}
				billingSui.setImportDateTime(new Date());
				billingSui.setUpdateDatetime(new Date());
				if (billingSui.getClientId() == null || billingSui.getClientId() == 0) {
					billingSui.setClientId(null);
				}
				billingSuiDao.saveOrUpdateBillingSui(billingSui);
			}
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		}
	}

	public void setBillingSuiDao(BillingSuiDao billingSuiDao) {
		this.billingSuiDao = billingSuiDao;
	}
}
