package com.capspay.service.reports;

import com.capspay.dto.reports.QuarterlyTaxParamsDto;

import java.io.IOException;
import java.time.LocalDate;
import java.util.List;

public interface MasterTaxQuarterlyService {
    List<String> getSymmetryStateList();

    void executeAndNotify(String startDate);

    void generateRtsFile(LocalDate startDate, LocalDate endDate, String outputPath) throws IOException;
}