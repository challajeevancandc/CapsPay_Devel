package com.capspay.controller.system;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.system.CurrencyExchangeDto;
import com.capspay.dto.system.IsoCountry;
import com.capspay.service.system.CurrencyExchangeService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import java.util.ArrayList;
import java.util.List;

@RestController
public class CurrencyExchangeController extends ErrorHandlingController {
    @Autowired
    private CurrencyExchangeService currencyExchangeService;

    public void setCurrencyExchangeService(CurrencyExchangeService currencyExchangeService) {
        this.currencyExchangeService = currencyExchangeService;
    }

    @RequestMapping(value = "/currencyExchangeController/currencyExchangRateComboList", method = RequestMethod.GET, headers = "Accept=application/json")
    public @ResponseBody
    List<CurrencyExchangeDto> getCurrencyExchangRateComboList() throws Exception {
        List<CurrencyExchangeDto> currencyExchangeList = new ArrayList<CurrencyExchangeDto>();
        try {
            currencyExchangeList = currencyExchangeService.getCurrencyExchangRateComboList();
        } catch (Exception e) {
            e.printStackTrace();
        }
        return currencyExchangeList;
    }

    @RequestMapping(value = "/currencyExchangeController/countryComboList", method = RequestMethod.GET, headers = "Accept=application/json")
    public @ResponseBody
    List<IsoCountry> getCountryComboList() throws Exception {
        List<IsoCountry> isoCountryList = new ArrayList<IsoCountry>();
        try {
            isoCountryList=  currencyExchangeService.getCountryComboList();
        } catch (Exception e) {
            e.printStackTrace();
        }
        return isoCountryList;
    }

    @RequestMapping(value = "/currencyExchangeController/saveOrUpdateCurrencyExchange", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    CurrencyExchangeDto saveOrUpdateCurrencyExchange(@RequestBody CurrencyExchangeDto currencyExchangeDto) throws Exception {
        currencyExchangeDto = currencyExchangeService.saveOrUpdateCurrencyExchange(currencyExchangeDto);
        return currencyExchangeDto;
    }
}
