package com.capspay.controller.system;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.system.ZipCodesDto;
import com.capspay.service.system.ZipCodesService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
public class ZipCodesController extends ErrorHandlingController {

    @Autowired
    private ZipCodesService zipCodesService;

    @RequestMapping(value = "/zipCodesController/getZipCodesList", method = RequestMethod.GET, headers = "Accept=application/json")
    public @ResponseBody
    List<ZipCodesDto> getFringeRuleAssignmentList(Integer locationId) throws Exception{
        List<ZipCodesDto> zipCodesList =  zipCodesService.getZipCodesList(locationId);
        return zipCodesList;
    }

    @RequestMapping(value = "/zipCodesController/saveOrUpdateZipCodes", method = RequestMethod.POST, headers = "Accept=application/json;charset=UTF-8")
    public @ResponseBody
    ZipCodesDto saveOrUpdateZipCodes(@RequestBody ZipCodesDto zipCodesDto) throws Exception {
        zipCodesDto = encodeClass(ZipCodesDto.class, zipCodesDto);
        zipCodesDto = this.zipCodesService.saveOrUpdateZipCodes(zipCodesDto);
        return zipCodesDto;
    }
}
