package com.capspay.dao.symmetry;

import com.capspay.model.symmetry.CanadaTaxItem;
import com.capspay.model.symmetry.JurisdictionData;

public interface TaxIdLIstDAO {

    CanadaTaxItem saveOrUpdateCanadaTaxItem(CanadaTaxItem canadaTaxItem);

    Long findCanadaTaxItem(String uniqueTaxId);

    Long findJurisdictionData(String uniqueTaxId, String parameterName);
}
