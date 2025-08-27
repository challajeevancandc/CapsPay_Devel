package com.capspay.controller.reports;


import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.reports.QuarterlyTaxParamsDto;
import com.capspay.service.reports.MasterTaxQuarterlyService;
import com.capspay.utils.DateUtil;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

import javax.validation.Valid;

@RestController
public class MasterTaxReportController extends ErrorHandlingController {
    private final MasterTaxQuarterlyService masterTaxQuarterlyService;

    public MasterTaxReportController(MasterTaxQuarterlyService masterTaxQuarterlyService) {
        this.masterTaxQuarterlyService = masterTaxQuarterlyService;
    }


    @PostMapping("/masterTaxReportController/load-quarterly-data")
    public ResponseEntity<Void> generateQuarterlyMasterTax(@Valid @RequestBody QuarterlyTaxParamsDto quarterlyTaxParamsDto) {

        if ((!DateUtil.isValidDateFormat(quarterlyTaxParamsDto.getStartDate())) || (!DateUtil.isValidDateFormat(quarterlyTaxParamsDto.getEndDate()))) {
            return new ResponseEntity<>(HttpStatus.BAD_REQUEST);
        }

        try {
            masterTaxQuarterlyService.orchestrateEtlQuarterlyMasterTax(quarterlyTaxParamsDto);
        } catch (RuntimeException e) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, e.getMessage());
        }

        return new ResponseEntity<>(HttpStatus.ACCEPTED);
    }

}
