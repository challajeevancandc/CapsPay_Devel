package com.capspay.dao.timecard;

import java.math.BigDecimal;
import java.util.List;

import com.capspay.dto.timecard.PayTypeDto;

public interface PayTypeDao {
	
	List<PayTypeDto> getPayTypeSearchList(String searchByColumn, String searchByValue, Integer isFringeable) ;
	
	List<PayTypeDto> getPayTypeDetailByPayType(String payType) ;
	
	List<PayTypeDto> getPayTypeDetailByPayTypeId(Integer payTypeId) ;

	BigDecimal getScaleByPayType(String payType);
}
