package com.capspay.service.timecard;

import java.util.List;

import com.capspay.dto.timecard.PayTypeDto;

public interface PayTypeService {
	
	List<PayTypeDto> getPayTypeSearchList(String searchByColumn, String searchByValue, Integer isFringeable) throws Exception;
	
	List<PayTypeDto> getPayTypeDetailByPayType(String payType) throws Exception;
	
	List<PayTypeDto> getPayTypeDetailByPayTypeId(Integer payTypeId) throws Exception;
}
