package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.WcGroupDetailDto;

public interface WcGroupDetailService {

	List<WcGroupDetailDto> getWcGroupDetailList(Long wcGroupId, String state) throws Exception;

	WcGroupDetailDto saveOrUpateWcGroupDetail(WcGroupDetailDto wcGroupDetailDto) throws Exception;

}
