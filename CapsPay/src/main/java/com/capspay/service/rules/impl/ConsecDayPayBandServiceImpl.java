package com.capspay.service.rules.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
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
			List<ConsecDayPayBand> consecDayPayBandList = consecDayPayBandDao.getConsecDayPayBandList();
			List<ConsecDayPayBandDto> result = new ArrayList<ConsecDayPayBandDto>();
			
			for(ConsecDayPayBand consecDayPayBand: consecDayPayBandList) {
				ConsecDayPayBandDto consecDayPayBandDto = new ConsecDayPayBandDto();
				BeanUtils.copyProperties(consecDayPayBand, consecDayPayBandDto);
				result.add(consecDayPayBandDto);
				/*if(consecDayPayBandList != null && consecDayPayBandList.size() > 0){
					@SuppressWarnings("unused")
					List<ConsecDayPayBandDetailDto> consecDayPayBandDetailDtoList = new ArrayList<ConsecDayPayBandDetailDto>();
					consecDayPayBandDetailDtoList = consecDayPayBandDao.getConsecDayPayBandDetailList(consecDayPayBandDto.getConsecutiveDayPayBandId(),new Date()); // date needs to be changed
				}*/
			}
			return result;
		} catch (Exception e) {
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
			
			if (consecDayPayBand.getConsecutiveDayPayBandId() <= 0) { 
				consecDayPayBand.setConsecutiveDayPayBandId(null);
				consecDayPayBand.setUpdateCount(0);
			}else{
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
					consecDayPayBandDetail.setDeleted(consecDayPayBand.getDeleted());
					consecDayPayBandDetail.setConsecutiveDayPayBandId(consecDayPayBand.getConsecutiveDayPayBandId());
					consecDayPayBandDetail = this.consecDayPayBandDao.saveOrUpdateConsecDayPayBandDetail(consecDayPayBandDetail);
				}
			}
			BeanUtils.copyProperties(consecDayPayBand, consecDayPayBandDto);
			return consecDayPayBandDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@Override
	public List<ConsecDayPayBandDetailDto> getConsecDayPayBandDetailList(Long consecutiveDayPayBandId, String effectiveDate) throws Exception {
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
			e.printStackTrace();
			throw e;
		}
	}
	
	public void setConsecDayPayBandDao(ConsecDayPayBandDao consecDayPayBandDao) {
		this.consecDayPayBandDao = consecDayPayBandDao;
	}

	@Override
	public List<RulesEffectiveDateComboDto> getConsecDayPayBandRuleEfectiveDateList(Long consecutiveDayPayBandId) throws Exception {/*
		
		List<RulesEffectiveDateComboDto> consecDayRulePayBandEfectiveDates = new ArrayList<RulesEffectiveDateComboDto>();
//		List<Object> effectiveDateList = consecDayPayBandDao.getConsecDayPayBandRuleEfectiveDateList(consecutiveDayPayBandId);
		int count = 0;
		for (Object object : effectiveDateList) {
			RulesEffectiveDateComboDto effectiveDate = new RulesEffectiveDateComboDto();
			effectiveDate.setEffectiveDate(object.toString());
			effectiveDate.setId(count++);
			consecDayRulePayBandEfectiveDates.add(effectiveDate);
		}
		return consecDayRulePayBandEfectiveDates;
	*/
		return null;}

//	@Override
//	public List<RulesEffectiveDateComboDto> getConsecDayPayBandRuleEfectiveDateList(
//			Long consecutiveDayPayBandId) throws Exception {
//		// TODO Auto-generated method stub
//		return null;
//	}

	
}
