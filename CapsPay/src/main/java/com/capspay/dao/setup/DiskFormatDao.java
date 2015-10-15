package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.setup.DiskFormatDto;
import com.capspay.model.setup.DiskFormat;

public interface DiskFormatDao {

	List<DiskFormat> getDiskFormatList();

	DiskFormat saveOrUpdateDiskFormat(DiskFormat diskFormat);
	
	List<DiskFormatDto> getDiskFormatComboList();
}
