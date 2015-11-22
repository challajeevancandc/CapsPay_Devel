package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.DiskFormatDao;
import com.capspay.dto.setup.DiskFormatDto;
import com.capspay.model.setup.DiskFormat;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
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
public class DiskFormatServiceImpl extends ConcurrencyControllServiceUtility implements DiskFormatService {
	private static final Logger logger = LoggerFactory.getLogger(DiskFormatServiceImpl.class);

	@Autowired
	DiskFormatDao diskFormatDao;

	/**
	 * get all DiskFormat values from database and assign it to list of
	 * DiskFormat dtos.
	 */
	@Override
	public List<DiskFormatDto> getDiskFormatList() throws Exception {
		logger.info("DiskFormatServiceImpl -> getDiskFormatList");
		try {
			List<DiskFormat> diskFormatList = diskFormatDao.getDiskFormatList();
			List<DiskFormatDto> result = new ArrayList<DiskFormatDto>();
			for (DiskFormat diskFormat : diskFormatList) {
				DiskFormatDto diskFormatDto = new DiskFormatDto();
				BeanUtils.copyProperties(diskFormat, diskFormatDto);
				result.add(diskFormatDto);
			}
			return result;
		} catch (Exception e) {
			throw e;
		}
	}

	/**
	 * adding/updating setup DiskFormat values to database.
	 */

	@Override
	public DiskFormatDto saveOrUpdateDiskFormat(DiskFormatDto diskFormatDto) throws Exception {
		logger.info("DiskFormatServiceImpl -> saveOrUpdateDiskFormat");
		try {
			DiskFormat diskFormat = new DiskFormat();
			if (diskFormatDto.getDiskFormatId() != null && diskFormatDto.getDiskFormatId() > 0) {
				diskFormat = getEntityById(DiskFormat.class,diskFormatDto.getDiskFormatId());
				checkConcurrencyControl(diskFormat.getUpdateCount(),diskFormatDto.getUpdateCount());
			}
			BeanUtils.copyProperties(diskFormatDto, diskFormat);
			if(diskFormat.getDiskFormatId() == null){
				diskFormat.setDiskFormatId(null);
			}
			diskFormat = this.diskFormatDao.saveOrUpdateDiskFormat(diskFormat);
			BeanUtils.copyProperties(diskFormat, diskFormatDto);
			return diskFormatDto;
		} catch (Exception e) {
			throw e;
		}
	}

	/**
	 * get all DiskFormat values from database for Combo
	 * 
	 */
	@Override
	public List<DiskFormatDto> getDiskFormatComboList() throws Exception {
		logger.info("DiskFormatServiceImpl -> getDiskFormatComboList");
		List<DiskFormatDto> diskFormatList = new ArrayList<DiskFormatDto>();
		try {
			diskFormatList = diskFormatDao.getDiskFormatComboList();
		} catch (Exception e) {
			throw e;
		}
		return diskFormatList;
	}
	
	public void setDiskFormatDao(DiskFormatDao diskFormatDao) {
		this.diskFormatDao = diskFormatDao;
	}

}
