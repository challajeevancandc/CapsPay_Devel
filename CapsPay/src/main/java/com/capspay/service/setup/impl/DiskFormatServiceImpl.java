package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.DiskFormatDao;
import com.capspay.dto.setup.DiskFormatDto;
import com.capspay.model.setup.DiskFormat;
import com.capspay.service.setup.DiskFormatService;

/**
 * This service class performs CRUD operation for the ax_disk_format(setup
 * DiskFormat) table
 * 
 * @author svangara
 * 
 */
@Service(value = "diskFormatService")
@Transactional
public class DiskFormatServiceImpl implements DiskFormatService {
	private static final Logger logger = LoggerFactory.getLogger(DiskFormatServiceImpl.class);

	@Autowired
	DiskFormatDao diskFormatDao;

	/**
	 * get all DiskFormat values from database and assign it to list of
	 * DiskFormat dtos.
	 */
	@Override
	public List<DiskFormatDto> getDiskFormatList() {
		List<DiskFormat> diskFormatList = diskFormatDao.getDiskFormatList();
		logger.info("DiskFormatServiceImpl -> getDiskFormatList");
		List<DiskFormatDto> result = new ArrayList<DiskFormatDto>();
		for (DiskFormat diskFormat : diskFormatList) {
			DiskFormatDto diskFormatDto = new DiskFormatDto();
			BeanUtils.copyProperties(diskFormat, diskFormatDto);
			result.add(diskFormatDto);
		}
		return result;
	}

	/**
	 * adding/updating setup DiskFormat values to database.
	 */

	@Override
	public DiskFormatDto saveOrUpdateDiskFormat(DiskFormatDto diskFormatDto) {
		//diskFormatDto.setUpdateUser(8264L);
		DiskFormat diskFormat = new DiskFormat();
		BeanUtils.copyProperties(diskFormatDto, diskFormat);
		if(diskFormat.getDiskFormatId() == null){
			diskFormat.setDiskFormatId(null);
		}
		diskFormat = this.diskFormatDao.saveOrUpdateDiskFormat(diskFormat);
		logger.info("DiskFormatServiceImpl -> saveOrUpdateDiskFormat");
		BeanUtils.copyProperties(diskFormat, diskFormatDto);
		return diskFormatDto;
	}

	public void setDiskFormatDao(DiskFormatDao diskFormatDao) {
		this.diskFormatDao = diskFormatDao;
	}

}
