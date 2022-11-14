package com.capspay.service.setup.impl;

import java.util.Date;
import java.util.List;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.setup.CostCodeDao;
import com.capspay.dao.setup.CostGroupDetailDao;
import com.capspay.dto.combo.CategoryTypeComboDto;
import com.capspay.dto.combo.CostCodeComboDto;
import com.capspay.dto.setup.CostCodeDto;
import com.capspay.dto.setup.CostCodeExportDataVO;
import com.capspay.dto.setup.CostGroupDetailDto;
import com.capspay.dto.setup.CostGroupOverHeadDto;
import com.capspay.dto.setup.OverheadExportDataVO;
import com.capspay.model.setup.CostCode;
import com.capspay.model.setup.CostGroupDetail;
import com.capspay.model.setup.CostGroupOverHead;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.CostGroupDetailService;
import com.capspay.utils.ApplicationConstants;
import com.fasterxml.jackson.databind.ObjectMapper;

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

	@Autowired
	CostCodeDao costCodeDao;

	@Override
	public List<CostGroupDetailDto> getCostGroupCostCodeList(Integer eorId, Integer costGroupId, String tk1Value, Integer categoryTypeId) {
		String tk2Value = "%";
		String tk3Value = "%";
		String tk4Value = "%";
		String tk5Value = "%";
		if (tk1Value == null || tk1Value.equals(ApplicationConstants.EMPTY_STRING)) {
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
			if (costGroupOverHead.getCategoryTypeId() == null || costGroupOverHead.getCategoryTypeId() == 0) {
				costGroupOverHead.setCategoryTypeId(null);
			}
			if (costGroupOverHead.getCostGroupId() == null || costGroupOverHead.getCostGroupId() == 0) {
				costGroupOverHead.setCostGroupId(null);
			}
			if (costGroupOverHead.getEorId() == null || costGroupOverHead.getEorId() == 0) {
				costGroupOverHead.setEorId(null);
			}
			if (costGroupOverHead.getOverheadTypeId() == null || costGroupOverHead.getOverheadTypeId() == 0) {
				costGroupOverHead.setOverheadTypeId(null);
			}
			costGroupOverHead.setUpdateDatetime(new Date());
			costGroupOverHead = this.costGroupDetailDao.saveOrUpdateCostGroupOverHead(costGroupOverHead);
			BeanUtils.copyProperties(costGroupOverHead, costGroupOverHeadDto);
			return costGroupOverHeadDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public CostGroupDetailDto saveOrUpdateCostGroupDetail(CostGroupDetailDto costGroupDetailDto) throws Exception {
		logger.info("CostGroupServiceImpl -> saveOrUpdateCostGroupDetail");
		CostGroupDetail costGroupDetail = new CostGroupDetail();
		CostCodeDto costCodeDto = new CostCodeDto();
		ObjectMapper mapper = new ObjectMapper();
		try {
			// Concurrency Control
			if (costGroupDetailDto.getCostGroupDetailId() != null && costGroupDetailDto.getCostGroupDetailId() > 0  ) {
				costGroupDetail = getEntityById(CostGroupDetail.class, costGroupDetailDto.getCostGroupDetailId());
				if(costGroupDetailDto.getMessage() != null && costGroupDetailDto.getMessage().equals("file")) {
					logger.debug("Data coming from file");
				} else {
					checkConcurrencyControl(costGroupDetail.getUpdateCount(), costGroupDetailDto.getUpdateCount());
				}
			}
			BeanUtils.copyProperties(costGroupDetailDto, costGroupDetail);

			Integer costCodeId = 0;
			if (costGroupDetail.getCostGroupDetailId() == null || costGroupDetail.getCostGroupDetailId() <= 0) {
				costCodeDto = costGroupDetailDao.checkCostCodeId(costGroupDetailDto.getEorId(), costGroupDetailDto.getTk1Value(), costGroupDetailDto.getAccountType());
				if (costCodeDto == null || costCodeDto.getCostCodeId() == 0) {
					CostCode code = new CostCode();
					code.setCostCodeId(null);
					if (costGroupDetailDto.getEorId() == null || costGroupDetailDto.getEorId() == 0) {
						code.setEorId(null);
					}
					code.setEorId(costGroupDetailDto.getEorId());
					code.setTk1Value(costGroupDetailDto.getTk1Value());
					code.setAccountType(costGroupDetailDto.getAccountType());
					code.setDescription(costGroupDetailDto.getDescription());
					code.setDeleted(0);
					code.setUpdateCount(0);
					code.setUpdateDatetime(new Date());
					logger.debug("CostGroupServiceImpl -> saveOrUpdateCostCode");

					System.out.println(mapper.writeValueAsString(code));
					code = this.costGroupDetailDao.saveOrUpdateCostCode(code);
					if (code.getCostCodeId() > 0) {
						costCodeId = code.getCostCodeId();
					}
				} else {
					costCodeId = costCodeDto.getCostCodeId();
				}
			}
			logger.debug("CostGroupServiceImpl -> saveOrUpdateCostGroup");
			Integer cnt = 0;

			if (costGroupDetail.getCostGroupDetailId() == null || costGroupDetail.getCostGroupDetailId() <= 0) {
				costGroupDetail.setCostGroupDetailId(null);
				costGroupDetail.setUpdateCount(0);
				costGroupDetail.setCostCodeId(costCodeId);
				costGroupDetail.setUpdateDatetime(new Date());
				if (costGroupDetail.getCategoryTypeId() == null || costGroupDetail.getCategoryTypeId() == 0) {
					costGroupDetail.setCategoryTypeId(null);
				}
				cnt = costGroupDetailDao.checkCostGroupDetailAlternateKey(costGroupDetail.getCostCodeId(), costGroupDetail.getCostGroupId());
				if (cnt != 0 && costGroupDetail.getDeleted() == 0) {
					costGroupDetailDto.setUpdateCount(-1);
					return costGroupDetailDto;
				} else {
					System.out.println(mapper.writeValueAsString(costGroupDetail));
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
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setCostGroupDetailDao(CostGroupDetailDao costGroupDetailDao) {
		this.costGroupDetailDao = costGroupDetailDao;
	}

	@Override
	public List<CostCodeExportDataVO> getCostGroupCostCodeExportData(Integer eorId, Integer costGroupId, String tk1Value,
			Integer categoryTypeId) throws Exception {
		return costGroupDetailDao.getCostGroupCostCodeExportData( eorId,  costGroupId,  tk1Value,categoryTypeId);
	}

	@Override
	public CostCodeComboDto getCostCodeComboListByTKValueAndCatType(String tk1Value, String accountType, String desc, Integer eorId, Integer costGroupId) throws Exception {
		return costCodeDao.getCostCodeComboListByTKValueAndCatType(tk1Value, accountType, desc, eorId, costGroupId);
	}

	@Override
	public Map<String, Integer> getOverheadTypeData(Integer eorId) throws Exception {
		return costGroupDetailDao.getOverheadTypeData(eorId);
	}

	@Override
	public List<OverheadExportDataVO> getOverheadExportData(Integer eorId, Integer costGroupId, String tk1Value,
			Integer categoryTypeId) throws Exception {
		return costGroupDetailDao.getOverheadExportData( eorId,  costGroupId,  tk1Value,categoryTypeId);
	}

	@Override
	public List<CategoryTypeComboDto> fetchAllCostCodeDetails(Integer eorId) throws Exception {
		return costCodeDao.fetchAllCostCodeDetails(eorId);
	}
	public String deleteCostGroupDetails(List<CostGroupDetailDto> costGroupDetailDto) {
		logger.info("CostGroupServiceImpl -> deleteCostGroupDetails");
		try {
		this.costGroupDetailDao.deleteCostGroupDetails(costGroupDetailDto);
		return ApplicationConstants.RECORDS_DELETED;
		}
		catch(Exception e) {
			throw e;
		}
	}
	public String deleteCostGroupOverheadType(List<CostGroupOverHeadDto> costGroupOverHeadDto) {
		logger.info("CostGroupServiceImpl -> deleteCostGroupOverheadType");
		try {
		this.costGroupDetailDao.deleteCostGroupOverheadType(costGroupOverHeadDto);
		return ApplicationConstants.RECORDS_DELETED;
		}
		catch(Exception e) {
			throw e;
		}
	}
}
