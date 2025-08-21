package com.capspay.controller.reports;


import com.capspay.dto.reports.QuarterlyTaxParamsDto;
import com.capspay.service.reports.MasterTaxQuarterlyService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class MasterTaxReportController {


    private final MasterTaxQuarterlyService masterTaxQuarterlyService;


    public MasterTaxReportController(MasterTaxQuarterlyService masterTaxQuarterlyService) {
        this.masterTaxQuarterlyService = masterTaxQuarterlyService;
    }


    @PostMapping("/MasterTaxReportController/saveOrUpdateReportGroup")
    public ResponseEntity<Void> generateQuarterlyMasterTax(@Valid @RequestBody QuarterlyTaxParamsDto quarterlyTaxParamsDto) {
        masterTaxQuarterlyService.orchestrateEtlQuarterlyMasterTax(quarterlyTaxParamsDto);
        return new ResponseEntity<>(HttpStatus.ACCEPTED);
    }
}
