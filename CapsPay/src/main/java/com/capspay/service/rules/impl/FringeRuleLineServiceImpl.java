package com.capspay.service.rules.impl;

import com.capspay.dao.common.CommonDao;
import com.capspay.dto.rules.FringeLineDetailWelfareDaysDto;
import com.capspay.model.rules.FringeLineDetailWelfareDays;
import com.capspay.utils.CommonUtil;
import java.util.Date;
import java.util.List;

import org.apache.commons.lang3.exception.ExceptionUtils;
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
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.DateUtil;

@Service (value = "fringeRuleLineService")
public class FringeRuleLineServiceImpl extends ConcurrencyControllServiceUtility implements FringeRuleLineService {

	private static final Logger logger = LoggerFactory.getLogger(FringeRuleLineServiceImpl.class);
	
	@Autowired
	FringeRuleLineDao fringeRuleLineDao;

	@Autowired
	CommonDao commonDao;
	
	@Override
	public List<FringeRuleLineDto> getFringeRuleLineList(Integer fringeRuleId) throws Exception {
		logger.info("FringeRuleLineServiceImpl -> getFringeRuleLineList "+fringeRuleId);
		try {
			return fringeRuleLineDao.getFringeRuleLineList(fringeRuleId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public FringeRuleLineDetailDto getFringeRuleLineDetails(final Integer fringeLineId, String effectiveDate) throws Exception {
		logger.info("FringeRuleLineServiceImpl -> getFringeRuleLineDetails "+fringeLineId);
		try {
			Date dbEffectiveDate = null;
			if (!StringUtils.isEmpty(effectiveDate)) {
				dbEffectiveDate = DateUtil.parseDate(effectiveDate);
			} else {
				dbEffectiveDate = new Date();
			}
			return fringeRuleLineDao.getFringeRuleLineDetails(fringeLineId, dbEffectiveDate);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public FringeRuleLineDto saveOrUpdateFringeRuleLine(FringeRuleLineDto fringeRuleLineDto) throws Exception {
		logger.info("FringeRuleLineServiceImpl -> saveOrUpdateFringeRuleLine "+"fringeRuleId "+fringeRuleLineDto.getFringeRuleId()+" fringeLineDetailId "+fringeRuleLineDto.getFringeLineDetailId());
		try {
			FringeRuleLine fringeRuleLine = new FringeRuleLine();
			if (fringeRuleLineDto.getFringeLineId() != null && fringeRuleLineDto.getFringeLineId() > 0) {
				fringeRuleLine = getEntityById(FringeRuleLine.class, fringeRuleLineDto.getFringeLineId());
				checkConcurrencyControl(fringeRuleLine.getUpdateCount(), fringeRuleLineDto.getUpdateCount());
			}
			if (fringeRuleLineDto.getIncludeExpense() == null) {
				fringeRuleLineDto.setIncludeExpense(0);
			}
			if (fringeRuleLineDto.getIncludeIdleDay() == null) {
				fringeRuleLineDto.setIncludeIdleDay(0);
			}
			if (fringeRuleLineDto.getIncludeLd() == null) {
				fringeRuleLineDto.setIncludeLd(0);
			}
			if (fringeRuleLineDto.getIncludeMp() == null) {
				fringeRuleLineDto.setIncludeMp(0);
			}
			if (fringeRuleLineDto.getIncludePf() == null) {
				fringeRuleLineDto.setIncludePf(0);
			}
			if (fringeRuleLineDto.getIncludeRv() == null) {
				fringeRuleLineDto.setIncludeRv(0);
			}
			if (fringeRuleLineDto.getIncludeTravelday() == null) {
				fringeRuleLineDto.setIncludeTravelday(0);
			}
			if (fringeRuleLineDto.getSentToAm() == null) {
				fringeRuleLineDto.setSentToAm(0);
			}
			if (fringeRuleLineDto.getDeleted() == null) {
				fringeRuleLineDto.setDeleted(0);
			}
			BeanUtils.copyProperties(fringeRuleLineDto, fringeRuleLine);
			if (fringeRuleLine.getFringeLineId() == null || fringeRuleLine.getFringeLineId() <= 0) {
				fringeRuleLine.setFringeLineId(null);
				fringeRuleLine.setUpdateCount(0);
			} else {
				fringeRuleLine.setUpdateCount(fringeRuleLineDto.getUpdateCount() + 1);
			}
			fringeRuleLine.setUpdateDatetime(new Date());
			
			fringeRuleLine = fringeRuleLineDao.saveOrUpdateFringeRuleLine(fringeRuleLine);
			BeanUtils.copyProperties(fringeRuleLine, fringeRuleLineDto);
			if (fringeRuleLineDto.getFringeRuleLineDetailDto() != null && !fringeRuleLineDto.getFringeRuleLineDetailDto().isEmpty()) {
				for (FringeRuleLineDetailDto fringeRuleLineDetailDto : fringeRuleLineDto.getFringeRuleLineDetailDto()) {
					FringeRuleLineDetail fringeRuleLineDetail = new FringeRuleLineDetail();
					if (fringeRuleLineDetailDto.getExpiryDate() == null || fringeRuleLineDetailDto.getExpiryDate().equals(ApplicationConstants.EMPTY_STRING)) {
						fringeRuleLineDetailDto.setExpiryDate(null);
					}
					BeanUtils.copyProperties(fringeRuleLineDetailDto, fringeRuleLineDetail);
					if (fringeRuleLineDetail.getFringeLineDetailId() == null || fringeRuleLineDetail.getFringeLineDetailId() <= 0) {
						fringeRuleLineDetail.setFringeLineDetailId(null);
						fringeRuleLineDetail.setUpdateCount(0);
					} else {
						fringeRuleLineDetail.setUpdateCount(fringeRuleLineDetail.getUpdateCount() + 1);
					}
					Integer fringeRuleLineDetailId = CommonUtil.nullCheck(fringeRuleLineDetail.getFringeLineDetailId()) != 0 ? fringeRuleLineDetail.getFringeLineDetailId() : CommonUtil.nullCheck(fringeRuleLineDetailDto.getCopyWelfareDaysWitheDetailId()) != 0 ?  fringeRuleLineDetailDto.getCopyWelfareDaysWitheDetailId() : 0;
					if(fringeRuleLineDetailId != 0 ){
						FringeRuleLineDetail fringeRuleLineDetailData;
						fringeRuleLineDetailData = getEntityById(FringeRuleLineDetail.class, fringeRuleLineDetailId);
						fringeRuleLineDetail.setFullShiftInHoursFrom(CommonUtil.nullCheck(fringeRuleLineDetailData.getFullShiftInHoursFrom()));
						fringeRuleLineDetail.setFullShiftInHoursUpto(CommonUtil.nullCheck(fringeRuleLineDetailData.getFullShiftInHoursUpto()));
						fringeRuleLineDetail.setPartialShiftInHoursUpto(CommonUtil.nullCheck(fringeRuleLineDetailData.getPartialShiftInHoursUpto()));
						fringeRuleLineDetail.setPartialShiftInHoursFrom(CommonUtil.nullCheck(fringeRuleLineDetailData.getPartialShiftInHoursFrom()));
					}
					fringeRuleLineDetail.setUpdateDatetime(new Date());
					fringeRuleLineDetail.setUpdateUser(fringeRuleLineDto.getUpdateUser());
					fringeRuleLineDetail.setDeleted(fringeRuleLineDto.getDeleted());
					fringeRuleLineDetail.setFringeLineId(fringeRuleLineDto.getFringeLineId());
					if (fringeRuleLineDetail.getVendorId() == null|| fringeRuleLineDetail.getVendorId() == 0) {
						fringeRuleLineDetail.setVendorId(null);
					}
					fringeRuleLineDetail.setIsShowOnCheckStub(CommonUtil.nullCheck(fringeRuleLineDto.getIsShowOnCheckStub()));
					fringeRuleLineDetail.setIsShift(CommonUtil.nullCheck(fringeRuleLineDto.getFringeRuleLineDetailDto().get(0).getIsShift()));
					fringeRuleLineDetail = this.fringeRuleLineDao.saveOrUpdateFringeRuleLineDetail(fringeRuleLineDetail);
// save welfare days
					List<FringeLineDetailWelfareDaysDto> fringeLineDetailWelfareDaysDto = this.fringeRuleLineDao.getFringeLineDetailWelfareDays(fringeRuleLineDetailId);
					FringeRuleLineDetailDto fringerulelinedetaildto = new FringeRuleLineDetailDto();
					BeanUtils.copyProperties(fringeRuleLineDetail, fringerulelinedetaildto);
					fringerulelinedetaildto.setCopyWelfareDaysWitheDetailId(fringeRuleLineDetailDto.getCopyWelfareDaysWitheDetailId());
					fringerulelinedetaildto.setFringeLineDetailWelfareDaysDto(fringeLineDetailWelfareDaysDto);
					this.saveOrUpdateWelfareDays(fringerulelinedetaildto);
					BeanUtils.copyProperties(fringeRuleLineDetail, fringeRuleLineDetailDto);
				}
			}
			return fringeRuleLineDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<RulesEffectiveDateComboDto> getOtRuleEffectiveDateList(final Integer fringeLineId) throws Exception {
		try {
			logger.info("FringeRuleLineServiceImpl -> getOtRuleEffectiveDateList "+fringeLineId);
			return fringeRuleLineDao.getFringeLineEffectiveDateList(fringeLineId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<FringeRuleLineDetailDto> getFringeRuleLineDetailList(Integer fringeLineId) throws Exception {
		logger.info("FringeRuleLineServiceImpl -> getFringeRuleLineDetailList "+fringeLineId);
		try {
			return fringeRuleLineDao.getFringeRuleLineDetailList(fringeLineId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<FringeRuleLineDto> getFringeRuleLines(Integer fringeRuleId) throws Exception {
		logger.info("FringeRuleLineServiceImpl -> getFringeRuleLines "+fringeRuleId);
		return fringeRuleLineDao.getFringeRuleLines(fringeRuleId);
	}

	@Override
	public List<FringeLineDetailWelfareDaysDto> getFringeLineDetailWelfareDays(Integer fringeLineDetailId) throws Exception {
		logger.info("FringeRuleLineServiceImpl -> getFringeLineDetailWelfareDays "+fringeLineDetailId);
		return fringeRuleLineDao.getFringeLineDetailWelfareDays(fringeLineDetailId);

	}

	@Override
	public FringeRuleLineDetailDto saveOrUpdateWelfareDays(FringeRuleLineDetailDto fringeRuleLineDetailDto) throws Exception {
		logger.info("FringeRuleLineServiceImpl -> saveOrUpdateWelfareDays "+fringeRuleLineDetailDto.getFringeLineDetailId());
		try{
			FringeRuleLineDetail fringeRuleLineDetail = new FringeRuleLineDetail();
			if (fringeRuleLineDetailDto.getFringeLineDetailId() != null && fringeRuleLineDetailDto.getFringeLineDetailId() != 0 && !( fringeRuleLineDetailDto.getCopyWelfareDaysWitheDetailId() != 0 && fringeRuleLineDetailDto.getCopyWelfareDaysWitheDetailId() != null)) {
				fringeRuleLineDetail = getEntityById(FringeRuleLineDetail.class, fringeRuleLineDetailDto.getFringeLineDetailId());
				//CommonUtil.checkConcurrencyControl(fringeRuleLineDetail.getUpdateCount(), fringeRuleLineDetailDto.getUpdateCount());
				fringeRuleLineDetail.setFullShiftInHoursFrom(fringeRuleLineDetailDto.getFullShiftInHoursFrom());
				fringeRuleLineDetail.setFullShiftInHoursUpto(fringeRuleLineDetailDto.getFullShiftInHoursUpto());
				fringeRuleLineDetail.setPartialShiftInHoursFrom(fringeRuleLineDetailDto.getPartialShiftInHoursFrom());
				fringeRuleLineDetail.setPartialShiftInHoursUpto(fringeRuleLineDetailDto.getPartialShiftInHoursUpto());
				this.fringeRuleLineDao.saveOrUpdateFringeRuleLineDetail(fringeRuleLineDetail);
			}
			List<FringeLineDetailWelfareDaysDto> fringeLineDetailWelfareDaysDto = fringeRuleLineDetailDto.getFringeLineDetailWelfareDaysDto();
			for(int i=0;i<fringeLineDetailWelfareDaysDto.size();i++){
				FringeLineDetailWelfareDays fringeLineDetailWelfareDays = new FringeLineDetailWelfareDays();
				if ((fringeLineDetailWelfareDaysDto.get(i).getFringeLineDetailWelfareDayId() == null || fringeLineDetailWelfareDaysDto.get(i).getFringeLineDetailWelfareDayId() <= 0) || (fringeRuleLineDetailDto.getCopyWelfareDaysWitheDetailId() !=0 && fringeRuleLineDetailDto.getCopyWelfareDaysWitheDetailId()  != null ) ) {
					fringeLineDetailWelfareDays.setCreatedBy(fringeLineDetailWelfareDaysDto.get(i).getUpdatedBy());
					fringeLineDetailWelfareDays.setIsDeleted(fringeLineDetailWelfareDaysDto.get(i).getIsDeleted());
					fringeLineDetailWelfareDays.setCreatedOn(new Date());
					fringeLineDetailWelfareDays.setUpdateCount(1);
				} else {
					fringeLineDetailWelfareDays = getEntityById(FringeLineDetailWelfareDays.class, fringeLineDetailWelfareDaysDto.get(i).getFringeLineDetailWelfareDayId());
					CommonUtil.checkConcurrencyControl(fringeLineDetailWelfareDays.getUpdateCount(), fringeLineDetailWelfareDaysDto.get(i).getUpdateCount());
					fringeLineDetailWelfareDays.setIsDeleted(fringeLineDetailWelfareDaysDto.get(i).getIsDeleted());
					fringeLineDetailWelfareDays.setUpdatedBy(fringeLineDetailWelfareDaysDto.get(i).getUpdatedBy());
					fringeLineDetailWelfareDays.setUpdatedOn(new Date());
					fringeLineDetailWelfareDays.setUpdateCount(fringeLineDetailWelfareDaysDto.get(i).getUpdateCount() + 1);
				}
				fringeLineDetailWelfareDays.setTotalFringe(fringeLineDetailWelfareDaysDto.get(i).getTotalFringe());
				fringeLineDetailWelfareDays.setFringeLineDetailId((fringeRuleLineDetailDto.getCopyWelfareDaysWitheDetailId() !=0 && fringeRuleLineDetailDto.getCopyWelfareDaysWitheDetailId()  != null ) ? fringeRuleLineDetailDto.getFringeLineDetailId() : fringeLineDetailWelfareDaysDto.get(0).getFringeLineDetailId());
				fringeLineDetailWelfareDays.setPartialShiftsInWeek(fringeLineDetailWelfareDaysDto.get(i).getTotalPartialShiftsInWeek());
				fringeRuleLineDao.saveOrUpdateFringeRuleLineWelfareDays(fringeLineDetailWelfareDays);
			}
		} catch(Exception e){
			commonDao.saveAPILog("saveOrUpdateWelfareDays", "Exception", ExceptionUtils.getStackTrace(e), null);
			throw e;
		}

		return fringeRuleLineDetailDto;
	}


	public void setFringeRuleLineDao(FringeRuleLineDao fringeRuleLineDao) {
		this.fringeRuleLineDao = fringeRuleLineDao;
	}


}
