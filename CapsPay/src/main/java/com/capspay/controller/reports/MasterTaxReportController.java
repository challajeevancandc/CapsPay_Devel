package com.capspay.controller.reports;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.rules.QuarterlyTaxParamsDto;
import com.capspay.service.mastertax.MasterTaxQuarterlyService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.validation.beanvalidation.LocalValidatorFactoryBean;
import org.springframework.web.bind.WebDataBinder;
import org.springframework.web.bind.annotation.InitBinder;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

@RestController
@Valid
public class MasterTaxReportController extends ErrorHandlingController {

    private final MasterTaxQuarterlyService masterTaxQuarterlyService;

    private final LocalValidatorFactoryBean validator;
    public MasterTaxReportController(MasterTaxQuarterlyService masterTaxQuarterlyService) {
        this.validator = new LocalValidatorFactoryBean();
        this.masterTaxQuarterlyService = masterTaxQuarterlyService;
    }


    @InitBinder
    protected void initBinder(WebDataBinder binder) {
        binder.setValidator(validator);
    }

    @PostMapping("/MasterTaxReportController/saveOrUpdateReportGroup")
    public ResponseEntity<Void> generateQuarterlyMasterTax(@Valid  @RequestBody QuarterlyTaxParamsDto quarterlyTaxParamsDto){
        masterTaxQuarterlyService.orchestrateEtlQuarterlyMasterTax(quarterlyTaxParamsDto);
        return new ResponseEntity<>(HttpStatus.ACCEPTED);
    }
}
