package com.capspay.controller.setup;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.setup.DiskFormatDto;
import com.capspay.service.setup.DiskFormatService;

/**
 * 
 * @author svangara
 * 
 */

@RestController
public class DiskFormatController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(DiskFormatController.class);

	@Autowired
	private DiskFormatService diskFormatService;

	@RequestMapping(value = "/diskFormatController/getDiskFormatList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<DiskFormatDto> getDiskFormatList() throws Exception {
		logger.info("DiskFormatController -> getDiskFormatList");
		List<DiskFormatDto> diskFormatDtos = diskFormatService.getDiskFormatList();
		return diskFormatDtos;
	}

	@RequestMapping(value = "/diskFormatController/saveOrUpdateDiskFormat", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	DiskFormatDto saveOrUpdateDiskFormat(@RequestBody DiskFormatDto diskFormatDto) throws Exception {
		logger.info("DiskFormatController -> saveOrUpdateDiskFormat");
		try {
			diskFormatDto = encodeClass(DiskFormatDto.class, diskFormatDto);
			diskFormatDto = this.diskFormatService.saveOrUpdateDiskFormat(diskFormatDto);
			return diskFormatDto;
		} catch (Exception e) {
			throw e;
		}
	}
	

	@RequestMapping(value = "/diskFormatController/getDiskFormatComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<DiskFormatDto> getDiskFormatComboList() throws Exception {
		logger.info("DiskFormatController -> getDiskFormatComboList");
		List<DiskFormatDto> diskFormatList = new ArrayList<DiskFormatDto>();
		try {
			diskFormatList = this.diskFormatService.getDiskFormatComboList();
		} catch (Exception e) {
			throw e;
		}
		return diskFormatList;		
	}

	public void setDiskFormatService(DiskFormatService diskFormatService) {
		this.diskFormatService = diskFormatService;
	}

}
