package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.setup.WcGroupDetailDto;
import com.capspay.dto.setup.wcGroupDetail;
import com.capspay.model.setup.WcCode;
import com.capspay.model.setup.WcGroupDetail;

public interface WcGroupDetailDao {

	List<WcGroupDetailDto> getWcGroupDetailList(Integer wcGroupId, String state);

	WcGroupDetail saveOrUpateWcGroupDetail(WcGroupDetail wcGroupDetail);

	WcCode getWcCodeById(final Integer wcCodeId);
	
	List<WcGroupDetailDto> getWcGroupDetailExportList(Integer wcGroupId);
	
	wcGroupDetail getWcGroupDetails(Integer wcGroupId, String wcCode, String state);
	
}
