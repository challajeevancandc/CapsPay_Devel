package com.capspay.service.symmetry;

import com.capspay.dto.symmetry.PayCalcRequestDto;
import com.capspay.dto.symmetry.PayCalcRequestWrapper;
import com.capspay.dto.symmetry.PayCalcResponseDto;

public interface PayCalcService {
    String generatePayCalc(PayCalcRequestWrapper payCalcRequestWrapper) throws Exception;
    void processPayCalcResponse(PayCalcResponseDto responseDto) throws Exception;

}
