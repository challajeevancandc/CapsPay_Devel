package com.capspay.service.common.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.common.CommonDao;
import com.capspay.dto.setup.ContractDto;
import com.capspay.dto.system.LookupDto;
import com.capspay.model.setup.Contract;
import com.capspay.model.system.Lookup;
import com.capspay.service.common.CommonService;

/**
 * common service implementation to pupulate the combos
 * @author kshahu
 *
 */

@Service(value = "commonService")
@Transactional
public class CommonServiceImpl implements CommonService {
	
	@Autowired
	CommonDao commonDao;
	
	@Override
	public List<LookupDto> getLookupComboList(String filterParam) {
		
		List<Lookup> lookupList = commonDao.getLookupComboList(filterParam);
		List<LookupDto> result = new ArrayList<LookupDto>();
		for (Lookup lookup : lookupList) {
			LookupDto lookupDto = new LookupDto();
			BeanUtils.copyProperties(lookup, lookupDto);
			result.add(lookupDto);
		}
		return result;
	}
	
	
	
	@Override
	public List<ContractDto> getContractsList(String filterParam) {
		List<Contract> contractsList = commonDao.getContractList(filterParam);
		List<ContractDto> result = new ArrayList<ContractDto>();
		for (Contract contract : contractsList) {
			ContractDto contractDto = new ContractDto();
			BeanUtils.copyProperties(contract, contractDto);
			result.add(contractDto);
		}
		return result;
	}



	public void setCommonDao(CommonDao commonDao) {
		this.commonDao = commonDao;
	}

}
