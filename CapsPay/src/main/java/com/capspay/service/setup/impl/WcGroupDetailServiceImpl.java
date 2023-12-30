package com.capspay.service.setup.impl;

import java.util.Date;
import java.util.List;

import com.capspay.dao.common.CommonDao;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.*;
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

	@Autowired
	CommonDao commonDao;

	@Override
	public List<WcGroupDetailDto> getWcGroupDetailList(Integer wcGroupId, String state) throws Exception {
		logger.info("WcGroupDetailServiceImpl -> getWcGroupDetailList");
		try {
			List<WcGroupDetailDto> wcGroupDetailList = wcGroupDetailDao.getWcGroupDetailList(wcGroupId, state);
			return wcGroupDetailList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public WcGroupDetailDto saveOrUpateWcGroupDetail(WcGroupDetailDto wcGroupDetailDto) throws Exception {
		logger.info("WcGroupDetailServiceImpl -> saveOrUpateWcGroupDetail");

		try {
			WcGroupDetail wcGroupDetail = new WcGroupDetail();
			
			//Concurrency Control
			if (wcGroupDetailDto.getWcGroupDetailId() != null && wcGroupDetailDto.getWcGroupDetailId() > 0) {
				wcGroupDetail = getEntityById(WcGroupDetail.class, wcGroupDetailDto.getWcGroupDetailId());
				checkConcurrencyControl(wcGroupDetail.getUpdateCount(), wcGroupDetailDto.getUpdateCount());
			}
			BeanUtils.copyProperties(wcGroupDetailDto, wcGroupDetail);

			//Save/Update/Delete 
			if (wcGroupDetail.getWcGroupDetailId() == null 	|| wcGroupDetail.getWcGroupDetailId() <= 0) {
				wcGroupDetail.setWcGroupDetailId(null);
				wcGroupDetail.setUpdateCount(0);
			} else {
				wcGroupDetail.setUpdateCount(wcGroupDetailDto.getUpdateCount() + 1);
			}
			wcGroupDetail.setUpdateDatetime(new Date());
			wcGroupDetail.setWcGroupId(wcGroupDetailDto.getWcGroupId() == null || wcGroupDetailDto.getWcGroupId() == 0 ? null : wcGroupDetailDto.getWcGroupId());
			wcGroupDetail = this.wcGroupDetailDao.saveOrUpateWcGroupDetail(wcGroupDetail);
			BeanUtils.copyProperties(wcGroupDetail, wcGroupDetailDto);
			
			//Read WC Group detail by Id
			if (wcGroupDetailDto.getDeleted() != 1) {
				WcCode wcCode = this.wcGroupDetailDao.getWcCodeById(wcGroupDetail.getWcCodeId());
				wcGroupDetailDto.setWcCodeId(wcCode.getWcCodeId());
				wcGroupDetailDto.setWcCode(wcCode.getWcCode());
			}
			return wcGroupDetailDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<WcGroupDetailDto> getWcGroupDetailExportList(Integer wcGroupId) throws Exception {
		logger.info("WcGroupDetailServiceImpl -> getWcGroupDetailExportList");
		return wcGroupDetailDao.getWcGroupDetailExportList(wcGroupId);
	}
	
	@Override
	public void saveOrUpdateImportedWcGroupDetails(List<WcGroupDetailDto> wcGroupDetailList) throws Exception {
		logger.info("WcGroupDetailServiceImpl -> saveOrUpdateImportedWcGroupDetails");
		String methodName = "saveOrUpdateImportedWcGroupDetails";
		
		if (wcGroupDetailList != null && !wcGroupDetailList.isEmpty()) {

			for (WcGroupDetailDto wcGroupDetailImport : wcGroupDetailList) {
				WcGroupDetail wcGroupDetail = new WcGroupDetail();
				//get Existing wc code Id
//				logger.info("wcCode : "+wcGroupDetailImport.getWcCode());
				commonDao.saveAPILog(methodName,"","wcCode : "+wcGroupDetailImport.getWcCode(),"");
				Integer wcCodeId = wcGroupDetailDao.getWcGroupDetails(wcGroupDetailImport.getWcCode());
				
				if (wcCodeId != null) {
//					logger.info("wcCodeId : "+wcCodeId);
					commonDao.saveAPILog(methodName,"","wcCodeId : "+wcCodeId,"");
					wcGroupDetailImport.setWcCodeId(wcCodeId);
				} 
				
				BeanUtils.copyProperties(wcGroupDetailImport, wcGroupDetail);
				wcGroupDetail.setImportDatetime(new Date());
				wcGroupDetail.setUpdateDatetime(new Date());
				wcGroupDetail.setUpdateCount(0);
//				logger.info("about to Save : "+wcGroupDetail.getWcCodeId());
				commonDao.saveAPILog(methodName,"","about to save : "+wcGroupDetail.getWcCodeId(),"");
				wcGroupDetailDao.saveOrUpateWcGroupDetail(wcGroupDetail);
//				logger.info("save completed : "+wcGroupDetail.getWcCodeId());
				commonDao.saveAPILog(methodName,"","save completed : "+wcGroupDetail.getWcCodeId(),"");
			}
		}
	}

	public void setWcGroupDetailDao(WcGroupDetailDao wcGroupDetailDao) {
		this.wcGroupDetailDao = wcGroupDetailDao;
	}


}
