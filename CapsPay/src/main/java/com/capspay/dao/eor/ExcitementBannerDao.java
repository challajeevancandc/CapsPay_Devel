package com.capspay.dao.eor;

import com.capspay.dto.combo.ClientComboDto;
import com.capspay.dto.eor.SystemStatusDto;
import com.capspay.model.eor.SystemStatus;

import java.util.List;

public interface ExcitementBannerDao {
    SystemStatusDto getExcitementBanner() throws Exception;
    List<ClientComboDto> getSubscribedClientList(Integer eorId) throws Exception;
    List<ClientComboDto> getUnSubscribedClientList(Integer eorId) throws Exception;
    SystemStatus updateExcitementBannerMessage(SystemStatus systemStatus) throws Exception;
}
