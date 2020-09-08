package com.capspay.service.common;

import com.capspay.dto.common.UserPreferencePageViewDto;

public interface UserPreferencePageViewService {

	public UserPreferencePageViewDto saveUserPreferenceGridColumnsView(UserPreferencePageViewDto pageView) throws Exception;
	
	public UserPreferencePageViewDto getUserPreferenceGridColumnsView(Integer eorId, Integer updateUser, String pageViewType, Integer isDefault) throws Exception;
	
	public void deleteUserPreferenceGridColumnsView(Integer eorId, Integer updateUser, String pageViewType, Integer isDefault) throws Exception;
}