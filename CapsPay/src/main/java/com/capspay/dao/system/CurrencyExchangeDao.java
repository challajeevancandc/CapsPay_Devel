package com.capspay.dao.system;

import com.capspay.dto.system.CurrencyExchangeDto;
import com.capspay.dto.system.IsoCountry;
import com.capspay.model.system.CurrencyExchange;

import java.util.List;

public interface CurrencyExchangeDao {
    List<CurrencyExchangeDto> getCurrencyExchangRateComboList() throws Exception;
    List<IsoCountry> getCountryComboList() throws Exception;
    CurrencyExchange saveOrUpdateCurrencyExchange(CurrencyExchange currencyExchange)throws Exception;
    Integer checkDuplicateCurrencyExchange(Integer isoCountryId, Integer versusIsoCountryId, Integer currencyExchangeRateId) throws Exception;

}
