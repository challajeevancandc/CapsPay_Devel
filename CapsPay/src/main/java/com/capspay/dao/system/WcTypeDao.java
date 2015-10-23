package com.capspay.dao.system;

import java.util.List;

import com.capspay.dto.combo.WcTypeComboDto;
import com.capspay.dto.system.WcTypeDto;
import com.capspay.model.system.WcType;

/**
 * DB layer to access the all system Wc Type list
 * 
 * @author svangara
 * 
 */
public interface WcTypeDao {

	List<WcTypeDto> getAllWcTypeList(String contractType);

	WcType saveOrUpdateWcType(WcType wcType);
	
	List<WcTypeComboDto> getWcTypeComboListByContractType(String contractType);
}
