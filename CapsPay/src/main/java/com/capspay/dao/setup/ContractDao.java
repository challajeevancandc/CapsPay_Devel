package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.combo.ContractComboDto;
import com.capspay.dto.combo.ContractTypeComboDto;
import com.capspay.dto.setup.ContractDto;
import com.capspay.model.setup.Contract;

public interface ContractDao {

	List<ContractDto> getContractList();

	Contract saveOrUpdateContract(Contract contract);

	List<ContractComboDto> getContractComboList();
	
	List<ContractComboDto> getContractListByContractType(String contractType);

	void copyContract(Integer fromContractId, Integer toContractId, Integer updateUser);

	Integer isContractInUse(Integer contractId);

	List<ContractComboDto> getContractComboListForClient(Integer clientId, String contractType, Integer projectId);
	
	List<ContractComboDto> getContractComboListForHourcard(Integer clientId, String contractType, Integer projectId);
	
	List<ContractTypeComboDto> getContractTypeComboList(Integer clientId, Integer projectId);

	Boolean isSOHAppliesForContract(Integer contractId);
	
	Integer validateContractTypeId(Integer clientId, Integer contractTypeId, Integer projectId);
}
