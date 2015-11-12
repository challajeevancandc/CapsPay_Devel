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
	public List<BillingSuiDto> getBillingSuiList(Long ideor, Integer year) throws Exception {
		logger.info("BillingSuiServiceImpl -> getBillingSuiList");
		try {
			List<BillingSui> billingSuiList = billingSuiDao.getBillingSuiList(ideor, year);
			List<BillingSuiDto> result = new ArrayList<BillingSuiDto>();
			for (BillingSui billingSui : billingSuiList) {
				BillingSuiDto billingSuiDto = new BillingSuiDto();
				BeanUtils.copyProperties(billingSui, billingSuiDto);
				result.add(billingSuiDto);
			}
			return result;
		} catch (Exception e) {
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
			if (billingSui.getBillingSuiId() <= 0) {
				billingSui.setBillingSuiId(null);
			}
			if (billingSui.getClientId() == 0) {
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
		try {
			return billingSuiDao.getYearBillingSuiComboList(eorId, filterParam);
		} catch (Exception e) {
			throw e;
		}
	}

	public void setBillingSuiDao(BillingSuiDao billingSuiDao) {
		this.billingSuiDao = billingSuiDao;
	}

}
