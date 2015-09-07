package com.capspay.service.eor.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.eor.BillingSuiDao;
import com.capspay.dto.eor.BillingSuiDto;
import com.capspay.model.eor.BillingSui;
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
public class BillingSuiServiceImpl implements BillingSuiService {
	private static final Logger logger = LoggerFactory
			.getLogger(BillingSuiServiceImpl.class);

	@Autowired
	BillingSuiDao billingSuiDao;

	/**
	 * get all BillingSui values from database and assign it to list of
	 * BillingSui dtos.
	 */
	@Override
	public List<BillingSuiDto> getBillingSuiList(Long ideor, Integer year) {
		List<BillingSui> billingSuiList = billingSuiDao.getBillingSuiList(
				ideor, year);
		logger.info("BillingSuiServiceImpl -> getBillingSuiList");
		List<BillingSuiDto> result = new ArrayList<BillingSuiDto>();
		for (BillingSui billingSui : billingSuiList) {
			BillingSuiDto billingSuiDto = new BillingSuiDto();
			BeanUtils.copyProperties(billingSui, billingSuiDto);
			result.add(billingSuiDto);
		}
		return result;
	}

	/**
	 * adding/updating setup BillingSui values to database.
	 */

	@Override
	public BillingSuiDto saveOrUpdateBillingSui(BillingSuiDto billingSuiDto) {
		billingSuiDto.setUpdateUser(8264L);
		BillingSui billingSui = new BillingSui();
		BeanUtils.copyProperties(billingSuiDto, billingSui);
		billingSui = this.billingSuiDao.saveOrUpdateBillingSui(billingSui);
		logger.info("BillingSuiServiceImpl -> saveOrUpdateBillingSui");
		BeanUtils.copyProperties(billingSui, billingSuiDto);
		return billingSuiDto;
	}

	/**
	 * to get the all Year combo from BillingSui
	 * 
	 * @author svangara
	 */

	@Override
	public List<BillingSuiDto> getYearBillingSuiComboList(Long ideor,
			String filterParam) {
		List<BillingSui> billingSuiComboList = billingSuiDao.getYearBillingSuiComboList(
				ideor, filterParam);
		List<BillingSuiDto> billingSuiDtoYearList = new ArrayList<BillingSuiDto>();
		for (BillingSui billingSui : billingSuiComboList) {
			BillingSuiDto billingSuiDto = new BillingSuiDto();
			billingSuiDto.setYear(billingSui.getYear());
			billingSuiDtoYearList.add(billingSuiDto);
		}
		return billingSuiDtoYearList;
	}

	public void setBillingSuiDao(BillingSuiDao billingSuiDao) {
		this.billingSuiDao = billingSuiDao;
	}

}
