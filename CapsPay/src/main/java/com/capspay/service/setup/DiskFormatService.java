package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.DiskFormatDto;

public interface DiskFormatService {

	List<DiskFormatDto> getDiskFormatList();

	DiskFormatDto saveOrUpdateDiskFormat(DiskFormatDto diskFormatDto);
}
