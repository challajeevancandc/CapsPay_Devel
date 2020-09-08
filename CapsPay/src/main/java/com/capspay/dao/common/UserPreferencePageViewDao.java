package com.capspay.dao.common;

import com.capspay.dto.common.UserPreferencePageViewDto;
import com.capspay.model.common.UserPreferencePageView;

public interface UserPreferencePageViewDao {
    
    public UserPreferencePageView saveUserPreferenceGridColumnsView(UserPreferencePageView pageView);
    
    public UserPreferencePageViewDto getUserPreferenceGridColumnsView(Integer eorId, Integer updateUser, String pageViewType, Integer isDefault);
    
    public void deleteUserPreferenceGridColumnsView(Integer eorId, Integer updateUser, String pageViewType, Integer isDefault);
}