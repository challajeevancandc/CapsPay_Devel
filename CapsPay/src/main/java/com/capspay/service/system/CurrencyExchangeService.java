package com.capspay.service.system;

import com.capspay.dto.system.CurrencyExchangeDto;
import com.capspay.dto.system.IsoCountry;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service(value = "clientService")
@Transactional
public interface CurrencyExchangeService {
    List<CurrencyExchangeDto> getCurrencyExchangRateComboList() throws Exception;
    List<IsoCountry> getCountryComboList() throws Exception;
    CurrencyExchangeDto saveOrUpdateCurrencyExchange(CurrencyExchangeDto currencyExchangeDto) throws Exception;
}
