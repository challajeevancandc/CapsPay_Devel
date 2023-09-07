package com.capspay.dao.setup;

import java.util.List;
import java.util.Map;

import com.capspay.dto.combo.ContractUnionComboDto;
import com.capspay.dto.setup.ContractUnionDto;
import com.capspay.model.setup.ContractUnion;
import com.capspay.model.setup.Union;

public interface ContractUnionDao {

	List<ContractUnionDto> getContractUnionList(final Integer contractId);

	ContractUnion saveOrUpdateContractUnion(ContractUnion contractUnions);

	Union getUnionByUnionLocalId(final Integer unionLocalId);

	Integer checkContractUnionIsInUseOrNot(Integer unionLocalId, Integer contractId);

	Integer checkContractUnionExistsOrNot(final Integer unionLocalId, final Integer contractId);

	List<ContractUnionComboDto> getMissingContractUnionComboListByContractId(final Integer contractId);

	ContractUnion copyUnion(Integer contractId, Integer unionLocalId, Integer contractIdTo, Integer unionLocalIdTo, Integer updateUser);

	List<ContractUnionComboDto> getContractUnionComboListByContractId(Integer contractId);

	void deleteContractUnion(List<ContractUnionDto> contractUnionDto);

	Map<String, String> checkContractUnionInUse(Integer contractUnionId)throws Exception ;
}
