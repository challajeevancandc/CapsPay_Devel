package com.capspay.service.setup.impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.setup.CostGroupDetailDao;
import com.capspay.dto.setup.CostCodeDto;
import com.capspay.dto.setup.CostGroupDetailDto;
import com.capspay.dto.setup.CostGroupOverHeadDto;
import com.capspay.model.setup.CostCode;
import com.capspay.model.setup.CostGroupDetail;
import com.capspay.model.setup.CostGroupOverHead;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.CostGroupDetailService;
import com.capspay.utils.ApplicationConstants;

/**
 * @author jgosala
 * 
 */
@Service(value = "costGroupDetailService")
@Transactional
public class CostGroupDetailServiceImpl extends
	ConcurrencyControllServiceUtility implements CostGroupDetailService {

    private static final Logger logger = LoggerFactory.getLogger(CostGroupDetailServiceImpl.class);

    @Autowired
    CostGroupDetailDao costGroupDetailDao;

    @Override
    public List<CostGroupDetailDto> getCostGroupCostCodeList(Integer eorId, Integer costGroupId, String tk1Value, Integer categoryTypeId) {
	String tk2Value = "%";
	String tk3Value = "%";
	String tk4Value = "%";
	String tk5Value = "%";
	if (tk1Value == null || tk1Value == ApplicationConstants.EMPTY_STRING) {
	    tk1Value = "%";
	}
	if (categoryTypeId == null) {
	    categoryTypeId = 0;
	}
	List<CostGroupDetailDto> costGroupDetailList = costGroupDetailDao.getCostGroupDetailList(eorId, costGroupId, tk1Value, categoryTypeId, tk2Value, tk3Value, tk4Value, tk5Value);
	logger.info("CostGroupDetailServiceImpl -> getCostGroupDetailList");
	return costGroupDetailList;
    }

    @Override
    public List<CostGroupOverHeadDto> getCostGroupOverHeadList(Integer costGroupId, Integer eorId, Integer categoryTypeId) {
	logger.info("CostGroupDetailServiceImpl -> getCostGroupOverHeadList");
	List<CostGroupOverHeadDto> costGroupOverHeadList = costGroupDetailDao.getCostGroupOverHeadList(costGroupId, eorId, categoryTypeId);
	return costGroupOverHeadList;
    }

    @Override
    public CostGroupOverHeadDto saveOrUpdateCostGroupOverHead(CostGroupOverHeadDto costGroupOverHeadDto) throws Exception {
	logger.info("CostGroupServiceImpl -> saveOrUpdateCostGroupOverHead");
	try {
	    CostGroupOverHead costGroupOverHead = new CostGroupOverHead();
	    // Concurrency Control
	    if (costGroupOverHeadDto.getCostGroupOverheadTypeId() != null && costGroupOverHeadDto.getCostGroupOverheadTypeId() > 0) {
		costGroupOverHead = getEntityById(CostGroupOverHead.class, costGroupOverHeadDto.getCostGroupOverheadTypeId());
		checkConcurrencyControl(costGroupOverHead.getUpdateCount(), costGroupOverHeadDto.getUpdateCount());
	    }
	    BeanUtils.copyProperties(costGroupOverHeadDto, costGroupOverHead);

	    // Save/Update/Delete CostGroupOverheadType
	    if (costGroupOverHead.getCostGroupOverheadTypeId() == null || costGroupOverHead.getCostGroupOverheadTypeId() <= 0) {
		costGroupOverHead.setCostGroupOverheadTypeId(null);
		costGroupOverHead.setUpdateCount(0);
	    } else {
		costGroupOverHead.setUpdateCount(costGroupOverHeadDto.getUpdateCount() + 1);
	    }
	    costGroupOverHead.setUpdateDatetime(new Date());
	    costGroupOverHead.setCategoryTypeId(costGroupOverHead.getCategoryTypeId() == null || costGroupOverHead.getCategoryTypeId() == 0 ? null : costGroupOverHead.getCategoryTypeId());
	    costGroupOverHead.setCostGroupId(costGroupOverHead.getCostGroupId() == null || costGroupOverHead.getCostGroupId() == 0 ? null : costGroupOverHead.getCostGroupId());
	    costGroupOverHead.setEorId(costGroupOverHead.getEorId() == null || costGroupOverHead.getEorId() == 0 ? null : costGroupOverHead.getEorId());
	    costGroupOverHead.setOverheadTypeId(costGroupOverHead.getOverheadTypeId() == null || costGroupOverHead.getOverheadTypeId() == 0  ? null : costGroupOverHead.getOverheadTypeId());
	    costGroupOverHead = this.costGroupDetailDao.saveOrUpdateCostGroupOverHead(costGroupOverHead);
	    BeanUtils.copyProperties(costGroupOverHead, costGroupOverHeadDto);
	    return costGroupOverHeadDto;
	} catch (Exception e) {
	    e.printStackTrace();
	    throw e;
	}
    }

    @Override
    public CostGroupDetailDto saveOrUpdateCostGroupDetail(CostGroupDetailDto costGroupDetailDto) throws Exception {
	logger.info("CostGroupServiceImpl -> saveOrUpdateCostGroupDetail");
	CostGroupDetail costGroupDetail = new CostGroupDetail();
	CostCodeDto costCodeDto = new CostCodeDto();
	try {
	    // Concurrency Control
	    if (costGroupDetailDto.getCostGroupDetailId() != null && costGroupDetailDto.getCostGroupDetailId() > 0) {
		costGroupDetail = getEntityById(CostGroupDetail.class, costGroupDetailDto.getCostGroupDetailId());
		checkConcurrencyControl(costGroupDetail.getUpdateCount(), costGroupDetailDto.getUpdateCount());
	    }
	    BeanUtils.copyProperties(costGroupDetailDto, costGroupDetail);

	    Integer costCodeId = 0;
	    if (costGroupDetail.getCostGroupDetailId() == null || costGroupDetail.getCostGroupDetailId() <= 0) {
		costCodeDto = costGroupDetailDao.checkCostCodeId(costGroupDetailDto.getEorId(), costGroupDetailDto.getTk1Value(), costGroupDetailDto.getAccountType());
		if (costCodeDto == null || costCodeDto.getCostCodeId() == 0) {
		    CostCode code = new CostCode();
		    code.setCostCodeId(null);
		    code.setEorId(costGroupDetailDto.getEorId() == null || costGroupDetailDto.getEorId() == 0 ? null : costGroupDetailDto.getEorId());
		    code.setTk1Value(costGroupDetailDto.getTk1Value());
		    code.setAccountType(costGroupDetailDto.getAccountType());
		    code.setDescription(costGroupDetailDto.getDescription());
		    code.setDeleted(0);
		    code.setUpdateCount(0);
		    code.setUpdateDatetime(new Date());
		    logger.info("CostGroupServiceImpl -> saveOrUpdateCostCode");
		    code = this.costGroupDetailDao.saveOrUpdateCostCode(code);
		    if (code.getCostCodeId() > 0) {
			costCodeId = code.getCostCodeId();
		    }
		} else {
		    costCodeId = costCodeDto.getCostCodeId();
		}
	    }
	    logger.info("CostGroupServiceImpl -> saveOrUpdateCostGroup");
	    Integer cnt = 0;

	    if (costGroupDetail.getCostGroupDetailId() == null || costGroupDetail.getCostGroupDetailId() <= 0) {
		costGroupDetail.setCostGroupDetailId(null);
		costGroupDetail.setUpdateCount(0);
		costGroupDetail.setCostCodeId(costCodeId);
		costGroupDetail.setUpdateDatetime(new Date());
		costGroupDetail.setCategoryTypeId(costGroupDetail.getCategoryTypeId() == null || costGroupDetail.getCategoryTypeId() == 0 ? null : costGroupDetail.getCategoryTypeId());
		cnt = costGroupDetailDao.checkCostGroupDetailAlternateKey(costGroupDetail.getCostCodeId(), costGroupDetail.getCostGroupId());
		if (cnt != 0 && costGroupDetail.getDeleted() == 0) {
		    costGroupDetailDto.setUpdateCount(-1);
		    return costGroupDetailDto;
		} else {
		    costGroupDetail = this.costGroupDetailDao.saveOrUpdateCostGroupDetail(costGroupDetail);
		    // BeanUtils.copyProperties(costGroupDetail,
		    // costGroupDetailDto);
		}
	    } else {
		costGroupDetail.setUpdateCount(costGroupDetailDto.getUpdateCount() + 1);
		costGroupDetail.setUpdateDatetime(new Date());
		costGroupDetail = this.costGroupDetailDao.saveOrUpdateCostGroupDetail(costGroupDetail);
		// BeanUtils.copyProperties(costGroupDetail,
		// costGroupDetailDto);
	    }
	    BeanUtils.copyProperties(costGroupDetail, costGroupDetailDto);
	    // }
	    return costGroupDetailDto;
	} catch (Exception e) {
	    e.printStackTrace();
	    throw e;
	}
    }

    public void setCostGroupDetailDao(CostGroupDetailDao costGroupDetailDao) {
	this.costGroupDetailDao = costGroupDetailDao;
    }
}
