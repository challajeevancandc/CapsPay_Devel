package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.combo.ClientBillingPoolComboDto;
import com.capspay.dto.setup.ClientBillingPoolDto;
import com.capspay.model.setup.ClientBillingPool;

public interface ClientBillingPoolDao {

	List<ClientBillingPoolDto> getClientBillingPoolList(Long eorId);

	ClientBillingPool saveOrUpdateClientBillingPool(ClientBillingPool clientBillingPool);
	
	List<ClientBillingPoolComboDto> getClientBillingPoolComboList(Long eorId);
}
