package com.capspay.service.system.impl;

import com.capspay.dao.system.CurrencyExchangeDao;
import com.capspay.dto.system.CurrencyExchangeDto;
import com.capspay.dto.system.IsoCountry;
import com.capspay.model.system.CurrencyExchange;
import com.capspay.service.system.CurrencyExchangeService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Date;
import java.util.List;

@Service(value = "currencyExchangeService")
@Transactional
public class CurrencyExchangeServiceImpl implements CurrencyExchangeService {
    @Autowired
    private CurrencyExchangeDao currencyExchangeDao;

    public void setCurrencyExchangeDao(CurrencyExchangeDao currencyExchangeDao) {
        this.currencyExchangeDao = currencyExchangeDao;
    }

    @Override
    public List<CurrencyExchangeDto> getCurrencyExchangRateComboList() throws Exception {
        return currencyExchangeDao.getCurrencyExchangRateComboList();
    }

    @Override
    public List<IsoCountry> getCountryComboList() throws Exception {
        return currencyExchangeDao.getCountryComboList();
    }

    @Override
    public CurrencyExchangeDto saveOrUpdateCurrencyExchange(CurrencyExchangeDto currencyExchangeDto) throws Exception {
        CurrencyExchange currencyExchange = new CurrencyExchange();
        Integer isDuplicated = currencyExchangeDao.checkDuplicateCurrencyExchange(currencyExchangeDto.getIsoCountryId(), currencyExchangeDto.getVersusIsoCountryId(), currencyExchangeDto.getCurrencyExchangeRateId());
        if(CommonUtil.nullCheck(isDuplicated) == 1){
            throw new Exception("Duplicate Currency Exchange");
        }
        BeanUtils.copyProperties(currencyExchangeDto,currencyExchange);

        if(CommonUtil.nullCheck(currencyExchange.getCurrencyExchangeRateId())==0){
            currencyExchange.setCurrencyExchangeRateId(null);
        }
        currencyExchange.setIsoCountryId(ApplicationConstants.USA_COUNTRY_ID);
        currencyExchange.setUpdatedOn(new Date());
        currencyExchange = currencyExchangeDao.saveOrUpdateCurrencyExchange(currencyExchange);
        BeanUtils.copyProperties(currencyExchange, currencyExchangeDto);
        return currencyExchangeDto;
    }
}
