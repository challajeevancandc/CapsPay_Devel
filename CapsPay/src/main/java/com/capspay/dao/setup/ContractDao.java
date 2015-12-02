package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.combo.ContractComboDto;
import com.capspay.dto.combo.ContractTypeComboDto;
import com.capspay.dto.setup.ContractDto;
import com.capspay.model.setup.Contract;

public interface ContractDao {

	List<ContractDto> getContractList();

	Contract saveOrUpdateContract(Contract contract);

	List<Contract> getContractComboList(String filterByParam, String orderByParam1, String orderByParam2);

	void copyContract(Long fromContractId, Long toContractId, Long updateUser);

	Integer isContractInUse(Long contractId);

	List<ContractComboDto> getContractComboListForClient(Long clientId, String contractType, Long projectId);
	
	List<ContractTypeComboDto> getContractTypeComboList(Long clientId, Long projectId);
}
