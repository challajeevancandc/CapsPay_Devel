package com.capspay.dao.symmetry;

import com.capspay.model.symmetry.CanadaTaxItem;
import com.capspay.model.symmetry.JurisdictionData;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

public interface TaxIdLIstDAO {

    CanadaTaxItem saveOrUpdateCanadaTaxItem(CanadaTaxItem canadaTaxItem);

    Long findCanadaTaxItem(String uniqueTaxId);

    Long findJurisdictionData(String uniqueTaxId, String parameterName);

    List<CanadaTaxItem> getCanadaTaxItems(String uniqueTax);

    List<JurisdictionData> getJurisdictionData(String taxItemId);
}
