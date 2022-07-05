package com.capspay.service.rules.impl;

import java.math.BigDecimal;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import com.capspay.dao.rules.SOHRulesDao;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.SOHRulesHeaderDto;
import com.capspay.dto.rules.SOHRulesDto;
import com.capspay.model.rules.SOHRule;
import com.capspay.model.rules.SOHRulesHeader;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.rules.SOHRulesService;

/**
 * This service class performs CRUD operation for the
 * hg_Spread_Of_Hours_rule(SOHRules) table
 * 
 * @author svangara
 * 
 */

@Service(value = "sohRulesService")
@Transactional
public class SOHRuleServiceImpl extends ConcurrencyControllServiceUtility implements SOHRulesService {

	private static final Logger logger = LoggerFactory.getLogger(SOHRuleServiceImpl.class);

	@Autowired
	SOHRulesDao sohRulesDao;

	@Override
	public List<SOHRulesDto> getSOHRuleList() throws Exception {
		logger.info("SOHRuleServiceImpl -> getSOHRuleList");
		try {
			return sohRulesDao.getSOHRuleList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<RulesEffectiveDateComboDto> getSOHRuleEfectiveDateList(Integer sohRuleId) throws Exception {
		logger.info("SOHRuleServiceImpl -> getSOHRuleEfectiveDateList");
		try {
			return sohRulesDao.getSOHRuleEfectiveDateList(sohRuleId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<SOHRulesHeaderDto> getSOHRuleHeaderList(Integer sohRuleId, String effectiveDate) throws Exception {
		logger.info("SOHRuleServiceImpl -> getSOHRuleHeaderList");
		try {
			String dbEffectiveDate = null;
			Date newDate = new Date();
			if (!StringUtils.isEmpty(effectiveDate)) {
				dbEffectiveDate = effectiveDate;
			} else {
				dbEffectiveDate = new SimpleDateFormat("yyyy-MM-dd").format(newDate);
			}
			return sohRulesDao.getSOHRuleHeaderList(sohRuleId, dbEffectiveDate);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public SOHRulesDto saveOrUpdateSOHRules(SOHRulesDto sohRulesDto) throws Exception {
		logger.info("SOHRuleServiceImpl -> saveOrUpdateSOHRules");
		try {
			SOHRule sohRule = new SOHRule();
			if (sohRulesDto.getSohRuleId() != null&& sohRulesDto.getSohRuleId() >= 1) {
				sohRule = getEntityById(SOHRule.class, sohRulesDto.getSohRuleId());
				checkConcurrencyControl(sohRule.getUpdateCount(), sohRulesDto.getUpdateCount());
			}
			BeanUtils.copyProperties(sohRulesDto, sohRule);
			if (sohRule.getSohRuleId() == null || sohRule.getSohRuleId() <= 0) {
				sohRule.setSohRuleId(null);
				sohRule.setUpdateCount(0);
				sohRule.setCreateDatetime(new Date());
				sohRule.setCreateUser(sohRulesDto.getUpdateUser());
			} else {
				sohRule.setUpdateCount(sohRulesDto.getUpdateCount() + 1);
			}
			
			sohRule.setUpdateDatetime(new Date());
			sohRule = sohRulesDao.saveOrUpdateSOHRules(sohRule);

			if (sohRulesDto.getDeleted() == 1) {
				sohRulesDao.deleteSOHRulesHeader(sohRulesDto.getSohRuleId(), sohRulesDto.getUpdateUser());
			}
			if (sohRulesDto.getSohRulesHeaderDto() != null) {
				SOHRulesHeader sohRulesHeader = new SOHRulesHeader();
				BeanUtils.copyProperties(sohRulesDto.getSohRulesHeaderDto(), sohRulesHeader);
				if (sohRulesHeader.getSohRuleHeaderId() == null || sohRulesHeader.getSohRuleHeaderId() <= 0) {
					sohRulesHeader.setSohRuleHeaderId(null);
					sohRulesHeader.setUpdateCount(1);
					sohRulesHeader.setCreateDatetime(new Date());
					sohRulesHeader.setCreateUser(sohRulesDto.getUpdateUser());
				} else {
					sohRulesHeader.setUpdateCount(sohRule.getUpdateCount());
				}
				sohRulesHeader.setSohRuleId(sohRule.getSohRuleId());
				
				if (sohRulesHeader.getElapsedHours() == null) {
					sohRulesHeader.setElapsedHours(new BigDecimal(0.00));
				}
				if (sohRulesHeader.getMinimumWage() == null) {
					sohRulesHeader.setMinimumWage(new BigDecimal(0.00));
				}
				sohRulesHeader.setDeleted(sohRule.getDeleted());
				sohRulesHeader.setUpdateDatetime(new Date());
				sohRulesHeader.setUpdateUser(sohRule.getUpdateUser());
				sohRulesHeader = sohRulesDao.saveOrUpdateSOHRulesHeader(sohRulesHeader);
			}
			BeanUtils.copyProperties(sohRule, sohRulesDto);
			if(sohRulesDto.getSohRulesHeaderDto() != null) {
				sohRulesDto.setLocationId(sohRulesDto.getSohRulesHeaderDto().getLocationId());
				sohRulesDto.setWorkState(sohRulesDto.getSohRulesHeaderDto().getWorkState());
			}
			return sohRulesDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<SOHRulesDto> getSOHRulesComboList() throws Exception {
		try {
			return sohRulesDao.getSOHRulesComboList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public String checkSOHInUse(Integer sohRuleId) throws Exception {
		try {
			return sohRulesDao.checkSOHInUse(sohRuleId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public String checkDuplicateSOH(Integer sohRuleId, Long locationId) throws Exception {
		try {
			return sohRulesDao.checkDuplicateSOH(sohRuleId, locationId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public String checkLocationExistInStateMinWage(String locationCode) throws Exception {
			return sohRulesDao.checkLocationExistInStateMinWage(locationCode);
	}
	
	
	public void setSohRulesDao(SOHRulesDao sohRulesDao) {
		this.sohRulesDao = sohRulesDao;
	}

}