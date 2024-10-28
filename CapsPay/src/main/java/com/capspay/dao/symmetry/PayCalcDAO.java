package com.capspay.dao.symmetry;

import com.capspay.dto.symmetry.CurrencyExchangeRateDTO;
import com.capspay.dto.symmetry.PayCalcGrossWagesDTO;

import java.util.List;

public interface PayCalcDAO {
    List<PayCalcGrossWagesDTO> getCanadaTaxableGrossList(Long invoiceGroupId);

    CurrencyExchangeRateDTO getCurrencyExchangeRate(String countryCode);

    Integer getFedaralTaxTypeId ();

    String getUpdateUsTaxforCanada (Long invoiceGroupId, Integer updateUser);

}
