package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.WcGroupDetailDto;

public interface WcGroupDetailService {

	List<WcGroupDetailDto> getWcGroupDetailList(Integer wcGroupId, String state) throws Exception;

	WcGroupDetailDto saveOrUpateWcGroupDetail(WcGroupDetailDto wcGroupDetailDto) throws Exception;
	
	List<WcGroupDetailDto> getWcGroupDetailExportList(Integer wcGroupId) throws Exception;
	
	void saveOrUpdateImportedWcGroupDetails(List<WcGroupDetailDto> wcGroupDetailList) throws Exception;

}
