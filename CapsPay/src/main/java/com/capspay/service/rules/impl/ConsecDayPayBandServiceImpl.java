package com.capspay.service.rules.impl;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import com.capspay.dao.rules.ConsecDayPayBandDao;
import com.capspay.dto.combo.ConsecDayPayBandComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.ConsecDayPayBandDetailDto;
import com.capspay.dto.rules.ConsecDayPayBandDto;
import com.capspay.model.rules.ConsecDayPayBand;
import com.capspay.model.rules.ConsecDayPayBandDetail;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.rules.ConsecDayPayBandService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.DateUtil;

/**
 * This service class performs CRUD operation for the
 * hg_consec_day_pay_band(ConsecDayPayBand) table
 * 
 * @author svangara
 * 
 */

@Service(value = "consecDayPayBandService")
@Transactional
public class ConsecDayPayBandServiceImpl extends ConcurrencyControllServiceUtility implements ConsecDayPayBandService {
	
	private static final Logger logger = LoggerFactory.getLogger(ConsecDayPayBandServiceImpl.class);

	@Autowired
	ConsecDayPayBandDao consecDayPayBandDao;

	/**
	 * To get the ConsecDayPayBand list for ConsecDay Rule combo in Rules -
	 * ConsecDayPayBand
	 */
	@Override
	public List<ConsecDayPayBandComboDto> getConsecDayPayBandComboList() throws Exception {
		logger.info("ConsecDayPayBandServiceImpl -> getConsecDayPayBandComboList");
		try {
			List<ConsecDayPayBand> consecDayPayBandArray = this.consecDayPayBandDao.getConsecDayPayBandComboList();
			List<ConsecDayPayBandComboDto> consecDayPayBandComboDtoList = new ArrayList<ConsecDayPayBandComboDto>();
			for (ConsecDayPayBand consecDayPayBand : consecDayPayBandArray) {
				ConsecDayPayBandComboDto consecDayPayBandComboDto = new ConsecDayPayBandComboDto();
				consecDayPayBandComboDto.setConsecutiveDayPayBandId(consecDayPayBand.getConsecutiveDayPayBandId());
				consecDayPayBandComboDto.setPayBandName(consecDayPayBand.getPayBandName());
				consecDayPayBandComboDto.setDescription(consecDayPayBand.getDescription());
				consecDayPayBandComboDtoList.add(consecDayPayBandComboDto);
			}
			return consecDayPayBandComboDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	/**
	 * To get the ConsecDayPayBand list 
	 */
	@Override
	public List<ConsecDayPayBandDto> getConsecDayPayBandList() throws Exception {
		logger.info("ConsecDayPayBandServiceImpl -> getConsecDayPayBandList");
		try {
			return consecDayPayBandDao.getConsecDayPayBandList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	/**
	 * To save/update/delete the ConsecDayPayBand 
	 */
	@Override
	public ConsecDayPayBandDto saveOrUpdateConsecDayPayBand(ConsecDayPayBandDto consecDayPayBandDto) throws Exception {
		logger.info("ConsecDayPayBandServiceImpl -> saveOrUpdateConsecDayPayBand");
		try {
			ConsecDayPayBand consecDayPayBand = new ConsecDayPayBand();
			if (consecDayPayBandDto.getConsecutiveDayPayBandId() != null && consecDayPayBandDto.getConsecutiveDayPayBandId() > 0) {
				consecDayPayBand = getEntityById(ConsecDayPayBand.class, consecDayPayBandDto.getConsecutiveDayPayBandId());
				checkConcurrencyControl(consecDayPayBand.getUpdateCount(), consecDayPayBandDto.getUpdateCount());
			}
			BeanUtils.copyProperties(consecDayPayBandDto, consecDayPayBand);
			if (consecDayPayBand.getConsecutiveDayPayBandId() == null || consecDayPayBand.getConsecutiveDayPayBandId() <= 0) { 
				consecDayPayBand.setConsecutiveDayPayBandId(null);
				consecDayPayBand.setUpdateCount(0);
			} else {
				consecDayPayBand.setUpdateCount(consecDayPayBandDto.getUpdateCount() + 1);
			}
			consecDayPayBand.setUpdateDatetime(new Date());
			consecDayPayBand = this.consecDayPayBandDao.saveOrUpdateConsecDayPayBand(consecDayPayBand);
			
			if (consecDayPayBandDto.getConsecDayPayBandDetailDto() != null && !consecDayPayBandDto.getConsecDayPayBandDetailDto().isEmpty()) {
				for (ConsecDayPayBandDetailDto consecDayPayBandDetailDto : consecDayPayBandDto.getConsecDayPayBandDetailDto()) {
					ConsecDayPayBandDetail consecDayPayBandDetail = new ConsecDayPayBandDetail();
					BeanUtils.copyProperties(consecDayPayBandDetailDto, consecDayPayBandDetail);
					if (consecDayPayBandDetail.getConsecutiveDayPayBandDetailId() == null || consecDayPayBandDetail.getConsecutiveDayPayBandDetailId() <= 0) {
						consecDayPayBandDetail.setConsecutiveDayPayBandDetailId(null);
					}
					if (consecDayPayBandDetail.getFromTime() == null) {
						consecDayPayBandDetail.setFromTime(new BigDecimal(0.00));
					}
					if (consecDayPayBandDetail.getToTime() == null) {
						consecDayPayBandDetail.setToTime(new BigDecimal(0.00));
					}
					if (consecDayPayBandDetail.getPensionCode() == null) {
						consecDayPayBandDetail.setPensionCode(ApplicationConstants.EMPTY_STRING);
					}
					if (consecDayPayBandDetail.getPensionHours() == null) {
						consecDayPayBandDetail.setPensionHours(new BigDecimal(0.00));
					}
					consecDayPayBandDetail.setDeleted(consecDayPayBand.getDeleted());
					consecDayPayBandDetail.setConsecutiveDayPayBandId(consecDayPayBand.getConsecutiveDayPayBandId());
					consecDayPayBandDetail = this.consecDayPayBandDao.saveOrUpdateConsecDayPayBandDetail(consecDayPayBandDetail);
				}
			}
			BeanUtils.copyProperties(consecDayPayBand, consecDayPayBandDto);
			return consecDayPayBandDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<ConsecDayPayBandDetailDto> getConsecDayPayBandDetailList(Integer consecutiveDayPayBandId, String effectiveDate) throws Exception {
		logger.info("ConsecDayPayBandServiceImpl -> getConsecDayPayBandDetailList");
		try {
			Date dbEffectiveDate = null;
			if (!StringUtils.isEmpty(effectiveDate)) {
				dbEffectiveDate = DateUtil.parseDate(effectiveDate);
			} else {
				dbEffectiveDate =  new Date();
			}
			return consecDayPayBandDao.getConsecDayPayBandDetailList(consecutiveDayPayBandId, dbEffectiveDate);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<RulesEffectiveDateComboDto> getConsecDayPayBandRuleEfectiveDateList(Integer consecutiveDayPayBandId) throws Exception {
		try {
			return this.consecDayPayBandDao.getConsecDayPayBandRuleEfectiveDateList(consecutiveDayPayBandId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	public void setConsecDayPayBandDao(ConsecDayPayBandDao consecDayPayBandDao) {
		this.consecDayPayBandDao = consecDayPayBandDao;
	}

}
