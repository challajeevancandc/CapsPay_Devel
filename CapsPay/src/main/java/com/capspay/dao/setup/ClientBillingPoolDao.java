package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.combo.ClientBillingPoolComboDto;
import com.capspay.dto.combo.ClientComboDto;
import com.capspay.dto.setup.ClientBillingPoolDto;
import com.capspay.model.setup.ClientBillingPool;

public interface ClientBillingPoolDao {

    List<ClientBillingPoolDto> getClientBillingPoolList(Integer eorId);

    ClientBillingPool saveOrUpdateClientBillingPool(ClientBillingPool clientBillingPool);

    List<ClientBillingPoolComboDto> getClientBillingPoolComboList(Integer eorId);

    List<ClientComboDto> getSubscribedClientList(Integer clientBillingPoolId, Integer eorId) throws Exception;

    List<ClientComboDto> getUnSubscribedClientList(Integer clientBillingPoolId, Integer eorId) throws Exception;

    void updatePoolBillingClient(String clientIds, Integer clientBillingPoolId, Integer updateUser);

    void removeAllFromPoolBillingClient(Integer clientBillingPoolId, Integer updateUser);
}
