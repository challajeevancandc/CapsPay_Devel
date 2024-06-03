package com.capspay.service.eor;

import com.capspay.dto.combo.ClientComboDto;
import com.capspay.dto.eor.SystemStatusDto;
import org.springframework.web.bind.annotation.ResponseBody;

import java.util.List;

public interface ExcitementBannerService {
    SystemStatusDto getExcitementBanner() throws Exception;
    List<ClientComboDto> getSubscribedClientList(Integer eorId) throws Exception;
    List<ClientComboDto> getUnSubscribedClientList(Integer eorId) throws Exception;
    SystemStatusDto updateExcitementBannerMessage(SystemStatusDto systemStatus) throws Exception;

}
