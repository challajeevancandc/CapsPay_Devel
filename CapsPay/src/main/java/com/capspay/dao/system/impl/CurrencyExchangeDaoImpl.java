package com.capspay.dao.system.impl;

import com.capspay.dao.system.CurrencyExchangeDao;
import com.capspay.dto.system.CurrencyExchangeDto;
import com.capspay.dto.system.IsoCountry;
import com.capspay.model.system.CurrencyExchange;
import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Repository
@Transactional
public class CurrencyExchangeDaoImpl implements CurrencyExchangeDao {

    @PersistenceContext
    private EntityManager entityManager;

    @Autowired
    private SqlSessionTemplate sessionTemplate;

    @Override
    public List<CurrencyExchangeDto> getCurrencyExchangRateComboList() throws Exception {
        List<CurrencyExchangeDto> result = new ArrayList<>();
        result= sessionTemplate.selectList("currencyExchangeSqlMap.getCurrencyExchangRateComboList");
        return result;
    }

    @Override
    public List<IsoCountry> getCountryComboList() throws Exception {
        return sessionTemplate.selectList("currencyExchangeSqlMap.getCountryComboList");
    }

    @Override
    public CurrencyExchange saveOrUpdateCurrencyExchange(CurrencyExchange currencyExchange) throws Exception{
        currencyExchange = entityManager.merge(currencyExchange);
        return currencyExchange;
    }

    @Override
    public Integer checkDuplicateCurrencyExchange(Integer isoCountryId, Integer versusIsoCountryId, Integer currencyExchangeRateId) throws Exception {
        Map<String, Object> params = new HashMap<String, Object>();
        params.put("isoCountryId", isoCountryId);
        params.put("versusIsoCountryId", versusIsoCountryId);
        params.put("currencyExchangeRateId", currencyExchangeRateId);
        return sessionTemplate.selectOne("currencyExchangeSqlMap.checkDuplicateCurrencyExchange", params);
    }
}
