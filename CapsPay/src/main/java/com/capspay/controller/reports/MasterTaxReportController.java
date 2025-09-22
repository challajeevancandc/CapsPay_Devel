package com.capspay.controller.reports;


import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.combo.BatchHeaderComboDto;
import com.capspay.dto.reports.QuarterlyTaxParamsDto;
import com.capspay.service.reports.MasterTaxQuarterlyService;
import com.capspay.utils.DateUtil;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

import javax.validation.Valid;
import java.io.IOException;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

@RestController
public class MasterTaxReportController extends ErrorHandlingController {
    private final MasterTaxQuarterlyService masterTaxQuarterlyService;

    public MasterTaxReportController(MasterTaxQuarterlyService masterTaxQuarterlyService) {
        this.masterTaxQuarterlyService = masterTaxQuarterlyService;
    }


    @RequestMapping(value = "/masterTaxReportController/loadQuarterlyData", method = RequestMethod.GET,headers = "Accept=application/json")
    public @ResponseBody void loadMTQuarterlyData(String startDate) {
        masterTaxQuarterlyService.executeAndNotify(startDate);
    }

    @RequestMapping(value = "/masterTaxReportController/getSymmetryStateList", method = RequestMethod.GET,headers = "Accept=application/json")
    public @ResponseBody
    List<String> getSymmetryStateList() throws Exception {
        return masterTaxQuarterlyService.getSymmetryStateList();

    }

    @RequestMapping(value = "/masterTaxReportController/generateRtsFile", method = RequestMethod.GET,headers = "Accept=application/json")
    public void generateRtsFile(String company, LocalDate startDate, LocalDate endDate, String outputPath) throws IOException {
        masterTaxQuarterlyService.generateRtsFile(startDate, endDate, outputPath);
    }

}
