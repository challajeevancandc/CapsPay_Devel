package com.capspay.service.eor.impl;

import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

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

	/**
	 * get all BillingSui values from database and assign it to list of
	 * BillingSui dtos.
	 */
	@Override
	public List<BillingSuiDto> getBillingSuiList(Long eorId, Integer year) throws Exception {
		logger.info("BillingSuiServiceImpl -> getBillingSuiList");
		try {
			return billingSuiDao.getBillingSuiList(eorId, year);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	/**
	 * adding/updating setup BillingSui values to database.
	 */

	@Override
	public BillingSuiDto saveOrUpdateBillingSui(BillingSuiDto billingSuiDto) throws Exception {
		logger.info("BillingSuiServiceImpl -> saveOrUpdateBillingSui");
		try {
			BillingSui billingSui = new BillingSui();
			if (billingSuiDto.getBillingSuiId() != null && billingSuiDto.getBillingSuiId() > 0) {
				billingSui = getEntityById(BillingSui.class,billingSuiDto.getBillingSuiId());
				checkConcurrencyControl(billingSui.getUpdateCount(),billingSuiDto.getUpdateCount());
			}
			BeanUtils.copyProperties(billingSuiDto, billingSui);
			if (billingSui.getBillingSuiId() == null || billingSui.getBillingSuiId() <= 0) {
				billingSui.setBillingSuiId(null);
				billingSui.setUpdateCount(0);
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
			e.printStackTrace();
			throw e;
		}
	}

	/**
	 * to get the all Year combo from BillingSui
	 * 
	 * @author svangara
	 */

	@Override
	public List<Object[]> getYearBillingSuiComboList(final Long eorId,final String filterParam) throws Exception {
		logger.info("BillingSuiServiceImpl -> getYearBillingSuiComboList");
		try {
			return billingSuiDao.getYearBillingSuiComboList(eorId, filterParam);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	public void setBillingSuiDao(BillingSuiDao billingSuiDao) {
		this.billingSuiDao = billingSuiDao;
	}

}
