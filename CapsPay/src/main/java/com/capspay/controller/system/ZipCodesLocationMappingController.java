package com.capspay.controller.system;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.system.ZipCodesLocationMappingDto;
import com.capspay.service.system.ZipCodesLocationMappingService;
import com.capspay.utils.CommonUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
public class ZipCodesLocationMappingController extends ErrorHandlingController {

    @Autowired
    private ZipCodesLocationMappingService zipCodesLocationMappingService;

    @RequestMapping(value = "/zipCodesLocationMappingController/getZipCodesLocationList", method = RequestMethod.GET, headers = "Accept=application/json")
    public @ResponseBody
    List<ZipCodesLocationMappingDto> getZipCodesLocationList(Integer locationId) throws Exception{
        List<ZipCodesLocationMappingDto> zipCodesLocationList =  zipCodesLocationMappingService.getZipCodesLocationList(locationId);
        return zipCodesLocationList;
    }

    @RequestMapping(value = "/zipCodesLocationMappingController/saveOrUpdateZipCodesLocation", method = RequestMethod.POST, headers = "Accept=application/json;charset=UTF-8")
    public @ResponseBody
    ZipCodesLocationMappingDto saveOrUpdateZipCodesLocation(@RequestBody ZipCodesLocationMappingDto zipCodesLocationMappingDto) throws Exception {
        zipCodesLocationMappingDto = encodeClass(ZipCodesLocationMappingDto.class, zipCodesLocationMappingDto);
        if (!CommonUtil.emptyIfNullOrLiteralNull(zipCodesLocationMappingDto.getCountry()).isEmpty() && zipCodesLocationMappingDto.getCountry().equalsIgnoreCase("US") && !zipCodesLocationMappingDto.getZipCode().matches("^\\d{1,5}$")) {
            throw new Exception("US Zip code should only be digits and not more than 5 digits.");
        }
        zipCodesLocationMappingDto = this.zipCodesLocationMappingService.saveOrUpdateZipCodesLocation(zipCodesLocationMappingDto);
        return zipCodesLocationMappingDto;
    }
}