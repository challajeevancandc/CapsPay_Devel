package com.capspay.dao.common.impl;

import java.util.HashMap;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.common.UserPreferencePageViewDao;
import com.capspay.dto.common.UserPreferencePageViewDto;
import com.capspay.model.common.UserPreferencePageView;

@Repository
public class UserPreferencePageViewDaoImpl implements UserPreferencePageViewDao {

    private static final Logger logger = LoggerFactory.getLogger(UserPreferencePageViewDaoImpl.class);

    @PersistenceContext
    private EntityManager entityManager;

    @Autowired
    private SqlSessionTemplate sessionTemplate;
        
    @Override
    public UserPreferencePageView saveUserPreferenceGridColumnsView(UserPreferencePageView pageView) {
		logger.info("UserPreferencePageViewDaoImpl -> saveUserPreferenceGridColumnsView");
		pageView = entityManager.merge(pageView);
		return pageView;
	}
    
    @Override
    public UserPreferencePageViewDto getUserPreferenceGridColumnsView(Integer eorId, Integer updateUser, String pageViewType, Integer isDefault) {
		logger.info("UserPreferencePageViewDaoImpl -> getUserPreferenceGridColumnsView");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("updateUser", updateUser);
		params.put("pageViewType", pageViewType);
		params.put("isDefault", isDefault);
		UserPreferencePageViewDto pageViewDto = sessionTemplate.selectOne("userPreferencePageViewSqlMap.getUserPreferenceGridColumnsView", params);
		return pageViewDto;
	}
    
    @Override
    public void deleteUserPreferenceGridColumnsView(Integer eorId, Integer updateUser, String pageViewType, Integer isDefault) {
		logger.info("UserPreferencePageViewDaoImpl -> deleteUserPreferenceGridColumnsView");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("updateUser", updateUser);
		params.put("isDefault", isDefault);
		params.put("pageViewType", pageViewType);
		sessionTemplate.update("userPreferencePageViewSqlMap.deleteUserPreferenceGridColumnsView", params);
	}
}