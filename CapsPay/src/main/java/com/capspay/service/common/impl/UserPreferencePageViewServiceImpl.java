package com.capspay.service.common.impl;

import java.util.Date;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.common.UserPreferencePageViewDao;
import com.capspay.dto.common.UserPreferencePageViewDto;
import com.capspay.model.common.UserPreferencePageView;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.common.UserPreferencePageViewService;

@Service(value = "userPreferencePageViewService")
@Transactional
public class UserPreferencePageViewServiceImpl extends ConcurrencyControllServiceUtility implements UserPreferencePageViewService {

    private static final Logger logger = LoggerFactory.getLogger(UserPreferencePageViewServiceImpl.class);

    @Autowired
    UserPreferencePageViewDao userPreferencePageViewDao;
    
    @Override
    public UserPreferencePageViewDto saveUserPreferenceGridColumnsView(UserPreferencePageViewDto pageViewDto) throws Exception {
		logger.info("UserPreferencePageViewImpl -> saveUserPreferenceGridColumnsView");
		try {
			UserPreferencePageView pageView = new UserPreferencePageView();
			//Concurrency Control
			if (pageViewDto.getUserPreferencePageViewId() != null && pageViewDto.getUserPreferencePageViewId() > 0) {
				pageView = getEntityById(UserPreferencePageView.class, pageViewDto.getUserPreferencePageViewId());
				checkConcurrencyControl(pageView.getUpdateCount(), pageViewDto.getUpdateCount());
			}
			
			BeanUtils.copyProperties(pageViewDto, pageView);
			//Save/Update
			if (pageView.getUserPreferencePageViewId() == null || pageView.getUserPreferencePageViewId() <= 0) {
				pageView.setUserPreferencePageViewId(null);
				pageView.setUpdateCount(0);
			} else {
				pageView.setUpdateCount(pageViewDto.getUpdateCount() + 1);
			}
			pageView.setUpdateDatetime(new Date());
			pageView = this.userPreferencePageViewDao.saveUserPreferenceGridColumnsView(pageView);
			BeanUtils.copyProperties(pageView, pageViewDto);			
			return pageViewDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
    
    @Override
    public UserPreferencePageViewDto getUserPreferenceGridColumnsView(Integer eorId, Integer updateUser, String pageViewType, Integer isDefault) throws Exception {
		logger.info("UserPreferencePageViewImpl -> getUserPreferenceGridColumnsView");
		try {
			UserPreferencePageViewDto pageViewDto = this.userPreferencePageViewDao.getUserPreferenceGridColumnsView(eorId, updateUser, pageViewType, isDefault);
			return pageViewDto;
		} catch (Exception e) {
			throw e;
		}
	}
    
    @Override
    public void deleteUserPreferenceGridColumnsView(Integer eorId, Integer updateUser, String pageViewType, Integer isDefault) throws Exception {
		logger.info("UserPreferencePageViewImpl -> deleteUserPreferenceGridColumnsView");
		try {
			this.userPreferencePageViewDao.deleteUserPreferenceGridColumnsView(eorId, updateUser, pageViewType, isDefault);
		} catch (Exception e) {
			throw e;
		}
	}

	public void setUserPreferencePageViewDao(UserPreferencePageViewDao userPreferencePageViewDao) {
		this.userPreferencePageViewDao = userPreferencePageViewDao;
	}
}