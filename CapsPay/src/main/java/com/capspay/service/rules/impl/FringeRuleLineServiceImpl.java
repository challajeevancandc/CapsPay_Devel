package com.capspay.service.rules.impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import com.capspay.dao.rules.FringeRuleLineDao;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.FringeRuleLineDetailDto;
import com.capspay.dto.rules.FringeRuleLineDto;
import com.capspay.model.rules.FringeRuleLine;
import com.capspay.model.rules.FringeRuleLineDetail;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.rules.FringeRuleLineService;
import com.capspay.utils.DateUtil;

@Service (value = "fringeRuleLineService")
public class FringeRuleLineServiceImpl extends ConcurrencyControllServiceUtility implements FringeRuleLineService {

	private static final Logger logger = LoggerFactory.getLogger(FringeRuleLineServiceImpl.class);
	
	@Autowired
	FringeRuleLineDao fringeRuleLineDao;
	
	@Override
	public List<FringeRuleLineDto> getFringeRuleLineList(Integer fringeRuleId) throws Exception {
		logger.info("FringeRuleLineServiceImpl -> getFringeRuleLineList");
		try {
			return fringeRuleLineDao.getFringeRuleLineList(fringeRuleId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public FringeRuleLineDetailDto getFringeRuleLineDetails(final Integer fringeLineId, String effectiveDate) throws Exception {
		logger.info("FringeRuleLineServiceImpl -> getFringeRuleLineDetails");
		try {
			Date dbEffectiveDate = null;
			if (!StringUtils.isEmpty(effectiveDate)) {
				dbEffectiveDate = DateUtil.parseDate(effectiveDate);
			} else {
				dbEffectiveDate = new Date();
			}
			return fringeRuleLineDao.getFringeRuleLineDetails(fringeLineId, dbEffectiveDate);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public FringeRuleLineDto saveOrUpdateFringeRuleLine(FringeRuleLineDto fringeRuleLineDto) throws Exception {
		logger.info("FringeRuleLineServiceImpl -> saveOrUpdateFringeRuleLine");
		try {
			FringeRuleLine fringeRuleLine = new FringeRuleLine();
			if (fringeRuleLineDto.getFringeLineId() != null && fringeRuleLineDto.getFringeLineId() > 0) {
				fringeRuleLine = (FringeRuleLine) getEntityById(FringeRuleLine.class, fringeRuleLineDto.getFringeLineId());
				checkConcurrencyControl(fringeRuleLine.getUpdateCount(), fringeRuleLineDto.getUpdateCount());
			}
			BeanUtils.copyProperties(fringeRuleLineDto, fringeRuleLine);
			if (fringeRuleLineDto.getFringeLineId() == null || fringeRuleLineDto.getFringeLineId() <= 0) {
				fringeRuleLine.setFringeLineId(null);
				fringeRuleLine.setUpdateCount(0);
			} else {
				fringeRuleLine.setUpdateCount(fringeRuleLineDto.getUpdateCount() + 1);
			}
			fringeRuleLine.setUpdateDatetime(new Date());
			if (fringeRuleLineDto.getIncludeExpense() == null) {
				fringeRuleLine.setIncludeExpense(0);
			}
			if (fringeRuleLineDto.getIncludeIdleDay() == null) {
				fringeRuleLine.setIncludeIdleDay(0);
			}
			if (fringeRuleLineDto.getIncludeLd() == null) {
				fringeRuleLine.setIncludeLd(0);
			}
			if (fringeRuleLineDto.getIncludeMp() == null) {
				fringeRuleLine.setIncludeMp(0);
			}
			if (fringeRuleLineDto.getIncludePf() == null) {
				fringeRuleLine.setIncludePf(0);
			}
			if (fringeRuleLineDto.getIncludeRv() == null) {
				fringeRuleLine.setIncludeRv(0);
			}
			if (fringeRuleLineDto.getIncludeTravelday() == null) {
				fringeRuleLine.setIncludeTravelday(0);
			}
			if (fringeRuleLineDto.getSentToAm() == null) {
				fringeRuleLine.setSentToAm(0);
			}
			if (fringeRuleLineDto.getDeleted() == null) {
				fringeRuleLine.setDeleted(0);
			}
			fringeRuleLine = fringeRuleLineDao.saveOrUpdateFringeRuleLine(fringeRuleLine);
			
			if (fringeRuleLineDto.getFringeRuleLineDetailDto() != null && !fringeRuleLineDto.getFringeRuleLineDetailDto().isEmpty()) {
				for (FringeRuleLineDetailDto fringeRuleLineDetailDto : fringeRuleLineDto.getFringeRuleLineDetailDto()) {
					FringeRuleLineDetail fringeRuleLineDetail = new FringeRuleLineDetail();
					BeanUtils.copyProperties(fringeRuleLineDetailDto, fringeRuleLineDetail);
					if (fringeRuleLineDetail.getFringeLineDetailId() == null || fringeRuleLineDetail.getFringeLineDetailId() <= 0) {
						fringeRuleLineDetail.setFringeLineDetailId(null);
						fringeRuleLineDetail.setUpdateCount(0);
					} else {
						fringeRuleLineDetail.setUpdateCount(fringeRuleLineDetail.getUpdateCount() + 1);
					}
					fringeRuleLineDetail.setUpdateDatetime(new Date());
					fringeRuleLineDetail.setUpdateUser(fringeRuleLine.getUpdateUser());
					fringeRuleLineDetail.setDeleted(fringeRuleLine.getDeleted());
					fringeRuleLineDetail.setFringeLineId(fringeRuleLine.getFringeLineId());
					fringeRuleLineDetail = this.fringeRuleLineDao.saveOrUpdateFringeRuleLineDetail(fringeRuleLineDetail);
				}
			}
			BeanUtils.copyProperties(fringeRuleLine, fringeRuleLineDto);
			return fringeRuleLineDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public List<RulesEffectiveDateComboDto> getOtRuleEffectiveDateList(final Integer fringeLineId) throws Exception {
		try {
			logger.info("FringeRuleLineServiceImpl -> getOtRuleEffectiveDateList");
			return fringeRuleLineDao.getFringeLineEffectiveDateList(fringeLineId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	public void setFringeRuleLineDao(FringeRuleLineDao fringeRuleLineDao) {
		this.fringeRuleLineDao = fringeRuleLineDao;
	}

}
