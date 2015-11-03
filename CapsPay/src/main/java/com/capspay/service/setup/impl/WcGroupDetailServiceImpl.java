package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.setup.WcGroupDetailDao;
import com.capspay.dto.setup.WcGroupDetailDto;
import com.capspay.model.setup.WcCode;
import com.capspay.model.setup.WcGroupDetail;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.WcGroupDetailService;

@Service(value = "wcGroupDetailService")
@Transactional
public class WcGroupDetailServiceImpl extends ConcurrencyControllServiceUtility implements WcGroupDetailService {
	
	private static final Logger logger = LoggerFactory.getLogger(WcGroupDetailServiceImpl.class);
	
	@Autowired
	WcGroupDetailDao wcGroupDetailDao;
	
	/**
	 * get all WcGroupDetail values from database and assign it to list of
	 * WcGroupDetail dtos.
	 */

	@Override
	public List<WcGroupDetailDto> getWcGroupDetailList(Long wcGroupId, String state) throws Exception {
		logger.info("WcGroupDetailServiceImpl -> getWcGroupDetailList");
		try {
			List<WcGroupDetail> wcGroupDetailList = wcGroupDetailDao.getWcGroupDetailList(wcGroupId, state);
			List<WcGroupDetailDto> wcGroupDetailDtoList = new ArrayList<WcGroupDetailDto>();
			for (WcGroupDetail wcGroupDetail : wcGroupDetailList) {
				WcGroupDetailDto wcGroupDetailDto = new WcGroupDetailDto();
				BeanUtils.copyProperties(wcGroupDetail, wcGroupDetailDto);
				
				WcCode wcCode = wcGroupDetail.getWcCodeObj();
				wcGroupDetailDto.setWcCodeId(wcCode.getWcCodeId());
				wcGroupDetailDto.setWcCode(wcCode.getWcCode());
				wcGroupDetailDtoList.add(wcGroupDetailDto);
			}
			return wcGroupDetailDtoList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	/**
	 * adding/updating/deleting  WcGroupDetail values to database.
	 */

	@Override
	public WcGroupDetailDto saveOrUpateWcGroupDetail(WcGroupDetailDto wcGroupDetailDto) throws Exception {
		logger.info("WcGroupDetailServiceImpl -> saveOrUpateWcGroupDetail");		

		try {
			WcGroupDetail wcGroupDetail = new WcGroupDetail();
			if (wcGroupDetailDto.getWcGroupDetailId() != null && wcGroupDetailDto.getWcGroupDetailId() > 0) {
				wcGroupDetail = getEntityById(WcGroupDetail.class,wcGroupDetailDto.getWcGroupDetailId());
				checkConcurrencyControl(wcGroupDetail.getUpdateCount(),wcGroupDetailDto.getUpdateCount());
			}
			BeanUtils.copyProperties(wcGroupDetailDto, wcGroupDetail);
			
			if(wcGroupDetail.getWcGroupDetailId() == null || wcGroupDetail.getWcGroupDetailId() <= 0) {
				wcGroupDetail.setWcGroupDetailId(null);
				wcGroupDetail.setUpdateCount(0);
			}else{
				wcGroupDetail.setUpdateCount(wcGroupDetailDto.getUpdateCount()+1);
			}
			wcGroupDetail.setUpdateDatetime(new Date());
			wcGroupDetail = this.wcGroupDetailDao.saveOrUpateWcGroupDetail(wcGroupDetail);
			BeanUtils.copyProperties(wcGroupDetail, wcGroupDetailDto);
			if(wcGroupDetailDto.getDeleted() != 1){
				WcCode wcCode = this.wcGroupDetailDao.getWcCodeById(wcGroupDetail.getWcCodeId());
				wcGroupDetailDto.setWcCodeId(wcCode.getWcCodeId());
				wcGroupDetailDto.setWcCode(wcCode.getWcCode());
			}
			return wcGroupDetailDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	public void setWcGroupDetailDao(WcGroupDetailDao wcGroupDetailDao) {
		this.wcGroupDetailDao = wcGroupDetailDao;
	}

}
