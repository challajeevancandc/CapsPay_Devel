package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.DiskFormatDto;

public interface DiskFormatService {

	List<DiskFormatDto> getDiskFormatList() throws Exception;

	DiskFormatDto saveOrUpdateDiskFormat(DiskFormatDto diskFormatDto) throws Exception;
	
	List<DiskFormatDto> getDiskFormatComboList() throws Exception;
}
