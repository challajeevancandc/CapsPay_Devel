package com.capspay.controller.common;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.common.UserPreferencePageViewDto;
import com.capspay.service.common.UserPreferencePageViewService;

@RestController
public class UserPreferencePageViewController extends ErrorHandlingController {

    private static final Logger logger = LoggerFactory.getLogger(UserPreferencePageViewController.class);
    
    @Autowired
    UserPreferencePageViewService userPreferencePageViewService;
    
    @RequestMapping(value = "/userPreferencePageViewController/saveUserPreferenceGridColumnsView", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody UserPreferencePageViewDto saveUserPreferenceGridColumnsView(@RequestBody UserPreferencePageViewDto pageViewDto) throws Exception {
		logger.info("UserPreferencePageViewController -> saveUserPreferenceGridColumnsView");
		try {			
			pageViewDto = encodeClass(UserPreferencePageViewDto.class, pageViewDto);
			pageViewDto = this.userPreferencePageViewService.saveUserPreferenceGridColumnsView(pageViewDto);
			return pageViewDto;
		} catch (Exception e) {
			throw e;
		}
	}

    @RequestMapping(value = "/userPreferencePageViewController/getUserPreferenceGridColumnsView", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public UserPreferencePageViewDto getUserPreferenceGridColumnsView(Integer eorId, Integer updateUser, String pageViewType, Integer isDefault) throws Exception {
		logger.info("UserPreferencePageViewController -> getUserPreferenceGridColumnsView");
		pageViewType = escapeHtml(pageViewType);
		UserPreferencePageViewDto pageViewDto = new UserPreferencePageViewDto();
		try {
			pageViewDto = this.userPreferencePageViewService.getUserPreferenceGridColumnsView(eorId, updateUser, pageViewType, isDefault);
		} catch (Exception e) {
			throw e;
		}
		return pageViewDto;
	}
    
    @RequestMapping(value = "/userPreferencePageViewController/deleteUserPreferenceGridColumnsView", method = RequestMethod.POST,headers = "Accept=application/json")
	@ResponseBody
	public void deleteUserPreferenceGridColumnsView(Integer eorId, Integer updateUser, String pageViewType, Integer isDefault) throws Exception {
		logger.info("UserPreferencePageViewController -> deleteUserPreferenceGridColumnsView");
		try {
			this.userPreferencePageViewService.deleteUserPreferenceGridColumnsView(eorId, updateUser, pageViewType, isDefault);
		} catch (Exception e) {
			throw e;
		}
	}

	public void setUserPreferencePageViewService(UserPreferencePageViewService userPreferencePageViewService) {
		this.userPreferencePageViewService = userPreferencePageViewService;
	}
}