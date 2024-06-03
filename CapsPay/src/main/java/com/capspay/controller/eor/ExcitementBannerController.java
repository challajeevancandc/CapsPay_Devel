package com.capspay.controller.eor;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.combo.ClientComboDto;
import com.capspay.dto.eor.SystemStatusDto;
import com.capspay.service.eor.ExcitementBannerService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import java.util.ArrayList;
import java.util.List;
@RestController
public class ExcitementBannerController extends ErrorHandlingController {

    @Autowired
     private ExcitementBannerService excitementBannerService;

    @RequestMapping(value = "/excitementBannerController/getExcitementBanner", method = RequestMethod.GET,headers = "Accept=application/json")
    public @ResponseBody SystemStatusDto getExcitementBanner() throws Exception {
        SystemStatusDto systemStatus = new SystemStatusDto();
        try{
            systemStatus =  excitementBannerService.getExcitementBanner();
        }catch (Exception e){

        }
        return systemStatus;
    }

    @RequestMapping(value = "/excitementBannerController/getSubscribedClientList", method = RequestMethod.GET,headers = "Accept=application/json")
    public @ResponseBody
    List<ClientComboDto> getSubscribedClientList(Integer eorId) throws Exception {
        List<ClientComboDto> subscribedClientList = new ArrayList<ClientComboDto>();
        subscribedClientList = excitementBannerService.getSubscribedClientList(eorId);
        return subscribedClientList;
    }

    @RequestMapping(value = "/excitementBannerController/getUnSubscribedClientList", method = RequestMethod.GET,headers = "Accept=application/json")
    public @ResponseBody
    List<ClientComboDto> getUnSubscribedClientList(Integer eorId) throws Exception {
        List<ClientComboDto> UnSubscribedClientList = new ArrayList<ClientComboDto>();
        UnSubscribedClientList = excitementBannerService.getUnSubscribedClientList(eorId);
        return UnSubscribedClientList;
    }

    @RequestMapping(value = "/excitementBannerController/updateExcitementBannerMessage", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody SystemStatusDto updateExcitementBannerMessage(SystemStatusDto systemStatus) throws Exception {
        try{

        }catch (Exception e){

        }
        return systemStatus;
    }

    public void setExcitementBannerService(ExcitementBannerService excitementBannerService){
        this.excitementBannerService = excitementBannerService;

    }
}
