package com.capspay.service.symmetry.impl;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.symmetry.TaxIdLIstDAO;
import com.capspay.dao.symmetry.impl.TaxIdLIstDAOImpl;
import com.capspay.dto.symmetry.JurisdictionDataDTO;
import com.capspay.dto.symmetry.TaxIDListResponseDTO;
import com.capspay.dto.symmetry.TaxItemDTO;
import com.capspay.model.symmetry.CanadaTaxItem;
import com.capspay.model.symmetry.JurisdictionData;
import com.capspay.service.symmetry.TaxIdListService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;

@Service(value = "taxIdListService")
public class TaxIdListServiceImpl implements TaxIdListService {
    private static final Logger logger = LoggerFactory.getLogger(TaxIdListServiceImpl.class);
    @Autowired
    TaxIdLIstDAO taxIdListDAO;

    @Autowired
    CommonDao commonDao;
    public Boolean saveTaxItems(TaxIDListResponseDTO taxIDListResponse) {
        try {
            commonDao.saveAPILog("saveTaxItems", "Started saveTaxItems", "Loading Canada tax types", "");
            for (TaxItemDTO taxItemDTO : taxIDListResponse.getTaxItem()) {
                CanadaTaxItem canadaTaxItem = new CanadaTaxItem();
                Long taxId = taxIdListDAO.findCanadaTaxItem(taxItemDTO.getUniqueTaxID());
                if (taxId != null) {
                    logger.info("Tax item already exists with unique tax id: " + taxItemDTO.getUniqueTaxID());
                    canadaTaxItem.setCanadaTaxItemId(taxId);
                }

                canadaTaxItem.setDescription(taxItemDTO.getDescription());
                canadaTaxItem.setMaxContributionPeriod(taxItemDTO.getMax_contribution_period());
                canadaTaxItem.setRate(taxItemDTO.getRate());
                canadaTaxItem.setLcpAmount(taxItemDTO.getLCPAmount());
                canadaTaxItem.setAverageAssessmentRate(taxItemDTO.getAverageAssessmentRate());
                canadaTaxItem.setProvinceName(taxItemDTO.getProvinceName());
                canadaTaxItem.setMaxContribution(taxItemDTO.getMax_contribution());
                canadaTaxItem.setAnnualMax(taxItemDTO.getAnnual_max());
                canadaTaxItem.setLcpRate(taxItemDTO.getLCPRate());
                canadaTaxItem.setMaximumInsurable(taxItemDTO.getMaximumInsurable());
                canadaTaxItem.setResident(taxItemDTO.getResident());
                canadaTaxItem.setBasicAmount(taxItemDTO.getBasicAmount());
                canadaTaxItem.setEmployerTax(taxItemDTO.getEmployerTax());
                canadaTaxItem.setTaxEffectiveDate(taxItemDTO.getTaxEffectiveDate());
                canadaTaxItem.setV1Rate(taxItemDTO.getV1Rate());
                canadaTaxItem.setCountry(taxItemDTO.getCountry());
                canadaTaxItem.setUniqueTaxID(taxItemDTO.getUniqueTaxID());
                canadaTaxItem.setProvinceCode(taxItemDTO.getProvinceCode());
                canadaTaxItem.setProvinceAbbreviation(taxItemDTO.getProvinceAbbreviation());
                canadaTaxItem.setLocationCode(taxItemDTO.getUniqueTaxID() != null && taxItemDTO.getUniqueTaxID().length() >= 11 ? taxItemDTO.getUniqueTaxID().substring(0, 11) : "00-000-0000");
                if(taxItemDTO.getJurisdictionData()!=null) {
                    for (JurisdictionDataDTO jurisdictionDataDTO : taxItemDTO.getJurisdictionData()) {
                        JurisdictionData jurisdictionData = new JurisdictionData();
                        Long jurisdictionId = taxIdListDAO.findJurisdictionData(jurisdictionDataDTO.getUniqueTaxID(), jurisdictionDataDTO.getParameterName());
                        if (jurisdictionId != null) {
                            logger.info("JurisdictionData already exists with unique tax id: " + jurisdictionDataDTO.getUniqueTaxID());
                            jurisdictionData.setJurisdictionDataId(jurisdictionId);
                        }
                        jurisdictionData.setRegexType(jurisdictionDataDTO.getRegexType());
                        jurisdictionData.setOptional(jurisdictionDataDTO.getOptional());
                        jurisdictionData.setCertificateLineNo(jurisdictionDataDTO.getCertificateLineNo());
                        jurisdictionData.setRegex(jurisdictionDataDTO.getRegex());
                        jurisdictionData.setHelpText(jurisdictionDataDTO.getHelpText());
                        jurisdictionData.setParameterName(jurisdictionDataDTO.getParameterName());
                        jurisdictionData.setDataType(jurisdictionDataDTO.getDataType());
                        jurisdictionData.setRegexDescription(jurisdictionDataDTO.getRegexDescription());
                        jurisdictionData.setDefaultValue(jurisdictionDataDTO.getDefaultValue());
                        jurisdictionData.setDescription(jurisdictionDataDTO.getDescription());
                        jurisdictionData.setTaxEffectiveDate(jurisdictionDataDTO.getTaxEffectiveDate());
                        jurisdictionData.setProvinceCode(jurisdictionDataDTO.getProvinceCode());
                        jurisdictionData.setUniqueTaxID(jurisdictionDataDTO.getUniqueTaxID());
                        jurisdictionData.setProvinceAbbreviation(jurisdictionDataDTO.getProvinceAbbreviation());
                        jurisdictionData.setCanadaTaxItem(canadaTaxItem);

                        canadaTaxItem.getJurisdictionData().add(jurisdictionData);
                    }
                }
                taxIdListDAO.saveOrUpdateCanadaTaxItem(canadaTaxItem);

            }
            commonDao.saveAPILog("saveTaxItems", "End of saveTaxItems", "Canada Tax items and Jurisdictions loaded successfully", "");
        } catch (Exception e) {
            logger.error("Error while saving tax items", e);
            commonDao.saveAPILog("saveTaxItems", "Exception at saveTaxItems", "Exception occurred at saveTaxItems : "+e.getStackTrace(), "");
            return false;
        }
        return true;
    }

}
