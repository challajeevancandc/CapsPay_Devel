package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.combo.ContractUnionComboDto;
import com.capspay.dto.setup.ContractUnionDto;
import com.capspay.model.setup.ContractUnion;
import com.capspay.model.setup.Union;

public interface ContractUnionDao {

	List<ContractUnionDto> getContractUnionList(final Long contractId);

	ContractUnion saveOrUpdateContractUnion(ContractUnion contractUnions);

	Union getUnionByUnionLocalId(final Long unionLocalId);

	Long checkContractUnionIsInUseOrNot(Long unionLocalId, Long contractId);

	Long checkContractUnionExistsOrNot(final Long unionLocalId, final Long contractId);

	List<Object[]> getMissingContractUnionComboListByContractId(final Long contractId);

	ContractUnion copyUnion(Long contractId, Long unionLocalId, Long contractIdTo, Long unionLocalIdTo, Long updateUser);

	List<ContractUnionComboDto> getContractUnionComboListByContractId(Long contractId);
}
